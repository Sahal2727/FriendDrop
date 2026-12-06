<div align="center">
  <img src="assets/FriendDrop-logo.png" alt="FriendDrop logo" width="420">
  <h1>FriendDrop v1.1</h1>
  <p><strong>Share big files directly from your own Windows PC. 🔒📁</strong></p>
  <p>Private, password-protected file sharing with your PC in control.</p>
</div>

---

## ✨ What is FriendDrop?

FriendDrop turns your Windows PC into a personal file-sharing server. Choose a file, protect it with a download password, and share the generated link. The file stays on your PC while your recipient downloads it.

FriendDrop uses Cloudflare Quick Tunnel to provide a public link. The free Quick Tunnel URL is temporary and can change whenever you restart FriendDrop. Your PC must stay on, connected to the internet, and running FriendDrop while someone uploads or downloads a file.

## 🚀 Download FriendDrop

**Download the latest ZIP from [GitHub Releases](https://github.com/Sahal2727/FriendDrop/releases).** Releases contain the ready-to-use download. Avoid downloading the repository source with **Code → Download ZIP**; that is intended for developers and may not match the prepared release package.

## 🧰 Install and start

### First use

1. Download `FriendDrop-v1.1.zip` from the [Releases page](https://github.com/Sahal2727/FriendDrop/releases).
2. In File Explorer, right-click the ZIP and choose **Extract All…**. Choose a folder where your Windows account can create files, then select **Extract**.
3. Open the extracted `FriendDrop-v1.1` folder.
4. Double-click **`START_FRIENDDROP.bat`**.
5. On the first launch, FriendDrop automatically extracts the included `server.zip` and uses the packaged server dependencies. It reuses Node.js and cloudflared if they are already installed; it downloads the official Windows Node.js LTS runtime or Cloudflare `cloudflared` client only when either is missing. An internet connection is needed only for missing downloads. No manual server extraction is needed.
6. Wait for the FriendDrop window to show **FriendDrop is ready to share** and display your temporary Cloudflare link.

If a runtime is downloaded, the launcher saves it in the extracted FriendDrop folder. Later launches reuse it and skip completed setup steps. Keep the full folder together and do not launch the program from the ZIP preview.

### Every time you share

1. Double-click `START_FRIENDDROP.bat` and wait for the public link.
2. Open the link, choose a file, set a download password, and create the share link.
3. Send the recipient the share link and password separately.
4. Keep FriendDrop running until the recipient has finished downloading.
5. When finished, click **Stop Server** or close the FriendDrop window.

## ⚡ Faster large uploads

FriendDrop v1.1 uploads files in **32 MiB chunks, with two chunks in flight at once**. This reduces waiting between requests while keeping each request below Cloudflare Quick Tunnel's 100 MB per-request limit. Your PC, disk, and internet upload connection still affect the actual speed.

## 🛠️ Admin Panel

Open the public FriendDrop link, then visit **`/admin-panel.html`** on the same address to manage settings. For example, when the local server is running on your PC, use:

`http://localhost:8787/admin-panel.html`

The default first-login credentials are `admin` / `CHANGE-ME`. **Change the default admin password before sharing FriendDrop publicly.** Do not share your admin password or your `server/config.json` file.

## 📦 Default limits and storage

- 🗄️ Storage limit: **10 GB total**
- 📄 Maximum file size: **5 GB per file**
- ⏳ Share expiry: **72 hours** by default; configurable in the Admin Panel
- 🔐 Download links can be password-protected
- 💻 Files are stored on the host PC in `server/data/files`

Keep enough free disk space. The host PC uses its own disk and internet upload bandwidth. The recipient's download must finish before the share expires or is deleted.

## ℹ️ Important notes

- FriendDrop v1.1 is for **Windows 10/11, 64-bit**.
- The first launch needs an internet connection only if Node.js LTS or cloudflared is missing. The packaged server dependencies work offline.
- FriendDrop currently uses **Cloudflare Quick Tunnel**. Its public URL can change after a restart; share the new URL each time.
- Keep the PC awake and online while recipients use a share. Closing the launcher stops the server and public link.
- Do not share files you do not have permission to distribute. Use a strong, unique download password and send it through a separate channel.
- FriendDrop is self-hosted: you control the computer and storage, and you are responsible for keeping the PC, data, and credentials secure.

## 🧯 Troubleshooting

- **The first setup fails:** confirm the PC is online, close FriendDrop, and double-click `START_FRIENDDROP.bat` again. The setup can resume from already downloaded files.
- **Windows asks about a downloaded program:** FriendDrop downloads the official Node.js runtime and cloudflared executable during first setup. Review the publisher/source details before allowing them to run.
- **The public link does not appear:** wait up to a minute after the local server starts, check your internet connection, then restart FriendDrop.
- **Port 8787 is already in use:** close another FriendDrop instance or the program using that port, then launch again.
- **An upload fails:** check available disk space, your internet upload connection, and the configured file/storage limits.
- **A recipient cannot download:** keep the host PC and FriendDrop online, then verify the link, password, and expiry time.

## 🧑‍💻 Project links

- 📥 [Download releases](https://github.com/Sahal2727/FriendDrop/releases)
- 🏠 [FriendDrop repository](https://github.com/Sahal2727/FriendDrop)
- 🐛 [Report a bug](https://github.com/Sahal2727/FriendDrop/issues)

## 📄 License

See [LICENSE](LICENSE) for the project license. See [TERMS.md](TERMS.md), [PRIVACY.md](PRIVACY.md), and [SECURITY.md](SECURITY.md) for the related project information.

---

<p align="center">Made for simple, direct sharing. Your PC. Your files. Your control. 💙</p>