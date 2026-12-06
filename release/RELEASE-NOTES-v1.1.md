# FriendDrop v1.1 ⚡

FriendDrop v1.1 improves large-file upload throughput while keeping setup simple.

## What's new

- 🚀 **Two 32 MiB chunks upload at once**, reducing waiting between requests.
- 🔁 **Retries and progress updates** are preserved for failed or completed chunks.
- 🔒 Each request remains below Cloudflare Quick Tunnel's 100 MB per-request limit.
- 📦 The prepared ZIP includes current server dependencies and reuses installed Node.js and cloudflared.

Upload speed still depends on the host PC's internet upload connection and storage speed. Download the prepared package from [GitHub Releases](https://github.com/Sahal2727/FriendDrop/releases).