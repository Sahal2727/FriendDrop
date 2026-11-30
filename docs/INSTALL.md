# Installation

## Windows

1. Install Node.js LTS.
2. Install Cloudflare Tunnel (`cloudflared`) if public sharing is required.
3. Download `FriendDrop.exe` from the GitHub Releases page.
4. Run it.
5. Open the local FriendDrop page shown by the launcher.

For source installation:

```powershell
cd server
npm install
npm start
```

Open `http://localhost:8787`.

## Important

The PC must remain powered on while it is acting as the FriendDrop server.


### Large files
FriendDrop uses 8 MiB chunked upload requests. This allows large files to be uploaded through services that impose per-request upload limits. The configured maximum file size is still enforced by FriendDrop.
