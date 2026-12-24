# Hosting

- Decided 2026-12-13: the always-on dedicated server (the same Godot project run headless with `--server`, server-authoritative) runs on Oracle Cloud Always Free (Frankfurt, VM.Standard.E2.1.Micro, Ubuntu 24.04). Live since 2026-12-14. Setup, deploy and admin details: `server/README.md`; update with `server/deploy.ps1` after merges that change server code.
- Hosting research (about 28 options checked against Dec 2026 pricing): Oracle Always Free first (keeps the Godot server; reclaim risk after 7 idle days; Pay As You Go with a small budget alert avoids it), Cloudflare Durable Objects second (no card, needs a TypeScript rewrite), Fly.io third. Biscu does not want to pay for hosting.
- Rejected: IP Host/Join and Tailscale (Biscu wants press-Play, same world); playit.gg tunnel.
- Current state (2026-12-24): updated once on 2026-12-23 to Godot 4.8, protocol 12, on a fresh small island. Newer builds are at a later protocol, so the Play button refuses them. No redeploy unless Biscu says so. The island (small or big) is set by `MI_ISLAND` in `/var/lib/monkey-island/server.env`.
- Backups: nightly off-machine backup and 10 rotated saves were planned (roadmap risks).
