# ScriptRunner

A macOS menu bar app that runs your scripts from a menu defined in YAML.

![The ScriptRunner menu, with a Mac submenu open on "Copy local IP address"](docs/menu.webp)

## Build

Needs macOS 13+ and Swift 6: Xcode 16 or later, or just its Command Line Tools.

```bash
./run install-macos
```

This pulls the latest version, builds it and installs `~/Applications/ScriptRunner.app`. Open it from there. Run the same command to update, after quitting the app. If you have an older copy in `/Applications`, delete it. If macOS says the app can't be opened, go to **System Settings → Privacy & Security** and click **Open Anyway**.

On first launch, macOS asks whether ScriptRunner may send notifications. Allow it: notifications are how you see each script's result. If you said no, turn it on in **System Settings → Notifications → ScriptRunner**.

## Use

1. Click the terminal icon in the menu bar and choose **Choose Scripts Folder…**.

1. Put a `scripts.yaml` in that folder. The menu picks up your changes each time you open it.

1. Click an item to run it. A notification shows ✅ or ❌ (with the exit code) and the last line of output.

   ![A notification reading "✅ Copy local IP address — Copied 192.168.1.167"](docs/notification.webp)

`example/` has a working folder you can point the app at.

The menu also has:

- **Reload**: reads `scripts.yaml` again even if it looks unchanged.
- **Open Logs**: opens the folder of script output logs.
- **Launch at Login**: starts ScriptRunner when you log in.
- **About ScriptRunner**: shows the version, the build's git commit and a link to this repo.
- **Send Feedback…**: a short form for saying what works, what doesn't and what you would like. Your message, email (optional) and the app version go to a Google Form.
- **Quit** (⌘Q).

If `scripts.yaml` is missing or has an error, the menu shows a ⚠️ line that says what is wrong and where, for example `items[2] needs a 'name'`.

## scripts.yaml

```yaml
items:
  - name: Deploy            # text shown in the menu
    items:                  # an item with `items` is a submenu, nested to any depth
      - name: Staging
        script: deploy.sh   # relative to the scripts folder, or an absolute path
        args: [--env, staging]
  - separator               # a divider line
  - name: Clean caches
    script: clean.sh
```

Every item needs a `name`, plus either `script` or `items`. `args` is optional. Numbers and booleans in `args` are passed as the text you wrote, so `[8080, true]` becomes `8080 true`.

## Recipes

`recipes/` is a ready-made folder of everyday scripts. Copy it somewhere of your own, delete what you don't need, change the ports and paths in its `scripts.yaml`, and point the app at it.

| Script                     | What it does                                                                                                                                           |
| -------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `docker-cleanup.sh`        | Removes stopped containers, unused networks and build cache. With `--all`, also removes every image that no container uses. Volumes are never touched. |
| `git-pull-all.sh <folder>` | Fast-forwards every git repo directly inside the folder. A repo with local changes or a diverged branch is skipped and listed as failed.               |
| `kill-port.sh <port>`      | Stops whatever is listening on a TCP port, such as a dev server left running.                                                                          |
| `xcode-clean.sh`           | Deletes Xcode's DerivedData and simulators whose runtime is no longer installed.                                                                       |
| `brew-upgrade.sh`          | Runs `brew update`, `brew upgrade` and `brew cleanup`.                                                                                                 |
| `keep-awake.sh`            | Keeps the Mac and display awake until you choose **Stop** or ScriptRunner quits.                                                                       |
| `local-ip.sh`              | Copies this Mac's local IP address to the clipboard.                                                                                                   |
| `disk-free.sh`             | Shows free space on the startup disk.                                                                                                                  |

Each script prints a one-line summary last, so the notification tells you the result, for example `Total reclaimed space: 2.1GB`.

Other ideas that fit well: restart a local service (`brew services restart postgresql`), open your usual set of apps and URLs for a project with `open`, run a backup with `rsync`, toggle dark mode with `osascript`, or start a VPN or SSH tunnel and stop it from the menu.

A script can't ask for input, so commands that prompt (such as `sudo` asking for a password) fail.

## How scripts run

- Each run is `zsh -l -c 'exec "$0" "$@"' <script> <args...>`, so scripts get your login-shell PATH. Arguments are passed as they are written, with no shell expansion.
- Scripts must be executable (`chmod +x`) and start with a shebang line.
- The working directory is the scripts folder. stdin is empty.
- Output (stdout and stderr) goes to `~/Library/Logs/ScriptRunner/<time>-<name>.log`. Old logs are not deleted automatically.
- More than one script can run at the same time. While any script runs, the icon changes to an hourglass and a **Stop <name>** item appears for each one. Stop sends SIGTERM to the script, and the notification shows ⏹ Stopped.
- Quitting ScriptRunner sends SIGTERM to every running script. See [Long-running scripts](#long-running-scripts) for what happens if the app crashes.

## Long-running scripts

Some scripts run until you stop them, such as `keep-awake.sh`, an SSH tunnel or a file watcher. To make sure Stop and Quit really end them, it helps to know which process gets the signal.

**Stop and Quit signal one process.** ScriptRunner starts `/bin/zsh -l -c 'exec "$0" "$@"' <script> <args...>`. The `exec` replaces zsh with your script under the same process ID, so your script is the process ScriptRunner tracks. Stop sends SIGTERM to that process ID, and so does Quit, for each running script.

**End your script with `exec` when it hands over to one long-running command.** Without `exec`, SIGTERM kills your shell script but not the command it started, which keeps running with no way to stop it from the menu:

```bash
#!/usr/bin/env bash
echo "Tunnel to db.example.com open"
exec ssh -N -L 5432:localhost:5432 db.example.com   # ssh gets the SIGTERM directly
```

**Use a trap when the script runs several commands, or must clean up.** Pass the signal on to the children, then tidy up:

```bash
#!/usr/bin/env bash
trap 'kill $(jobs -p) 2>/dev/null; rm -f /tmp/my.lock' TERM EXIT
touch /tmp/my.lock
some-server &
some-watcher &
wait
```

**Watch `$PPID` so the script also ends if the app crashes.** If ScriptRunner crashes or is force-quit, nothing sends SIGTERM, and macOS does not kill child processes when their parent dies. Because of the `exec`, the parent of your script is the ScriptRunner app itself, so a script can watch that process ID and exit when it goes away. `keep-awake.sh` does this with `caffeinate -w`:

```bash
exec caffeinate -di -w "$PPID"   # stays awake until Stop, Quit, or the app exits
```

For commands with no such option, add a background watcher to the trap pattern above. When the app goes, the watcher sends SIGTERM to the script, and the trap stops everything else:

```bash
#!/usr/bin/env bash
trap 'kill $(jobs -p) 2>/dev/null; rm -f /tmp/my.lock' TERM EXIT
( while kill -0 "$PPID" 2>/dev/null; do sleep 5; done; kill -TERM $$ ) &
touch /tmp/my.lock
some-server &
some-watcher &
wait
```

If a script is ever left running after ScriptRunner has gone, find and stop it from Terminal, for example `pkill caffeinate`.

## Development

- `./run setup` once per clone: the pre-commit hook formats staged Swift files with swift-format, and the pre-push hook runs `./run verify`, which also needs `uv` and `pnpm`.
- `./run dev` builds a debug app and launches it; `./run test` formats, lints and runs the tests (Swift Testing) without building the app.
- `Sources/ScriptRunnerCore` parses `scripts.yaml` and builds the shell command. It has no macOS-only code.
- `Sources/ScriptRunner` is the menu bar app (SwiftUI `MenuBarExtra`). `AppState` loads the menu and runs the scripts.

## Uninstall

Quit the app, turn off **Launch at Login** first if you turned it on, then:

```bash
rm -rf ~/Applications/ScriptRunner.app ~/Library/Logs/ScriptRunner
```

```bash
defaults delete local.scriptrunner
```

## Support

If ScriptRunner saves you time, you can support it through [GitHub Sponsors](https://github.com/sponsors/prule) or [Ko-fi](https://ko-fi.com/prule).

## License

MIT. See [LICENSE](LICENSE).
