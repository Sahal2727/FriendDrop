# Privacy Policy

**Last updated:** 2026-12-01  
**Applies to:** FriendDrop v1.2.0-beta source and launcher

FriendDrop is self-hosted software. The computer on which you run it is the host. The project author does not receive the files on that computer through normal FriendDrop operation.

## Information stored by the host

The FriendDrop server stores uploaded file bytes locally under server/data/files. It stores file metadata under server/data/meta, such as the display name, size, content type, expiry information, and the salted password verifier used to protect a download. Expired shares are removed by the server's cleanup process.

The host configuration is stored in server/config.json. In this version, the administrator username and password are stored in that local configuration file. Protect the Windows account and FriendDrop folder, use a unique administrator password, and do not publish or share server/config.json.

The launcher writes temporary startup logs under the Windows user's TEMP folder. They can contain process output from Node.js, npm, and cloudflared. Remove those logs if they are no longer needed.

## Who can access data

People who can access the host computer or its files may be able to read FriendDrop's data folders and configuration. People who can reach a running server may interact with its public pages and available routes. Protect the administrator password and limit who receives the public tunnel URL.

## Cloudflare and other third parties

If you run cloudflared, requests pass through Cloudflare's network to the host. Cloudflare may process connection data and traffic according to its own terms and privacy policies. FriendDrop does not control that processing.

Some FriendDrop pages load the Inter font from Google Fonts. A visitor's browser may contact Google to retrieve that font, subject to Google's own terms and privacy practices. You can review the page source and remove or self-host the font if you do not want that request.

Node.js packages are installed from their package registries during first-run setup. Those services may receive ordinary network connection information from the host during downloads.

## No FriendDrop cloud account or analytics

FriendDrop does not require a FriendDrop account. The server source does not implement a FriendDrop-hosted file store or analytics service. This does not prevent third-party services that you choose to use, such as Cloudflare, Google Fonts, or the package registry, from processing requests they serve.

## Your responsibilities

As the host, you choose what data to store, how long to keep it, who can access it, and which external services to enable. Provide any notices or obtain any permissions required by the privacy and data-protection laws that apply to you. Keep backups of data you need and delete data you no longer need through the Admin Panel.

Read TERMS.md and SECURITY.md before making a server reachable from the internet.
