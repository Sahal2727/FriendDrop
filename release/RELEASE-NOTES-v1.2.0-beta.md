# FriendDrop v1.2.0-beta

## Windows launcher

- START_FRIENDDROP.bat is now the recommended one-click launcher.
- This release no longer relies on FriendDrop.exe; the old executable is not included in the release ZIP.
- A compact window focuses on the public URL. It includes Copy Link and Stop Server and has no Open FriendDrop button.
- Node.js and cloudflared run with their console windows hidden.
- Startup and first-run dependency installation run in the background so the URL window remains responsive.
- The launcher waits for http://127.0.0.1:8787/health before starting Cloudflare Quick Tunnel.
- It reads both Cloudflare output streams, detects the trycloudflare.com URL, saves it to server/config.json, and reports errors when startup fails.

## Server packaging

The release ZIP contains the server source as a nested server.zip inside the FriendDrop-v1.2.0-beta folder. On first launch, a hidden helper extracts it into the server folder before Node.js starts. Leave server.zip beside START_FRIENDDROP.bat; no manual extraction is needed.

## FriendDrop features retained

The server, website, chunked uploads, Admin Panel, configurable storage and file-size limits, password-protected downloads, and link expiry remain part of the project.

## Requirements

- Windows 10 or 11
- Node.js LTS
- cloudflared installed and available in PATH, or at C:\cloudflared\cloudflared-windows-amd64.exe

Quick Tunnel addresses are temporary and can change after FriendDrop restarts.


## Documentation

The README and installation guide explain downloading the ZIP, running FriendDrop on the host PC, local storage locations, tunnel behavior, and shutdown. The project also includes expanded Terms and Conditions, Privacy Policy, Security Policy, contribution guidelines, and a community Code of Conduct.


## Public URL support

The Windows one-click launcher supports Cloudflare Quick Tunnel URLs only. It does not configure other tunnel providers or custom-domain tunnels. Quick Tunnel URLs are temporary and can change after a restart.
