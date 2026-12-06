# FriendDrop v1.1 — Windows setup guide

## Download from Releases

Download `FriendDrop-v1.1.zip` from [GitHub Releases](https://github.com/Sahal2727/FriendDrop/releases). The release ZIP is the prepared package; the repository source ZIP is intended for developers.

## Extract the downloaded ZIP

1. In File Explorer, right-click `FriendDrop-v1.1.zip` and choose **Extract All…**.
2. Choose a folder where your Windows account can create files, then select **Extract**.
3. Open the extracted `FriendDrop-v1.1` folder. Do not start the program from the ZIP preview.

## First launch

1. Make sure the PC is connected to the internet.
2. Double-click `START_FRIENDDROP.bat`.
3. On first use, FriendDrop automatically extracts `server.zip` and uses the included server dependencies. It reuses Node.js and cloudflared already installed on your PC, downloading either official runtime only if it is missing.
4. Wait for the launcher to show the public Cloudflare URL.

No manual extraction of `server.zip` is required. Any runtime FriendDrop downloads is saved in the extracted folder and reused on later launches.

For complete usage instructions, default limits, security notes, and troubleshooting, see the [main README](../README.md).