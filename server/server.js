import express from "express";
import fs from "fs";
import path from "path";
import crypto from "crypto";
import Busboy from "busboy";
import { fileURLToPath } from "url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const DATA = path.join(__dirname, "data");
const FILES = path.join(DATA, "files");
const META = path.join(DATA, "meta");
const CONFIG = path.join(__dirname, "config.json");
for (const d of [DATA, FILES, META]) fs.mkdirSync(d, { recursive: true });

const app = express();
app.disable("x-powered-by");
app.use(express.json({ limit: "1mb" }));
app.use(express.urlencoded({ extended: false }));

const sessions = new Map();
const downloadTokens = new Map();
const SESSION_MS = 24 * 60 * 60 * 1000;
const DOWNLOAD_TOKEN_MS = 10 * 60 * 1000;
const CHUNK_SIZE = 8 * 1024 * 1024; // 8 MiB per request keeps uploads well below common proxy limits.
const uploadSessions = new Map();

function readConfig() {
  const raw = fs.readFileSync(CONFIG, "utf8").replace(/^\uFEFF/, "");
  return JSON.parse(raw);
}
function saveConfig(c) { fs.writeFileSync(CONFIG, JSON.stringify(c, null, 2)); }
function metaPath(id) { return path.join(META, `${id}.json`); }
function filePath(id) { return path.join(FILES, `${id}.bin`); }
function readMeta(id) { try { return JSON.parse(fs.readFileSync(metaPath(id), "utf8")); } catch { return null; } }
function writeMeta(m) { fs.writeFileSync(metaPath(m.id), JSON.stringify(m, null, 2)); }
function bytesUsed() {
  let total = 0;
  for (const f of fs.readdirSync(FILES)) {
    if (!f.endsWith(".bin")) continue;
    try { total += fs.statSync(path.join(FILES, f)).size; } catch {}
  }
  return total;
}
function safeName(n) { return path.basename(n).replace(/[^\w.\- ()\[\]]/g, "_").slice(0, 180) || "file"; }
function hashPassword(p, salt = crypto.randomBytes(16).toString("hex")) { return { salt, hash: crypto.scryptSync(p, salt, 64).toString("hex") }; }
function checkPassword(p, m) {
  try { const h = crypto.scryptSync(p, m.salt, 64); return crypto.timingSafeEqual(h, Buffer.from(m.hash, "hex")); } catch { return false; }
}
function escapeHtml(s) { return String(s).replace(/[&<>"']/g, c => ({"&":"&amp;","<":"&lt;",">":"&gt;","\"":"&quot;","'":"&#39;"}[c])); }
function cookieValue(req, name) {
  const raw = req.headers.cookie || "";
  const found = raw.split(";").map(x => x.trim()).find(x => x.startsWith(`${name}=`));
  return found ? decodeURIComponent(found.slice(name.length + 1)) : "";
}
function setCookie(res, name, value, maxAge) {
  res.setHeader("Set-Cookie", `${name}=${encodeURIComponent(value)}; Path=/; HttpOnly; SameSite=Lax; Max-Age=${Math.floor(maxAge / 1000)}`);
}
function clearCookie(res, name) { res.setHeader("Set-Cookie", `${name}=; Path=/; HttpOnly; SameSite=Lax; Max-Age=0`); }
function newSession(username) {
  const token = crypto.randomBytes(32).toString("hex");
  sessions.set(token, { username, expiresAt: Date.now() + SESSION_MS });
  return token;
}
function adminSession(req) {
  const token = cookieValue(req, "frienddrop_admin");
  const s = sessions.get(token);
  if (!s || s.expiresAt < Date.now()) { if (token) sessions.delete(token); return null; }
  s.expiresAt = Date.now() + SESSION_MS;
  return s;
}
function requireAdmin(req, res, next) {
  if (!adminSession(req)) return res.status(401).json({ error: "Admin login required" });
  next();
}
function cleanupUploadTemps() {
  for (const f of fs.readdirSync(FILES)) {
    if (f.endsWith(".uploading")) { try { fs.unlinkSync(path.join(FILES, f)); } catch {} }
  }
}
function purgeUploadSessions() {
  const now = Date.now();
  for (const [id, u] of uploadSessions) {
    if (u.expiresAt < now) {
      try { fs.unlinkSync(u.tempPath); } catch {}
      uploadSessions.delete(id);
    }
  }
}
function purgeExpired() {
  const now = Date.now();
  for (const f of fs.readdirSync(META)) {
    if (!f.endsWith(".json")) continue;
    const id = f.slice(0, -5), m = readMeta(id);
    if (m && now > m.expiresAt) {
      try { fs.unlinkSync(metaPath(id)); } catch {}
      try { fs.unlinkSync(filePath(id)); } catch {}
    }
  }
  for (const [k, v] of downloadTokens) if (v.expiresAt < now) downloadTokens.delete(k);
}
setInterval(() => { purgeExpired(); purgeUploadSessions(); }, 5 * 60 * 1000).unref();
cleanupUploadTemps();
purgeExpired();
purgeUploadSessions();

app.get("/health", (_, res) => res.json({ ok: true, service: "FriendDrop", usedBytes: bytesUsed(), storageLimitBytes: readConfig().storageLimitBytes }));

app.get("/api/admin/me", (req, res) => {
  const s = adminSession(req);
  res.json({ authenticated: !!s, username: s?.username || null });
});
app.post("/api/admin/login", (req, res) => {
  const c = readConfig();
  const username = String(req.body?.username || "");
  const password = String(req.body?.password || "");
  if (username !== c.adminUsername || password !== c.adminPassword) return res.status(401).json({ error: "Invalid username or password" });
  const token = newSession(username);
  setCookie(res, "frienddrop_admin", token, SESSION_MS);
  res.json({ ok: true });
});
app.post("/api/admin/logout", (req, res) => {
  const token = cookieValue(req, "frienddrop_admin");
  sessions.delete(token);
  clearCookie(res, "frienddrop_admin");
  res.json({ ok: true });
});

// Chunked upload API. The browser sends small independent requests instead of one
// huge multipart request, which avoids large-request limits at reverse proxies/tunnels.
app.post("/api/uploads/init", (req, res) => {
  try {
    const c = readConfig();
    const name = safeName(String(req.body?.name || "file"));
    const size = Number(req.body?.size);
    const mime = String(req.body?.mime || "application/octet-stream").slice(0, 200);
    const password = String(req.body?.password || "");
    const maxFileSize = Number(c.maxFileSizeBytes);
    const storageLimit = Number(c.storageLimitBytes);
    if (!Number.isSafeInteger(size) || size < 1) return res.status(400).json({ error: "Invalid file size." });
    if (size > maxFileSize) return res.status(413).json({ error: "Upload exceeds the configured maximum file size." });
    if (!password || password.length < 4) return res.status(400).json({ error: "Password must be at least 4 characters." });
    if (!Number.isFinite(storageLimit) || storageLimit < 1) return res.status(500).json({ error: "Invalid server storage limit." });
    const reserved = [...uploadSessions.values()].reduce((n, u) => n + u.size, 0);
    if (bytesUsed() + reserved + size > storageLimit) return res.status(413).json({ error: "Upload exceeds the configured storage limit." });

    const id = crypto.randomBytes(12).toString("hex");
    const token = crypto.randomBytes(32).toString("hex");
    const tempPath = filePath(id) + ".uploading";
    fs.writeFileSync(tempPath, Buffer.alloc(0));
    const totalChunks = Math.ceil(size / CHUNK_SIZE);
    const hp = hashPassword(password);
    uploadSessions.set(id, {
      id, token, tempPath, name, mime, size, totalChunks, received: new Set(),
      salt: hp.salt, hash: hp.hash, createdAt: Date.now(),
      expiresAt: Date.now() + 60 * 60 * 1000
    });
    res.json({ ok: true, id, token, size, totalChunks, chunkSize: CHUNK_SIZE });
  } catch (e) {
    res.status(500).json({ error: `Could not start upload: ${e.message}` });
  }
});

app.get("/api/uploads/:id/status", (req, res) => {
  const u = uploadSessions.get(req.params.id);
  if (!u || u.expiresAt < Date.now() || req.headers["x-upload-token"] !== u.token) return res.status(404).json({ error: "Upload session not found" });
  res.json({ id: u.id, size: u.size, totalChunks: u.totalChunks, received: [...u.received].sort((a,b) => a-b), chunkSize: CHUNK_SIZE });
});

app.put("/api/uploads/:id/chunks/:index", express.raw({ type: "application/octet-stream", limit: "16mb" }), (req, res) => {
  const u = uploadSessions.get(req.params.id);
  const index = Number(req.params.index);
  if (!u || u.expiresAt < Date.now() || req.headers["x-upload-token"] !== u.token) return res.status(404).json({ error: "Upload session not found" });
  if (!Number.isInteger(index) || index < 0 || index >= u.totalChunks) return res.status(400).json({ error: "Invalid chunk index." });
  if (!Buffer.isBuffer(req.body)) return res.status(400).json({ error: "Chunk body is required." });
  const expected = index === u.totalChunks - 1 ? u.size - index * CHUNK_SIZE : CHUNK_SIZE;
  if (req.body.length !== expected) return res.status(400).json({ error: `Invalid chunk size. Expected ${expected} bytes.` });
  try {
    const fd = fs.openSync(u.tempPath, "r+");
    fs.writeSync(fd, req.body, 0, req.body.length, index * CHUNK_SIZE);
    fs.closeSync(fd);
    u.received.add(index);
    res.json({ ok: true, index, received: u.received.size, totalChunks: u.totalChunks });
  } catch (e) {
    res.status(500).json({ error: `Could not write chunk: ${e.message}` });
  }
});

app.post("/api/uploads/:id/complete", (req, res) => {
  const u = uploadSessions.get(req.params.id);
  if (!u || u.expiresAt < Date.now() || req.headers["x-upload-token"] !== u.token) return res.status(404).json({ error: "Upload session not found" });
  if (u.received.size !== u.totalChunks) return res.status(400).json({ error: `Upload is incomplete. Received ${u.received.size}/${u.totalChunks} chunks.` });
  try {
    const stat = fs.statSync(u.tempPath);
    if (stat.size !== u.size) return res.status(400).json({ error: "Uploaded file size does not match the original file." });
    const c = readConfig();
    const finalPath = filePath(u.id);
    fs.renameSync(u.tempPath, finalPath);
    const m = { id: u.id, name: u.name, mime: u.mime, size: u.size, salt: u.salt, hash: u.hash, createdAt: u.createdAt, expiresAt: u.createdAt + Number(c.expiryHours) * 3600000 };
    writeMeta(m);
    uploadSessions.delete(u.id);
    const base = String(c.publicBaseUrl || "").replace(/\/$/, "");
    res.json({ ok: true, id: u.id, name: u.name, size: u.size, shareUrl: `${base}/s/${u.id}`, sharePath: `/s/${u.id}` });
  } catch (e) {
    res.status(500).json({ error: `Could not finalize upload: ${e.message}` });
  }
});

app.delete("/api/uploads/:id", (req, res) => {
  const u = uploadSessions.get(req.params.id);
  if (!u || req.headers["x-upload-token"] !== u.token) return res.status(404).json({ error: "Upload session not found" });
  try { fs.unlinkSync(u.tempPath); } catch {}
  uploadSessions.delete(u.id);
  res.json({ ok: true });
});

app.post("/api/upload", (req, res) => {
  const c = readConfig();
  const maxFileSize = Number(c.maxFileSizeBytes);
  const storageLimit = Number(c.storageLimitBytes);
  if (!Number.isFinite(maxFileSize) || maxFileSize < 1 || !Number.isFinite(storageLimit) || storageLimit < 1) {
    return res.status(500).json({ error: "Invalid server upload limits." });
  }

  // Important: multipart fields are not guaranteed to arrive before the file part.
  // The previous version checked the password inside the file handler, which could
  // reject every upload when Busboy delivered the file before the password field.
  const bb = Busboy({
    headers: req.headers,
    limits: { files: 1, fileSize: maxFileSize }
  });

  const id = crypto.randomBytes(12).toString("hex");
  const temp = filePath(id) + ".part";
  let filename = "file";
  let mime = "application/octet-stream";
  let password = "";
  let written = 0;
  let fileSeen = false;
  let fileLimitHit = false;
  let storageLimitHit = false;
  let parseError = null;
  let out = null;
  let fileFinished = false;
  let responseSent = false;

  const cleanup = () => {
    try { out?.destroy(); } catch {}
    try { fs.unlinkSync(temp); } catch {}
  };
  const fail = (status, message) => {
    if (responseSent) return;
    responseSent = true;
    cleanup();
    res.status(status).json({ error: message });
  };

  bb.on("field", (name, val) => {
    if (name === "password") password = String(val);
  });

  bb.on("file", (name, file, info) => {
    if (fileSeen) {
      file.resume();
      return;
    }
    fileSeen = true;
    filename = safeName(info.filename || "file");
    mime = info.mimeType || "application/octet-stream";

    const used = bytesUsed();
    if (used >= storageLimit) {
      storageLimitHit = true;
      file.resume();
      return;
    }

    out = fs.createWriteStream(temp);
    file.on("data", chunk => {
      written += chunk.length;
      if (used + written > storageLimit && !storageLimitHit) {
        storageLimitHit = true;
        try { file.unpipe(out); } catch {}
        // Keep consuming the multipart stream, but stop writing bytes once the
        // total storage limit is crossed. This lets the output stream close
        // cleanly so the request can return a proper 413 response.
        try { file.resume(); } catch {}
      }
    });
    file.on("limit", () => { fileLimitHit = true; });
    file.on("error", () => {});
    file.on("end", () => { fileFinished = true; });
    file.pipe(out);
  });

  bb.on("error", e => {
    parseError = e;
    fail(400, e.message || "Invalid upload.");
  });

  bb.on("finish", () => {
    // Wait until the write stream has actually flushed before renaming/reading it.
    const finalize = () => {
      if (responseSent) return;
      if (!fileSeen) return fail(400, "File is required.");
      if (!password || password.length < 4) return fail(400, "Password must be at least 4 characters.");
      if (fileLimitHit || written > maxFileSize) return fail(413, "Upload exceeds the configured maximum file size.");
      if (storageLimitHit || bytesUsed() > storageLimit) return fail(413, "Upload exceeds the configured storage limit.");
      if (parseError) return fail(400, parseError.message || "Invalid upload.");

      try {
        const now = Date.now();
        const hp = hashPassword(password);
        const m = {
          id,
          name: filename,
          mime,
          size: written,
          salt: hp.salt,
          hash: hp.hash,
          createdAt: now,
          expiresAt: now + Number(c.expiryHours) * 3600000
        };
        fs.renameSync(temp, filePath(id));
        writeMeta(m);
        const base = String(c.publicBaseUrl || "").replace(/\/$/, "");
        responseSent = true;
        res.json({
          ok: true,
          id,
          name: filename,
          size: written,
          shareUrl: `${base}/s/${id}`,
          sharePath: `/s/${id}`
        });
      } catch (e) {
        fail(500, `Could not save upload: ${e.message}`);
      }
    };

    if (out && !out.destroyed) {
      out.once("finish", finalize);
      out.once("error", () => fail(500, "Could not write uploaded file."));
      // If Busboy finished before the stream's finish event, finalize will run there.
    } else {
      finalize();
    }
  });

  req.on("aborted", () => {
    cleanup();
    responseSent = true;
  });
  req.pipe(bb);
});

app.get("/api/file/:id", (req, res) => {
  const m = readMeta(req.params.id);
  if (!m) return res.status(404).json({ error: "File not found" });
  if (Date.now() > m.expiresAt) return res.status(410).json({ error: "File expired" });
  res.json({ id: m.id, name: m.name, mime: m.mime, size: m.size, expiresAt: m.expiresAt });
});

app.post("/api/download/:id/authorize", (req, res) => {
  const m = readMeta(req.params.id);
  if (!m) return res.status(404).json({ error: "File not found" });
  if (Date.now() > m.expiresAt) return res.status(410).json({ error: "File expired" });
  if (!checkPassword(String(req.body?.password || ""), m)) return res.status(403).json({ error: "Wrong password" });
  const token = crypto.randomBytes(32).toString("hex");
  downloadTokens.set(token, { id: m.id, expiresAt: Date.now() + DOWNLOAD_TOKEN_MS });
  res.json({ ok: true, downloadUrl: `/api/download/${m.id}?token=${token}` });
});

app.get("/api/download/:id", (req, res) => {
  const entry = downloadTokens.get(String(req.query.token || ""));
  if (!entry || entry.id !== req.params.id || entry.expiresAt < Date.now()) return res.status(403).send("Download authorization expired. Return to the share page and try again.");
  downloadTokens.delete(String(req.query.token || ""));
  const m = readMeta(req.params.id);
  if (!m || Date.now() > m.expiresAt) return res.status(410).send("File expired");
  const fp = filePath(m.id);
  if (!fs.existsSync(fp)) return res.status(404).send("File data missing");
  const stat = fs.statSync(fp), range = req.headers.range;
  res.setHeader("Content-Type", m.mime);
  res.setHeader("Content-Disposition", `attachment; filename="${m.name.replace(/"/g, "")}"`);
  res.setHeader("Accept-Ranges", "bytes");
  if (range) {
    const match = /bytes=(\d*)-(\d*)/.exec(range);
    if (match) {
      let start = match[1] ? Number(match[1]) : 0, end = match[2] ? Number(match[2]) : stat.size - 1;
      if (end >= stat.size) end = stat.size - 1;
      if (start > end || start >= stat.size) return res.status(416).end();
      res.status(206).setHeader("Content-Range", `bytes ${start}-${end}/${stat.size}`);
      res.setHeader("Content-Length", end - start + 1);
      return fs.createReadStream(fp, { start, end }).pipe(res);
    }
  }
  res.setHeader("Content-Length", stat.size);
  fs.createReadStream(fp).pipe(res);
});

app.get("/api/admin/files", requireAdmin, (req, res) => {
  purgeExpired();
  const arr = fs.readdirSync(META).filter(x => x.endsWith(".json")).map(x => readMeta(x.slice(0, -5))).filter(Boolean).sort((a, b) => b.createdAt - a.createdAt).map(m => ({ ...m, hash: undefined, salt: undefined }));
  res.json({ files: arr, usedBytes: bytesUsed(), config: readConfig() });
});
app.delete("/api/admin/files/:id", requireAdmin, (req, res) => {
  const id = req.params.id; for (const p of [filePath(id), metaPath(id)]) try { fs.unlinkSync(p); } catch {}
  res.json({ ok: true });
});
app.get("/api/admin/config", requireAdmin, (req, res) => { const c = readConfig(); res.json({ ...c, adminPassword: undefined }); });
app.post("/api/admin/config", requireAdmin, (req, res) => {
  const c = readConfig(), b = req.body || {};
  for (const k of ["storageLimitBytes", "maxFileSizeBytes", "expiryHours"]) if (b[k] !== undefined) { const n = Number(b[k]); if (!Number.isFinite(n) || n < 1) return res.status(400).json({ error: `Invalid ${k}` }); c[k] = n; }
  for (const k of ["serverName", "publicBaseUrl", "apiBaseUrl"]) if (typeof b[k] === "string") c[k] = b[k].trim();
  if (typeof b.adminPassword === "string" && b.adminPassword.length >= 8) c.adminPassword = b.adminPassword;
  saveConfig(c); res.json({ ...c, adminPassword: undefined });
});

app.get("/s/:id", (req, res) => {
  const m = readMeta(req.params.id), c = readConfig();
  if (!m) return res.status(404).send("File not found");
  if (Date.now() > m.expiresAt) return res.status(410).send("File expired");
  const title = escapeHtml(m.name);
  const base = String(c.publicBaseUrl || "").replace(/\/$/, "");
  const ogImage = `${base || ""}/og-image.svg`;
  res.send(`<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><meta name="theme-color" content="#4f46e5"><link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin><link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800;900&display=swap" rel="stylesheet"><meta property="og:title" content="Download ${title} — ${escapeHtml(c.serverName)}"><meta property="og:description" content="Password-protected file • Built by Sahal"><meta property="og:image" content="${escapeHtml(ogImage)}"><title>Download ${title}</title><style>:root{font-family:Inter,ui-sans-serif,system-ui,-apple-system,"Segoe UI",Roboto,Arial,sans-serif;color:#111827;font-synthesis:none;text-rendering:optimizeLegibility;-webkit-text-size-adjust:100%}*{box-sizing:border-box}html{min-height:100%}body{display:grid;place-items:center;min-height:100vh;min-height:100dvh;margin:0;padding:16px;background:radial-gradient(circle at top,#fff 0,#f5f7ff 55%,#eef2ff 100%)}button,input{font:inherit}button{touch-action:manipulation}.box{background:rgba(255,255,255,.97);padding:clamp(22px,6vw,34px);border:1px solid rgba(99,102,241,.08);border-radius:24px;width:min(460px,100%);box-shadow:0 20px 60px rgba(0,0,0,.08)}.brand{font-weight:900;color:#4f46e5;font-size:clamp(22px,6vw,28px);letter-spacing:-.8px}.name{font-size:clamp(21px,6vw,28px);font-weight:800;margin-top:26px;overflow-wrap:anywhere;line-height:1.2}.sub{color:#64748b;line-height:1.5}.input{width:100%;min-height:50px;padding:13px;box-sizing:border-box;border:1px solid #cbd5e1;border-radius:12px;margin:14px 0;outline:none}.input:focus{border-color:#818cf8;box-shadow:0 0 0 3px rgba(99,102,241,.12)}button{width:100%;min-height:50px;padding:14px;border:0;border-radius:12px;background:#4f46e5;color:white;font-weight:800;cursor:pointer}button:disabled{opacity:.6}footer{text-align:center;color:#94a3b8;font-size:12px;margin-top:25px}.credit{margin-top:8px}@media(max-width:420px){body{padding:10px}.box{border-radius:20px}}
</style></head><body><div class="box"><div class="brand">${escapeHtml(c.serverName)}</div><div class="name">${title}</div><p class="sub">Enter the password to download this file.</p><input id="p" class="input" type="password" placeholder="Download password" autocomplete="off"><button id="b" onclick="go()">Unlock & Download</button><p id="s" class="sub"></p><footer>Built by Sahal<div class="credit">FriendDrop • Personal file sharing</div></footer></div><script>async function go(){const b=document.getElementById('b'),s=document.getElementById('s');b.disabled=true;s.textContent='Checking password…';try{const r=await fetch('/api/download/${m.id}/authorize',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({password:document.getElementById('p').value})});const d=await r.json();if(!r.ok)throw new Error(d.error||'Unable to download');s.textContent='Starting download…';location.href=d.downloadUrl}catch(e){s.textContent=e.message;b.disabled=false}}</script></div></body></html>`);
});

app.use(express.static(path.join(__dirname, "public")));
app.get("/", (req, res) => res.sendFile(path.join(__dirname, "public", "index.html")));
app.listen(process.env.PORT || 8787, () => console.log(`FriendDrop server running on http://localhost:${process.env.PORT || 8787}`));
