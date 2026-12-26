# Hosting

- Decided 2026-12-13: the always-on dedicated server (the same Godot project run headless with `--server`, server-authoritative) runs on Oracle Cloud Always Free (Frankfurt, VM.Standard.E2.1.Micro, Ubuntu 24.04). Live since 2026-12-14. Setup, deploy and admin details: `server/README.md`; update with `server/deploy.ps1` after merges that change server code.
- Hosting research (about 28 options checked against Dec 2026 pricing): Oracle Always Free first (keeps the Godot server; reclaim risk after 7 idle days; Pay As You Go with a small budget alert avoids it), Cloudflare Durable Objects second (no card, needs a TypeScript rewrite), Fly.io third. Biscu does not want to pay for hosting.
- Rejected: IP Host/Join and Tailscale (Biscu wants press-Play, same world); playit.gg tunnel.
- Current state (2026-12-25): Godot 4.8, Sector 1, protocol 34 (from PRs 69 and 70), and the friend's zip matches it. Biscu's own exe is newer (PR 72, protocol 35) and can't join until the server is updated. No redeploy unless Biscu says so; update the exe, the zip and the server together. The island (small or big) is set by `MI_ISLAND` in `/var/lib/monkey-island/server.env`.
- Backups: nightly off-machine backup and 10 rotated saves were planned (roadmap risks).
