---
name: chrome-cdp
description: Launch a local Chrome with the DevTools Protocol (CDP) on port 9222 and an isolated temp user-data-dir. Use when you need a browser to browse, scrape, or automate and no CDP endpoint is running yet.
---

# Chrome CDP

`Start-ChromeCdp` in [`chrome-cdp.psm1`](chrome-cdp.psm1) launches Chrome with `--remote-debugging-port` and `<temp>\chrome-cdp` as the user data dir: a throwaway profile, separate from the user's own browser. It is idempotent: if the port already answers, it returns that endpoint and launches nothing.

## Steps

1. Start (or reuse) the browser:

   ```powershell
   Start-ChromeCdp            # optional: -Port 9223 -Url https://example.com -ChromePath <exe>
   ```

   If the command is not found, the module is not deployed: run `<this skill dir>\chrome-cdp-deploy.ps1` (installs into the user PSModulePath for autoload), or `Import-Module "<this skill dir>\chrome-cdp.psm1"` for this session only.

   Done when it returns an object with `Endpoint` (e.g. `http://127.0.0.1:9222`) and `WebSocketDebuggerUrl`. `AlreadyRunning = $true` means an existing browser owns the port; it may be the user's own session, so act in it deliberately.

2. Connect with any CDP client using `Endpoint`, e.g. Playwright `chromium.connectOverCDP(endpoint)` (see the `playwright-cdp` skill), or raw CDP over `WebSocketDebuggerUrl`.

## Notes

- The profile persists between runs (cookies, logins). Delete `<temp>\chrome-cdp` with Chrome closed for a clean slate.
- Chrome launched with a profile already open by another Chrome instance hands off to it and CDP never starts; the command then throws after `-TimeoutSeconds`. Close the other instance or use a different `-Port`.
