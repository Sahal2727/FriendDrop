# Build

The repository contains the FriendDrop server and Windows launcher source.

## Server

```powershell
cd server
npm install
npm start
```

## Launcher

The launcher source is in `launcher/`.

Build it using the Go toolchain and the documented Windows resource/icon process used for the release.

The release executable is stored under `release/`.

Always build and test releases from a clean checkout.
