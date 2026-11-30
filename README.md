# FriendDrop Beta

> ⚠️ **BETA:** FriendDrop is still under development. Bugs, breaking changes, or data loss are possible. Keep backups of important files.

> **Simple, private file sharing from your own PC.**

FriendDrop lets you upload files to your own computer and give friends a download link.

## 🚀 Want to install FriendDrop?

**Start here:** [Complete Installation Guide](docs/INSTALL.md)

The installation guide explains:
- What you need to install
- What to download
- Where to download it
- How to start FriendDrop
- The first-time admin username and password
- How to change the admin password
- How to make a public sharing link
- How to use the Admin Panel
- How to run FriendDrop from source

## ✨ Features

- 📁 Share large files with chunked uploads
- 🔐 Password-protected downloads
- ⏱️ Automatic link expiry
- 💾 Files are stored on your own PC
- 🌐 Optional public sharing with Cloudflare Quick Tunnel
- 📱 Works on phones and PCs
- 🖥️ Windows launcher
- ⚙️ Storage and file-size settings
- 🗑️ Admin file management
- 🧩 Open-source

## 🔐 First-time Admin Login

The default admin login in the included configuration is:

**Username:** `admin`  
**Password:** `CHANGE-ME`

> ⚠️ **Important:** Change the default password as soon as you log in. Do not share your admin password with anyone.

The Admin Panel lets you manage your FriendDrop server.

## ⚙️ Admin Panel

The Admin Panel is the place where you control FriendDrop.

You can:

- 📊 Check how much storage is being used
- 📁 View uploaded files
- 🗑️ Delete files
- ⚙️ Change the storage limit
- 📦 Change the maximum file size
- ⏱️ Change file expiry time
- 🌐 Change public/API URLs
- 🔐 Change the admin password

**In simple words:** if you want to control your FriendDrop server, use the Admin Panel.

## 📸 Screenshots

### File selection

![FriendDrop file selection](docs/screenshots/01-file-selected.png)

### Share link created

![FriendDrop share link](docs/screenshots/02-share-link-created.png)

### Password-protected download

![FriendDrop password download](docs/screenshots/03-password-download.png)

### Large-file chunked upload

![FriendDrop chunked large-file upload](docs/screenshots/04-chunked-large-upload.png)

## 📦 Download

Download FriendDrop from the **GitHub Releases** page:

**[Download the latest FriendDrop release](../../releases)**

For normal Windows users, the main file you need is:

`FriendDrop.exe`

> The launcher does **not** include Node.js or Cloudflared. Follow the [Installation Guide](docs/INSTALL.md) to install the required software.

## 🖥️ What you need

For the easiest setup:

- Windows 10 or Windows 11
- Node.js LTS
- `cloudflared` if you want public internet links
- FriendDrop.exe

You do **not** need Node.js to understand or edit the FriendDrop website, but the FriendDrop server requires Node.js to run.

## 🚀 Quick Start

For the complete instructions, use the [Installation Guide](docs/INSTALL.md).

The basic process is:

1. Install Node.js LTS.
2. Install `cloudflared` if you want public sharing.
3. Download `FriendDrop.exe` from Releases.
4. Start FriendDrop.
5. Open the local FriendDrop page.
6. Log in to the Admin Panel with:
   - Username: `admin`
   - Password: `CHANGE-ME`
7. Change the default admin password.
8. Upload a file.
9. Create a share link.
10. Send the link and download password to your friend.

## 🌐 Public Sharing

FriendDrop can use a **Cloudflare Quick Tunnel** to make your local server accessible from the internet.

The public address can change when FriendDrop is restarted.

For permanent hosting, use a properly configured Cloudflare named tunnel and your own domain.

> 🔒 Never share your Admin Panel password with friends.

## 📦 File Limits

The default configuration includes:

- **Storage limit:** 10 GB
- **Maximum file size:** 5 GB
- **Default link expiry:** 72 hours
- **Upload chunk size:** 8 MiB

These settings can be changed from the Admin Panel.

## 🔄 Large File Uploads

FriendDrop splits large uploads into smaller **8 MiB chunks**.

This means a large file does not have to be sent as one huge request. Failed chunks can be retried, making large uploads more reliable.

## 🔄 How FriendDrop Works

```text
Your PC
  │
  ├── FriendDrop server
  │       │
  │       └── Stores your files locally
  │
  └── Cloudflare Quick Tunnel (optional)
          │
          ▼
       Internet
          │
          ▼
      Your friend
```

Your PC is the server and storage.

## 🔒 Security

FriendDrop includes:

- Password-protected downloads
- Hashed passwords for shared files
- Hashed admin credentials in the server's intended security model
- Admin authentication
- Configurable upload limits
- Link expiry
- Local file storage

> FriendDrop is beta software. Do not use it for highly sensitive files unless you understand and accept the risks.

### Antivirus Warning

Windows Defender or another antivirus program may warn about an unsigned `FriendDrop.exe`.

An antivirus warning does not automatically prove that a program is malware.

For maximum safety:

1. Download releases from this GitHub repository.
2. Inspect the source code.
3. Scan the executable with your antivirus.
4. Verify the SHA-256 checksum when provided.
5. Do not use modified copies from unofficial websites.

## 🧪 Verify a Release

On Windows PowerShell:

```powershell
Get-FileHash .\FriendDrop.exe -Algorithm SHA256
```

Compare the result with the checksum supplied with the release.

## 🛠️ Run From Source

If you prefer not to use the launcher:

```powershell
git clone https://github.com/Sahal2727/FriendDrop-Beta.git
cd FriendDrop-Beta\server
npm install
npm start
```

Then open:

```text
http://localhost:8787
```

See the [Complete Installation Guide](docs/INSTALL.md) for more details.

## 📂 Project Structure

```text
FriendDrop-Beta/
├── launcher/          # Windows launcher source
├── server/            # FriendDrop server
├── assets/            # Application assets
├── docs/              # Documentation
├── release/           # Release files/checksums
├── LICENSE
├── PRIVACY.md
├── SECURITY.md
└── TERMS.md
```

## ⚖️ Legal

FriendDrop is open-source software.

You are responsible for how you use and deploy it. Do not use FriendDrop to share copyrighted material without permission, illegal content, stolen data, malware, or other material that violates applicable law.

See:

- [Terms & Conditions](TERMS.md)
- [Privacy Policy](PRIVACY.md)
- [Security Policy](SECURITY.md)

### Disclaimer

The software is provided **"AS IS"**, without warranties of any kind, to the extent permitted by applicable law.

The developer is not responsible for data loss, unauthorized access, misuse, system damage, network issues, third-party service failures, or other damages resulting from use of the software.

## 🤝 Contributing

Pull requests and improvements are welcome.

Before submitting a pull request:

- Keep changes focused.
- Do not include passwords, tokens, personal files, or private configuration.
- Explain what the change does.
- Test your changes locally.

## 📄 License

FriendDrop is released under the **MIT License**. See [LICENSE](LICENSE).

---

**Built by Sahal**
