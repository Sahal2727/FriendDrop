# FriendDrop Installation Guide

Download FriendDrop from the [GitHub Releases page](https://github.com/Sahal2727/FriendDrop-Beta/releases) only. Use the prepared release ZIP for your version; avoid **Code → Download ZIP** to reduce setup problems caused by missing or mismatched files.

## Install and set up FriendDrop

1. Download the ready-to-use ZIP from GitHub Releases.
2. In File Explorer, right-click the downloaded ZIP, choose **Extract All…**, and extract it to a folder you can write to, such as `C:\FriendDrop`.
3. Open the extracted FriendDrop project folder and find `server.zip`.
4. Right-click `server.zip`, choose **Extract All…**, and set the destination to the project folder. The archive creates a `server` folder containing `server.js` and `package.json`.
5. Open the extracted `server` folder in File Explorer. Click the address bar, type `powershell`, and press Enter.
6. Install the server dependencies by running:

   ```powershell
   npm install
   ```

7. After npm finishes, return to the project folder and double-click `START_FRIENDDROP.bat`. Keep the launcher open while hosting.
8. Open the local sharing page at <http://localhost:8787>. Open the Admin Panel at <http://localhost:8787/admin-panel.html>.

To run the server manually instead of using the launcher, run `npm start` in the `server` folder. Press **Ctrl+C** in that PowerShell window to stop it. Manual server mode does not start a Cloudflare tunnel.