---
name: chrome-cdp
description: Launch a separate local Chrome instance, on its own user data dir (not a profile of the user's Chrome), with the DevTools Protocol (CDP) on a free port. Use when you need a browser to browse, scrape, or automate.
---

# Chrome CDP

`Start-ChromeCdp` in [`chrome-cdp.psm1`](chrome-cdp.psm1) launches Chrome with `--user-data-dir=<temp>\chrome-cdp` and `--remote-debugging-port=0`, so Chrome picks a free port itself. It is idempotent per user data dir: if a Chrome already runs on `<temp>\chrome-cdp` with CDP, it returns that endpoint and launches nothing.

## Steps

1. Start (or reuse) the browser:

   ```powershell
   Start-ChromeCdp            # optional: -Url https://example.com -ChromePath <exe>
   ```

   If the command is not found, the module is not deployed: run `<this skill dir>\chrome-cdp-deploy.ps1` (installs into the user PSModulePath for autoload), or `Import-Module "<this skill dir>\chrome-cdp.psd1"` for this session only.

   Done when it returns an object with `Endpoint` (e.g. `http://127.0.0.1:54983`), `WebSocketDebuggerUrl` and `ProcessId`. The port differs between launches: take it from `Endpoint` every time. The endpoint always belongs to the Chrome on `<temp>\chrome-cdp`; `AlreadyRunning = $true` only means that Chrome was already open.

2. Connect with any CDP client using `Endpoint`, e.g. Playwright `chromium.connectOverCDP(endpoint)` or the Playwright CLI (see the `browse-web` skill), or raw CDP over `WebSocketDebuggerUrl`.

## User data dir vs profile

Two Chrome flags, two levels; mixing them up is a common trap. Use these terms exactly, and explain the difference when the user asks.

- **User data dir** (`--user-data-dir=<absolute path>`): the root folder of a whole Chrome instance: `Local State`, browser-wide settings, and one or more profiles. Each user data dir in use runs as its own browser process with its own extensions, history, cookies and logins. Separate user data dirs are fully isolated.
- **Profile** (`--profile-directory=<name>`, e.g. `Default`, `Profile 1`): a subfolder inside a user data dir. All profiles of one user data dir run in the same browser process and share its browser-wide state; only the browsing data is separate.

This skill gives the agent its own **user data dir**, `<temp>\chrome-cdp`, with Chrome's `Default` profile inside it: a separate Chrome instance that shares nothing with the user's Chrome. A profile alone cannot do this, for two reasons:

- Launching `chrome.exe` with another profile of the user's running Chrome hands the command to that Chrome, which ignores `--remote-debugging-port`.
- From Chrome 136, `--remote-debugging-port` and `--remote-debugging-pipe` are no longer respected on the default user data dir; they must come with a non-standard `--user-data-dir`. The reason is security: infostealers used remote debugging to pull cookies out of the user's real profile, and a non-standard user data dir uses a different encryption key. So CDP on the user's everyday Chrome is off the table by design. Source: [Changes to remote debugging switches to improve security](https://developer.chrome.com/blog/remote-debugging-port) (Chrome blog, 2025-03-17).

The "remote" in `--remote-debugging-port` means the debugger runs outside the browser and talks to it over a socket. It is not network-exposed: Chrome listens on `127.0.0.1` only (checked with `netstat`), so only processes on this machine can connect. Anything local can, though, with full control of this Chrome, so treat its logins as reachable by local programs.

Reference: [Chromium user data dir docs](https://chromium.googlesource.com/chromium/src/+/HEAD/docs/user_data_dir.md).

## Notes

- The user data dir persists between runs (cookies, logins). Delete `<temp>\chrome-cdp` with Chrome closed for a clean slate.
- A Chrome that has `<temp>\chrome-cdp` open without CDP makes the command throw, naming its PID. Close that Chrome and run it again.
- To stop the browser: `Stop-Process -Id <ProcessId>`.
