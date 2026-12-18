# Hosting

- Decided 2026-12-13: the always-on dedicated server (the same Godot project run headless with `--server`, server-authoritative) runs on Oracle Cloud Always Free (Frankfurt, VM.Standard.E2.1.Micro, Ubuntu 24.04). Live since 2026-12-14. Setup, deploy and admin details: `server/README.md`; update with `server/deploy.ps1` after merges that change server code.
- Hosting research (about 28 options checked against Dec 2026 pricing): Oracle Always Free first (keeps the Godot server; reclaim risk after 7 idle days; Pay As You Go with a small budget alert avoids it), Cloudflare Durable Objects second (no card, needs a TypeScript rewrite), Fly.io third. Biscu does not want to pay for hosting.
- Rejected: IP Host/Join and Tailscale (Biscu wants press-Play, same world); playit.gg tunnel.
- Current state: the server runs the old network protocol and engine 4.7.2. NO redeploy until the big island is in and the game is playable (Biscu will say when); until then the Play button refuses newer clients.
- Backups: nightly off-machine backup and 10 rotated saves were planned (roadmap risks).
