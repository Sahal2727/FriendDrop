# Security Policy

## Reporting a vulnerability

Please do not publicly post sensitive security issues before they are fixed.

Open a private security report through GitHub's security features when available, or contact the repository owner privately. Do not include passwords, authentication tokens, private files, or personal information in public issues.

## Security expectations

FriendDrop is beta, self-hosted software. Keep Windows, Node.js, FriendDrop, and dependencies updated. Use a unique administrator password and limit who receives the public tunnel URL. A tunnel makes the server reachable from the internet; do not expose the Admin Panel unless you understand and accept the risks.

In v1.2.0-beta, the administrator username and password are stored in server/config.json. Protect the host's Windows account and the extracted project folder. Do not share or publish that file. Use an administrator password you do not use anywhere else.

Keep backups of important files. Do not treat password-protected download links as a replacement for host security.

## Release downloads

Download releases only from the official FriendDrop-Beta GitHub Releases page. v1.2.0-beta uses START_FRIENDDROP.bat and does not include or rely on FriendDrop.exe. The project does not publish an EXE checksum for this release.

## Large uploads

The web client uses 8 MiB upload chunks. Each chunk is independently authenticated with a random upload token, and the server validates chunk size, index, total size, and configured storage/file limits before finalizing a share.
