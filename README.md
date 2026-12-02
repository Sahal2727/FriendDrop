> **Download FriendDrop from GitHub Releases only.** Use the prepared release package for your version; avoid **Code → Download ZIP** to reduce missing-file and version-mismatch setup problems. [Open FriendDrop Releases](https://github.com/Sahal2727/FriendDrop-Beta/releases).

<p align="center">
  <img src="assets/FriendDrop-logo.png" alt="FriendDrop logo" width="440">
</p>

<h1 align="center">FriendDrop Beta</h1>

<p align="center">
  <strong>📁 Your PC. Your files. Your share links.</strong><br>
  Lightweight, password-protected file sharing hosted from your own Windows computer.
</p>

<p align="center">
  <strong>🧪 v1.2.0-beta</strong> &nbsp; • &nbsp;
  <strong>🖥️ Windows</strong> &nbsp; • &nbsp;
  <strong>☁️ Cloudflare Quick Tunnel</strong>
</p>

<p align="center">
  <a href="#-features">Features</a> ·
  <a href="#-screenshots">Screenshots</a> ·
  <a href="#-quick-start">Quick start</a> ·
  <a href="#-your-pc-hosts-the-files">Your storage</a> ·
  <a href="docs/INSTALL.md">Full guide</a>
</p>

---

## 👋 What is FriendDrop?

FriendDrop lets you upload a file to **your own PC** and share it with another person through a link protected by a download password.

Your Windows computer runs the FriendDrop server and stores the uploaded files on its own disk. A **Cloudflare Quick Tunnel** gives your friends a temporary public URL to reach your server.

> ⚠️ **This release supports Cloudflare Quick Tunnel only.** The one-click launcher does not configure other tunnel providers or custom-domain tunnels. The public URL can change when FriendDrop restarts.

## ✨ Features

- 📁 **Share files from your PC** — uploads stay on the host computer.
- 🔐 **Password-protected downloads** — choose a password for each file share.
- 🔄 **Chunked large uploads** — files upload in 8 MiB chunks, with retries for failed chunks.
- ⏱️ **Automatic expiry** — shares expire after the configured period.
- ⚙️ **Admin Panel** — manage files, storage and file-size limits, expiry, URLs, and your admin password.
- ☁️ **Cloudflare Quick Tunnel** — give friends a temporary public HTTPS URL.
- 📱 **Works in a browser** — friends can open the sharing page from phones and computers.
- 🪟 **Simple Windows launcher** — double-click START_FRIENDDROP.bat and copy the URL from the small launcher window.

## 📸 Screenshots

A quick look at the FriendDrop website in this repository:

<table>
  <tr>
    <td align="center" width="50%">
      <strong>📁 Choose a file</strong><br><br>
      <img src="docs/screenshots/01-file-selected.png" alt="FriendDrop file selection and password form" width="480">
    </td>
    <td align="center" width="50%">
      <strong>🔗 Share the generated link</strong><br><br>
      <img src="docs/screenshots/02-share-link-created.png" alt="FriendDrop share link created" width="480">
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <strong>🔐 Recipient password screen</strong><br><br>
      <img src="docs/screenshots/03-password-download.png" alt="Password-protected FriendDrop download screen" width="480">
    </td>
    <td align="center" width="50%">
      <strong>🚀 Large-file upload progress</strong><br><br>
      <img src="docs/screenshots/04-chunked-large-upload.png" alt="FriendDrop large-file chunk upload progress" width="480">
    </td>
  </tr>
</table>

## 🚀 Quick start

### 1️⃣ Install the two requirements

On the Windows PC that will host your files, install:

- [Node.js LTS](https://nodejs.org/)
- [Cloudflare cloudflared](https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/downloads/)

FriendDrop does not include these programs.

### 2️⃣ Download and extract

Download the **FriendDrop v1.2.0-beta ready-to-use ZIP** from the [FriendDrop-Beta Releases page](https://github.com/Sahal2727/FriendDrop-Beta/releases). Use the release download only; avoid **Code → Download ZIP** to reduce setup issues caused by missing or mismatched files.

Right-click the outer ZIP in File Explorer, select **Extract All…**, and extract it to a folder you can write to, such as **C:\FriendDrop**. Open the extracted **FriendDrop-v1.2.0-beta** folder.

### 3️⃣ Start FriendDrop

Before launching, manually extract the bundled **server.zip** into the FriendDrop project folder and install its dependencies using the steps below.

The release includes **server.zip** inside the project folder. Right-click `server.zip`, select **Extract All…**, and set the destination to the extracted FriendDrop project folder. The archive contains a `server` folder. Open that folder (the one containing `server.js` and `package.json`), open PowerShell there, and run:

```powershell
npm install
```

After installation finishes, double-click **START_FRIENDDROP.bat**. The launcher starts FriendDrop using the extracted server and its installed dependencies.

### 4️⃣ Copy your link and share

Wait for the launcher to show the Cloudflare URL, then click **Copy Link**. Paste the URL into your own browser or send it to the people you choose.

Keep the launcher window open while you are hosting. Click **Stop Server** or close the window when you are finished.

## 💾 Your PC hosts the files

FriendDrop uses the storage on the computer where it is running:

- 📦 Uploaded files: <code>server/data/files</code>
- 🧾 File details and expiry: <code>server/data/meta</code>

Your files are **not** saved to a FriendDrop cloud account. Your PC provides the disk space and internet upload bandwidth. Keep it powered on, awake, online, and running FriendDrop until your friends finish downloading.

### Default limits

| 📊 Setting | Default |
| --- | ---: |
| Total storage | 10 GB |
| Maximum size per file | 5 GB |
| Share expiry | 72 hours |
| Chunk size | 8 MiB |

You can adjust supported limits and expiry settings in the Admin Panel. Leave enough free disk space and keep your own backups of important files.

## 🔐 First-time admin setup

Open the Admin Panel at <http://localhost:8787/admin-panel.html> while FriendDrop is running.

The default Admin Panel login is:

- **Username:** admin
- **Password:** CHANGE-ME

Change the password immediately and use one that is unique. In v1.2.0-beta, the admin username and password are stored in <code>server/config.json</code> on the host PC. Protect the FriendDrop folder and never publish or send that file.

Anyone with your public URL can reach the FriendDrop pages. Share the URL carefully. A file’s download password protects that share; it does not make the host PC private.

## 🌐 How public sharing works

    🖥️ Your PC and its disk
              │
              ▼
       FriendDrop server
              │
              ▼
     Cloudflare Quick Tunnel
              │
              ▼
       🌍 Friend's browser

Cloudflare Quick Tunnel URLs are temporary and can change after a restart. The v1.2.0-beta launcher supports this Quick Tunnel flow only.

## 🙋 Quick answers

**Do my files go to FriendDrop cloud storage?**  
No. They stay in the data folders on your host PC.

**Can friends download files if my PC is off?**  
No. Your PC and FriendDrop must stay on and online.

**Will the URL stay the same after a restart?**  
Not necessarily. Copy the new URL from the launcher after starting FriendDrop again.

**Do I need to open server.zip myself?**  
Yes. Manually extract it into the project folder so it creates `server`, then run `npm install` in that folder before starting FriendDrop.

**What if the URL does not appear?**  
Check that Node.js, cloudflared, and your internet connection are working. The launcher shows an error if startup fails. See the [installation guide](docs/INSTALL.md) for help.

## 📚 Guides and project information

- 🚀 [Quick installation and hosting guide](docs/INSTALL.md)
- ⚖️ [Terms and Conditions](TERMS.md)
- 🕵️ [Privacy Policy](PRIVACY.md)
- 🛡️ [Security Policy](SECURITY.md)
- 🤝 [Contributing guidelines](CONTRIBUTING.md)
- 💬 [Community Code of Conduct](CODE_OF_CONDUCT.md)
- 📄 [MIT License](LICENSE)
- 📝 [v1.2.0-beta release notes](release/RELEASE-NOTES-v1.2.0-beta.md)

> 🧪 FriendDrop is beta software. Keep backups, change the default admin password, and share only files you are authorized to distribute.
