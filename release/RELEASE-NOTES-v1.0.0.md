# 🎉 FriendDrop v1.0.0 — First Stable Release

Share files from your own Windows PC with FriendDrop. Your computer hosts the files, and each share can be protected with a download password.

## ✨ What’s included

- 📂 Self-hosted file sharing from your Windows PC
- 🔐 Password-protected downloads
- 📦 Chunked uploads for large files
- ⏱️ Share expiry and configurable limits
- ⚙️ Admin Panel for managing shares and settings
- ☁️ Cloudflare Quick Tunnel support for sharing outside your network

## 🚀 Getting started

1. Install Node.js LTS. Install `cloudflared` if you want public tunnel links.
2. Extract the release ZIP, then manually extract `server.zip` into the project folder.
3. Open PowerShell in the extracted `server` folder and run `npm install`.
4. Double-click `START_FRIENDDROP.bat` and keep FriendDrop running while friends download.

See `README.md` and `docs/INSTALL.md` for setup details. The Admin Panel is available at <http://localhost:8787/admin-panel.html> while FriendDrop is running.

## ℹ️ Notes

- Files are stored on the host PC; keep it powered on and connected during downloads.
- Cloudflare Quick Tunnel URLs can change after FriendDrop restarts.
- Keep backups of important files and change the default Admin Panel password.