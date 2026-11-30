# FriendDrop Beta

> ⚠️ **BETA:** FriendDrop is still under development and is not considered 100% production-ready. Expect bugs, breaking changes, and possible data loss. Keep backups of important files.

> Simple, private file sharing from your own PC.

**FriendDrop** lets you upload files to your own computer and share them with friends using a simple link. It is designed to be lightweight, easy to understand, and self-hosted.

[Features](#features) · [Releases](#releases) · [Installation](#installation) · [How-it-works](#how-it-works) · [Security](#security) · [Legal](#legal) · [Contributing](#contributing)

---

## ✨ Features

- 📁 Upload and share large files
- 🔐 Password-protected downloads
- ⏱️ Optional link expiry
- 💾 Your PC is the storage
- 🌐 Optional Cloudflare Quick Tunnel for public access
- 📱 Responsive interface for phones and PCs
- 🖥️ Windows launcher
- 🧩 Open-source code
- ⚙️ Configurable storage and file-size limits

## 📸 Screenshots

Add screenshots of the FriendDrop interface here:

```text
docs/screenshots/
├── home.png
├── upload.png
└── download.png
```

## 📦 Releases

Official FriendDrop builds are published on the GitHub **Releases** page.

👉 **[View all FriendDrop releases](../../releases)**

Each release may include:

- 🖥️ `FriendDrop.exe` — Windows launcher
- 🔐 `SHA256SUMS.txt` — checksum for verifying the download
- 📝 Release notes describing changes, fixes, and known issues

> ⚠️ **Beta notice:** FriendDrop is still under active development. Always read the release notes before installing a new version, and keep backups of important files.

The `release/` folder in this repository contains release-related files for development/reference. **The GitHub Releases page is the official place for users to download published versions.**

## 🚀 Installation

### Requirements

- Windows 10/11
- Node.js LTS
- Internet connection for public sharing
- `cloudflared` only if you want public links through a Cloudflare Quick Tunnel

### Option 1 — FriendDrop.exe

1. Download the latest `FriendDrop.exe` from **Releases**.
2. Put it in a normal folder such as `C:\FriendDrop`.
3. Double-click `FriendDrop.exe`.
4. Follow the instructions shown by the launcher.
5. Keep FriendDrop running while you are sharing files.

> The launcher does not include Node.js or Cloudflared. These are installed separately.

### Option 2 — Run from source

```powershell
git clone https://github.com/YOUR-USERNAME/FriendDrop-Beta.git
cd FriendDrop-Beta\server
npm install
npm start
```

Then open:

```text
http://localhost:8787
```

## 🌐 Public sharing

FriendDrop can use a Cloudflare Quick Tunnel to make the local server reachable from the internet.

The tunnel address can change when the application is restarted. For permanent hosting, use a properly configured named Cloudflare Tunnel and your own domain.

**Never expose your admin password or private files publicly.**

## 🔄 How it works

```text
Your PC
  │
  ├── FriendDrop server
  │       │
  │       └── Stores uploaded files locally
  │
  └── Cloudflare Quick Tunnel
          │
          ▼
       Internet
          │
          ▼
      Your friend
```

FriendDrop is self-hosted: your computer provides the storage and server.

## 🔒 Security

FriendDrop includes:

- Password-protected downloads
- Hashed admin credentials
- Configurable upload limits
- Link expiry
- Local file storage
- No requirement to upload your files to a third-party storage provider

### Antivirus warning

Windows Defender or another antivirus product may sometimes warn about an unsigned `.exe`, especially when it is downloaded from the internet.

This does **not automatically mean the program is malware**.

For maximum transparency:

1. Inspect the source code.
2. Build the launcher yourself.
3. Compare the SHA-256 checksum when appropriate.
4. Scan the downloaded file with your antivirus.
5. Do not use modified copies from unofficial websites.

No developer can honestly guarantee that software will be detected as safe by every antivirus product on every computer.

## 🧪 Verify the release

On Windows PowerShell:

```powershell
Get-FileHash .\FriendDrop.exe -Algorithm SHA256
```

Compare the result with `release/SHA256SUMS.txt`.

## 🛠️ Building the launcher

The launcher source is included in:

```text
launcher/
```

Build instructions are available in:

```text
docs/BUILD.md
```

## 📂 Project structure

```text
FriendDrop-Beta/
├── launcher/          # Windows launcher source
├── server/            # FriendDrop web server
├── assets/            # Application assets
├── docs/              # Documentation
├── release/           # Release files/checksums
├── LICENSE
├── PRIVACY.md
├── SECURITY.md
└── TERMS.md
```

## ⚖️ Legal

FriendDrop is provided as open-source software.

You are responsible for how you deploy and use it. Do not use FriendDrop to share copyrighted material without permission, illegal content, stolen data, malware, or other material that violates applicable law.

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
