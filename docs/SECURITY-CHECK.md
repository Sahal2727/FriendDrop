# Security Check

For a downloaded release:

1. Download the FriendDrop v1.2.0-beta ZIP only from the official GitHub Releases page.
2. Extract it and inspect the source files before running the launcher if you want to review the code.
3. Start FriendDrop with START_FRIENDDROP.bat. This release does not include or rely on FriendDrop.exe.
4. Change the default admin password immediately. In this version, that password is stored in server/config.json, so protect the extracted folder and do not publish the config file.
5. Keep backups of important files.

The web client uses 8 MiB upload chunks. Each chunk is independently authenticated with a random upload token, and the server validates chunk size, index, total size, and the configured storage/file limits before finalizing a share.
