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


## Large uploads
The web client uses 8 MiB upload chunks. Each chunk is independently authenticated with a random upload token, and the server validates chunk size, index, total size, and the configured storage/file limits before finalizing a share.
