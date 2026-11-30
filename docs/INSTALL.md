# FriendDrop Installation Guide

This guide is for someone who has never used FriendDrop before.

Follow the steps in order.

---

## 1. What is FriendDrop?

FriendDrop lets you send files to your friends using your own PC.

Your PC stores the files. Your friend receives a link and enters the download password.

---

## 2. What do I need?

For the easiest Windows setup, you need:

- Windows 10 or Windows 11
- Node.js LTS
- `cloudflared` if you want to share files over the internet
- `FriendDrop.exe`

### What does each thing do?

**Node.js**  
Runs the FriendDrop server on your PC.

**cloudflared**  
Creates a public internet link to your FriendDrop server.

**FriendDrop.exe**  
Starts FriendDrop and helps run the application.

---

## 3. Download FriendDrop

Go to the repository's **Releases** page.

Download the latest release.

For normal Windows users, download:

```text
FriendDrop.exe
```

Do not download random copies from other websites.

---

## 4. Install Node.js

Install the current **Node.js LTS** version from the official Node.js website.

After installing it, open PowerShell and check:

```powershell
node --version
npm --version
```

If both commands show a version number, Node.js is installed correctly.

---

## 5. Install Cloudflared (optional)

You only need Cloudflared if you want your friends to access FriendDrop from outside your home network.

If you only want to use FriendDrop on your own PC, you can skip this step.

Install `cloudflared` and make sure the command can be found from PowerShell.

You can test it with:

```powershell
cloudflared --version
```

---

## 6. Put FriendDrop in its own folder

Create a folder such as:

```text
C:\FriendDrop
```

Put:

```text
FriendDrop.exe
```

inside it.

---

## 7. Start FriendDrop

Double-click:

```text
FriendDrop.exe
```

Keep the FriendDrop window/server running while you are sharing files.

Open the local address shown by the launcher.

The normal local address is:

```text
http://localhost:8787
```

---

## 8. First-time Admin Login

The default login is:

**Username**

```text
admin
```

**Password**

```text
CHANGE-ME
```

### ⚠️ Change this password immediately

The default password is only there so you can log in for the first time.

After logging in, open the Admin Panel and change the admin password.

Use a strong password that other people cannot guess.

---

## 9. Open the Admin Panel

The Admin Panel is where you manage your FriendDrop server.

You can use it to:

- See storage usage
- View uploaded files
- Delete files
- Change the storage limit
- Change the maximum file size
- Change file expiry time
- Change public/API URLs
- Change the admin password

Keep your Admin Panel password private.

---

## 10. Upload a file

On the main FriendDrop page:

1. Select your file.
2. Enter a password for the file.
3. Start the upload.
4. Wait until the upload finishes.
5. FriendDrop will create a share link.

### Large files

FriendDrop uploads large files in **8 MiB chunks**.

If a chunk fails, it can be retried instead of restarting the entire large upload.

The default maximum file size is:

```text
5 GB
```

The default total storage limit is:

```text
10 GB
```

These limits can be changed in the Admin Panel.

---

## 11. Send the file to your friend

After the upload finishes, FriendDrop gives you a share link.

Send your friend:

**1. The share link**

and

**2. The file's download password**

Your friend opens the link and enters the download password.

---

## 12. Public sharing

If you installed Cloudflared and the launcher starts a Quick Tunnel, FriendDrop can provide a public internet address.

Your friend can use that public address even when they are not on your Wi-Fi.

### Important

Your PC must stay:

- Powered on
- Connected to the internet
- Running FriendDrop

If your PC is turned off, the files cannot be downloaded.

### Quick Tunnel addresses can change

A Cloudflare Quick Tunnel address may change when FriendDrop is restarted.

If you need a permanent address, configure a Cloudflare named tunnel and your own domain.

---

## 13. Where are my files stored?

FriendDrop stores uploaded files on your own PC.

The server uses:

```text
server/data/files
```

for file data and:

```text
server/data/meta
```

for file information.

**Do not randomly delete files from these folders while FriendDrop is running.**

Use the Admin Panel to delete shared files.

---

## 14. Run FriendDrop from source

If you want to run the project without the Windows launcher:

Open PowerShell:

```powershell
git clone https://github.com/Sahal2727/FriendDrop-Beta.git
cd FriendDrop-Beta\server
npm install
npm start
```

Then open:

```text
http://localhost:8787
```

---

## 15. Important security tips

- Change `CHANGE-ME` immediately.
- Never share your Admin Panel password.
- Use a different download password for important files.
- Do not upload private or sensitive files unless you understand the risks.
- Keep backups of important files.
- Only download FriendDrop from the official GitHub repository/release page.
- Do not use modified copies from random websites.

---

## 16. Stopping FriendDrop

When you are finished sharing files, stop the FriendDrop server/launcher.

If you stop the server, your friends will no longer be able to access your files.

---

## 17. Quick Troubleshooting

### FriendDrop does not start

Check that Node.js is installed:

```powershell
node --version
```

### Public link does not work

Check that:

```powershell
cloudflared --version
```

works and that your internet connection is active.

### Friend cannot download the file

Make sure:

- FriendDrop is still running.
- Your PC is still connected to the internet.
- The link has not expired.
- Your friend is using the correct download password.

### Upload fails

For large files, make sure you are using the current FriendDrop version with chunked uploads.

Also check the Admin Panel's storage and maximum file-size limits.

---

## 18. Done! 🎉

You are now ready to use FriendDrop.

**Basic workflow:**

```text
Start FriendDrop
      ↓
Log in to Admin Panel
      ↓
Change default password
      ↓
Upload file
      ↓
Get share link
      ↓
Give link + download password to friend
      ↓
Friend downloads file
```

**Built by Sahal**
