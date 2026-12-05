# ScriptRunner

A macOS menu bar app that runs your scripts from a menu defined in YAML.

## Build

Needs macOS 13+ and Xcode with Swift 5.9+. The Command Line Tools alone are not enough: the tests need XCTest, which comes only with Xcode. If `xcode-select -p` prints `/Library/Developer/CommandLineTools`, switch to Xcode first:

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

Then build:

```bash
./build.sh
```

This runs the tests and writes `build/ScriptRunner.app`. Move it to `/Applications` and open it. If macOS says the app can't be opened, go to **System Settings → Privacy & Security** and click **Open Anyway**.

On first launch, macOS asks whether ScriptRunner may send notifications. Allow it: notifications are how you see each script's result. If you said no, turn it on in **System Settings → Notifications → ScriptRunner**.

## Use

1. Click the terminal icon in the menu bar and choose **Choose Scripts Folder…**.
2. Put a `scripts.yaml` in that folder. The menu reloads within 2 seconds of each save, or choose **Reload**.
3. Click an item to run it. A notification shows ✅ or ❌ (with the exit code) and the last line of output.

`example/` has a working folder you can point the app at.

The menu also has:

- **Open Logs**: opens the folder of script output logs.
- **Launch at Login**: starts ScriptRunner when you log in.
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

## How scripts run

- Each run is `zsh -l -c 'exec "$0" "$@"' <script> <args...>`, so scripts get your login-shell PATH. Arguments are passed as they are written, with no shell expansion.
- Scripts must be executable (`chmod +x`) and start with a shebang line.
- The working directory is the scripts folder. stdin is empty.
- Output (stdout and stderr) goes to `~/Library/Logs/ScriptRunner/<time>-<name>.log`. Old logs are not deleted automatically.
- More than one script can run at the same time. While any script runs, the icon changes to an hourglass and a **Stop <name>** item appears for each one. Stop sends SIGTERM to the script, and the notification shows ⏹ Stopped.

## Development

- `swift test` runs the tests without building the app.
- `Sources/ScriptRunnerCore` parses `scripts.yaml` and builds the shell command. It has no macOS-only code and is the part the tests cover.
- `Sources/ScriptRunner` is the menu bar app (SwiftUI `MenuBarExtra`).

## Uninstall

Quit the app, turn off **Launch at Login** first if you turned it on, then:

```bash
rm -rf /Applications/ScriptRunner.app ~/Library/Logs/ScriptRunner
```

```bash
defaults delete local.scriptrunner
```
