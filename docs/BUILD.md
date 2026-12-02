# Build

FriendDrop v1.2.0-beta is distributed as source with a Windows BAT launcher. It no longer builds or ships FriendDrop.exe.

## Server

    cd server
    npm install
    npm start

## Windows launcher

The launcher is START_FRIENDDROP.bat. It opens the lightweight PowerShell/Windows Forms URL window from START_FRIENDDROP.ps1. Node.js and Cloudflare start as hidden background processes.

The launcher waits for the local /health endpoint before opening the Quick Tunnel and reads both cloudflared output streams to find its public URL.
