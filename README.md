# ScriptRunner

A macOS menu bar app that runs your scripts from a menu defined in YAML.

## Build

Needs macOS 13+ and Swift 5.9+ (Xcode or the Command Line Tools).

```bash
./build.sh
```

This runs the tests and writes `build/ScriptRunner.app`. Move it to `/Applications` and open it. The app is not notarized, so the first time you open it, right-click it and choose **Open**.

## Use

1. Click the terminal icon in the menu bar and choose **Choose Scripts Folder…**.
2. Put a `scripts.yaml` in that folder. The menu reloads within 2 seconds of each save.
3. Click an item to run it. A notification shows ✅ or ❌ and the last line of output.

`example/` has a working folder you can point the app at.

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

## How scripts run

- Each run is `zsh -l -c 'exec "$0" "$@"' <script> <args...>`, so scripts get your login-shell PATH. Arguments are passed as they are written, with no shell expansion.
- Scripts must be executable (`chmod +x`) and start with a shebang line.
- The working directory is the scripts folder. stdin is empty.
- Output (stdout and stderr) goes to `~/Library/Logs/ScriptRunner/<time>-<name>.log`. Use **Open Logs** to see these files.
- While a script runs, the icon changes to an hourglass and a **Stop <name>** item appears. Stop sends SIGTERM to the script.
