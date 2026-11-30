@echo off
powershell -NoProfile -Command "Get-Process node -ErrorAction SilentlyContinue | Stop-Process -Force; Get-Process cloudflared -ErrorAction SilentlyContinue | Stop-Process -Force"
echo FriendDrop stopped.
pause
