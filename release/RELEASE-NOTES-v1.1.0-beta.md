# FriendDrop Beta v1.1.0 — Chunked Uploads

## What changed
- Added 8 MiB chunked upload API.
- Large files no longer need to travel as one giant HTTP request.
- Added automatic retry for failed chunks (up to 3 attempts).
- Added upload-session validation and cleanup.
- Preserved password protection, expiration, storage limits, and download range support.
- Updated the Windows launcher to ship the new upload implementation.

## Why
A single 1 GB upload can be rejected by an HTTP proxy before it reaches FriendDrop. Splitting the file into small requests avoids that per-request bottleneck while FriendDrop still enforces the configured total file-size limit.

## Beta
This is still a beta release. Keep backups of important files and report problems through GitHub Issues.

## 📸 Screenshot

The included screenshot `docs/screenshots/04-chunked-large-upload.png` shows a large file being uploaded with chunk progress (for example, `Uploading 66% (86/128)`).
