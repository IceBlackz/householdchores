# Security

## Exposing the app to the internet

1. Forward only the **web port** (`9011` on the host), through a reverse proxy with HTTPS such as Nginx Proxy Manager. Never publish HTTP to the internet: passwords would travel unencrypted.
2. Never forward port **9010**. It serves the PocketBase admin panel, which can run SQL and restore backups.
3. Use long, unique passwords. The app asks for at least 10 characters.
4. Update when a new version appears, and back up `pb_data` first.

A VPN such as WireGuard or Tailscale is safer still: nothing is reachable for strangers, and the app works the same.

## What protects the app

| Risk | Protection |
| --- | --- |
| Password guessing | 10 logins per minute per visitor, then a pause |
| Attack on the admin account | Admin panel and superuser login answer 404 on the web port |
| Members or cleaners giving themselves rights | Refused by the server, not only hidden in the app |
| Strangers viewing photos | Photos need a login and a link that expires after minutes |
| Malicious uploads | Only images, at most 10 MB |
| Injected scripts | Content Security Policy allows scripts from your server only |
| Links that point the app to a fake server | The app shows the address and asks first |
| A break-in through PocketBase | It runs without root rights and cannot change its own code |
| Tampered downloads during a build | Versions and checksums are pinned |
| Vulnerable packages | Weekly scan and automatic update proposals on GitHub |

The app contains no PHP and no JavaScript server framework. Attacks such as PHP2Shell do not apply to it, but may apply to other software on the same server.

## Settings

- `ALLOW_PUBLIC_ADMIN=true` allows the admin panel on the web port again. Leave it off when the app is reachable from the internet.
- Rate limits: PocketBase admin panel, **Settings > Application**.
- Nginx trusts `X-Forwarded-For` only from private addresses, so your reverse proxy must run on the same network.

## Known limits

- There is no two-factor login.
- The app keeps its login token on the phone. If a phone is lost, change that user's password: this signs out all their devices.
- HTTP is allowed so the app works on a home network without a certificate.

## Reporting a problem

Please use **Security > Report a vulnerability** on GitHub, not a public issue.
