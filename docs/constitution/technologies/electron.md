# Electron

The desktop shell for a cross-platform app that needs file-system or OS access a PWA cannot have. TypeScript throughout, scaffolded with electron-vite, packaged with electron-builder.

## Rules for agents
- **The renderer is untrusted.** Every `BrowserWindow` sets `contextIsolation: true`, `sandbox: true`, `nodeIntegration: false` and `webSecurity: true`. Never relax them, not even in development.
- Set a strict Content-Security-Policy: `default-src 'self'`, no `unsafe-eval`, no remote scripts. Deny `will-navigate` and `setWindowOpenHandler`. Open an external link only through `shell.openExternal`, after you parse the URL and check its scheme against a list.
- **One typed IPC contract**, in `src/shared/`, changed before or with its handlers. Each call has a schema (Zod) for its input and its output. Main validates every input before a use case sees it; the renderer validates every response.
- **Errors cross IPC as data.** Every call resolves to `{ ok: true, value }` or `{ ok: false, error: { code, message } }`, with a stable code. A call never rejects with a raw exception — `../patterns/explicit-errors.md`.
- The preload script exposes named, typed functions through `contextBridge`. Never expose `ipcRenderer` or a generic `invoke(channel, …)`.
- The file system, the database and OS actions live in main or a `utilityProcess`, behind ports the core owns. The renderer addresses data by ids, never by absolute paths, and never loads `file://`: serve local files through a custom protocol that applies the same checks.
- Run long or heavy work (scanning, indexing, a database) in a `utilityProcess`, so the window stays responsive.
- Components never call `window.api`. Inject a port at the renderer's root, and a fake in tests — `packaging.md`.
- E2E runs Playwright's `_electron` against the packaged build, as Screenplay (`../patterns/screenplay.md`), with its own `userData` directory per test. CI runs it on Linux under Xvfb. Tag the tests that need a real desktop (clipboard, window manager) and run them on a Mac (`quality-gates.md`).
- Rebuild native modules (e.g. `better-sqlite3`) for Electron's ABI with `@electron/rebuild`, for each platform and architecture you ship.

## Releasing
Unsigned builds are acceptable until the app reaches people outside the team; record the gap in `CLAUDE.md`. Before that: code signing, macOS notarisation, and auto-update only from a signed release.

## Deviate when
A PWA's file and OS access is enough: use the PWA. Install size or memory matters more than e2e on macOS and one language: use Tauri (`packaging.md`). Record the choice of shell in an ADR either way.

## Smells
`nodeIntegration: true`, `sandbox: false`, `ipcRenderer` on `window`, an IPC handler with no schema check, a rejected promise as the error channel, `fs` in the renderer or the core, `file://` in the renderer, `shell.openExternal` on an unparsed string, `window.api` in a component, a scan that blocks the main process.
