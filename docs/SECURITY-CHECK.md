# Security Check

For a downloaded release:

1. Download only from the official GitHub Releases page.
2. Scan `FriendDrop.exe` with Windows Security.
3. Check the SHA-256 hash:

```powershell
Get-FileHash .\FriendDrop.exe -Algorithm SHA256
```

4. Compare it with `release/SHA256SUMS.txt`.
5. If the hash does not match, do not run the file.

For maximum trust, build FriendDrop from source yourself.
