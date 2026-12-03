# FriendDrop v1.0.0 — Quick Install and Use

This guide is for a Windows user who wants to host files from their own PC.

## What FriendDrop does

Your PC runs the FriendDrop server and stores the uploaded files. Cloudflare Quick Tunnel gives you a temporary public URL that connects friends to your PC.

    Friend's browser -> Cloudflare Quick Tunnel -> Your PC -> FriendDrop files on your disk

The one-click launcher in v1.0.0 supports **Cloudflare Quick Tunnel only**. It does not configure another tunnel provider or a custom-domain tunnel. The public URL can change whenever you restart FriendDrop.

Your PC must stay on, awake, connected to the internet, and running FriendDrop while friends use the link. Your disk space and internet upload bandwidth are used.

## 1. Install two free prerequisites

You need:

- Windows 10 or Windows 11
- Node.js LTS: install from [nodejs.org](https://nodejs.org/)
- Cloudflare cloudflared: install from [Cloudflare's downloads page](https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/downloads/)

Follow the installer prompts and accept the default options. FriendDrop does not include Node.js or cloudflared.

## 2. Download and extract FriendDrop

1. Download the FriendDrop v1.0.0 ZIP from the download link provided with this project. If the maintainer publishes a GitHub release asset, it will be on the [FriendDrop-Beta Releases page](https://github.com/Sahal2727/FriendDrop-Beta/releases).
2. In File Explorer, right-click the ZIP and select **Extract All…**.
3. Choose a folder you can write to, for example C:\FriendDrop.
4. Select **Extract**. Open the extracted FriendDrop-v1.0.0 folder.

The outer ZIP contains server.zip beside START_FRIENDDROP.bat. Leave server.zip in that folder. Do not open or extract it manually; the launcher unpacks it into the server folder on first start.

Do not try to start the program from the ZIP preview. This release starts with START_FRIENDDROP.bat and does not need FriendDrop.exe.

## 3. Start FriendDrop

1. Double-click START_FRIENDDROP.bat.
2. A small FriendDrop window opens. Node.js, the hidden extraction helper, npm, and Cloudflare run without visible terminal windows.
3. On first start, the helper unpacks server.zip into the server folder. FriendDrop then installs server dependencies in the background if needed. Allow a little extra time.
4. Wait until the window shows the public Cloudflare URL.

The launcher waits until the local server is ready before it starts Cloudflare. It then detects the Quick Tunnel URL and displays it. If startup fails, the window shows an error and recent output.

## 4. Change the admin password

The default first login is:

- Username: admin
- Password: CHANGE-ME

Open the public URL in your browser, find the Admin Panel, sign in, and change the password immediately. Choose a unique password that you do not use elsewhere. Do not send the admin password to friends.

**Protect the FriendDrop folder:** v1.0.0 stores the administrator username and password in server/config.json. Do not share that file or put the FriendDrop folder in a public/shared folder.

## 5. Upload and share a file

1. Open the public URL in your browser.
2. Choose a file and set its download password.
3. Wait for the upload to finish.
4. Copy the share link FriendDrop creates.
5. Send the link and its download password to the intended person.

Uploads are stored on your PC:

    FriendDrop-v1.0.0\server\data\files

File information is stored in:

    FriendDrop-v1.0.0\server\data\meta

The files are not saved to a FriendDrop cloud account. The default storage cap is 10 GB total; the default maximum file size is 5 GB. Large files upload in 8 MiB chunks. Shares expire after 72 hours by default. The Admin Panel lets you change supported limits and expiry settings.

Keep enough free disk space. Keep the PC on and online until the recipient finishes downloading. Use the Admin Panel to delete shares; keep separate backups of anything important.

## 6. Copy the URL and stop hosting

Use **Copy Link** in the launcher window. The launcher has no Open FriendDrop button; paste the copied URL into your browser yourself.

Keep the launcher window open while hosting. Click **Stop Server** or close the window when you are finished. The server and public link stop working. Restarting FriendDrop can create a different Cloudflare URL, so copy the new one before sharing again.

## 7. If something goes wrong

- **server.zip missing or damaged:** extract the complete outer FriendDrop ZIP again and leave server.zip beside START_FRIENDDROP.bat.
- **Node.js missing:** install Node.js LTS, then double-click START_FRIENDDROP.bat again.
- **cloudflared missing:** install cloudflared and make sure its installer added it to PATH. The launcher also checks C:\cloudflared\cloudflared-windows-amd64.exe.
- **URL never appears:** check your internet connection and the error text in the launcher. Restart once. The launcher waits up to 60 seconds for the Cloudflare URL.
- **Port 8787 is busy:** close another FriendDrop window or the program using that port, then try again.
- **Upload fails:** check the host PC’s free disk space and the size/storage limits in the Admin Panel.
- **Friend cannot download:** confirm FriendDrop is still running, the link has not expired, and the friend has the correct link and download password.

For help or security concerns, see the [FriendDrop repository](https://github.com/Sahal2727/FriendDrop-Beta), SECURITY.md, and the [Terms and Conditions](../TERMS.md).
