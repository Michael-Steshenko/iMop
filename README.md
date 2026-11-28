# iMop

Configurations and installation instructions for tools that I use for development on MacOS

## Setup

- clone this repo
- run `./install.sh` - symlinks the configs in this repo to where each tool expects them (Hammerspoon, Ghostty, Finicky, Antigravity and Claude Code statuslines). Safe to rerun after pulling new commits.
- follow the per-tool steps below (install the tool, plus any extra configuration)

## Tools

### Ghostty terminal emulator

`brew install --cask ghostty`  
Config file is empty by default, the `install.sh` script will place the config at `~/.config/ghostty/config`.  
If the wrong config is loading, check Menu Bar -> Ghostty -> Settings.

### Neovim

`brew install neovim`

### Karabiner-Elements + Hammerspoon keyboard shortcuts

We use Karabiner-Elements for low-level keyboard remapping, i.e. it captures inputs before they reach the OS.  
Mainly we want to use Karabiner to set a hyperkey, then we use Hammerspoon to set keyboard shortcuts using the hyperkey.  
We use Hammerspoon and not native solutions (Shortcuts app / AppleScript) because they have a noticeable action delay.

#### Install

`brew install --cask karabiner-elements`  
`brew install --cask hammerspoon`

#### Configure Karabiner-Elements

1. In Karabiner under `Complex Modifications`:

- `Add your own rule`
- paste the contents of [karabiner-elements-rules.json](https://github.com/Michael-Steshenko/iMop/blob/main/karabiner-elements-rules.json)

The rules make `caps lock` a hyper key (`ctrl` + `option` + `cmd` + `shift`) when held and `escape` when tapped, and map `right cmd` + `h`/`j`/`k`/`l` to the arrow keys.

2. Under simple modifications for any non mac keyboard we want to swap cmd and option keys, this lets you use your thumb for command like on a mac keyboard.

##### **Optional:** remapping keys for non US keyboard layouts

On a mac with a European layout the `§` key is replacing the `backtick` key, and there is a smaller shift button with a `backtick` next to it.
To map `§` to `backtick` and `backtick` to left shift (extending the left shift key), add the following mappings in Karabiner-Elements:
<img width="1093" alt="image" src="https://github.com/user-attachments/assets/14e9abc0-fcd9-4f24-8bc4-aca9e88d36e8" />

Then set `Virtual Keyboard` to `ANSI`
<img width="820" height="302" alt="image" src="https://github.com/user-attachments/assets/2cb4feec-60e1-4910-8b58-86ff937801d9" />

##### **Optional:** Fix Middle Click & Scroll for TrackPoint Keyboard II

The Lenovo TrackPoint Keyboard II natively handles scrolling when the middle button is held and the trackpoint is moved. However, macOS will still register a middle click which inadvertently opens links in the background while you scroll. We use a combination of Karabiner and Hammerspoon to fix this:

1. **Enable the mouse in Karabiner:**
   Go to the **Devices** tab in Karabiner-Elements. Find your `TrackPoint Keyboard II` (ensure you select the one representing the pointing device/mouse, not the keyboard) and turn ON the "Modify events" switch for it.
2. **Set up the mapping:**
   Go to the **Simple Modifications** tab, select the `TrackPoint Keyboard II` mouse device at the top, and add an item:
   - **From key:** `button3` (under Mouse buttons)
   - **To key:** `f20` (under Function keys)

The included Hammerspoon configuration (`TrackPointKeyboard.lua`) will now automatically intercept the `f20` key and synthesize a true middle click _only_ if you aren't scrolling.

#### Configure Hammerspoon

- `./install.sh` (or `.hammerspoon/install.sh` on its own) creates a symlink to the `.hammerspoon` folder in `~/.hammerspoon`
- `cp .hammerspoon/Config.lua.template .hammerspoon/Config.lua`

### pyenv - manage multiple python versions

`brew install pyenv`  
`pyenv install -l` - list available versions  
`pyenv install 3.8`  
`pyenv init` (one time, and follow instructions for interactive shell).

_Optional_: Add the following to ~/.zshrc:

```
alias python=python3
alias py=python3
alias pip=pip3
```

`pyenv shell <version>` -- select just for current shell session  
`pyenv local <version>` -- automatically select whenever you are in the current directory (or its subdirectories)  
`pyenv global <version>` -- select globally for your user account  
to unset: `pyenv local --unset`

### Better display

`brew install --cask betterdisplay`

### Universal autofill for 1Password

[Universal autofill](https://support.1password.com/mac-universal-autofill/#autofill-your-mac-login) allows you to fill in passwords anywhere in the Mac using a keyboard shortcut (default - cmd + \\).  
Disable autofill and passwords in MacOs settings completely, 1Password doesn't use those.

### VMWare Fusion Pro

I'm using this over other options because at the time of writing it's the only option that's free and has hardware acceleration.  
**Note:** As of November 2026 (first noted June 2025) you cannot install VMWare Fusion through brew, use web installer instead.  
**Note:** As of 21June2025 clipboard sharing and dragging files between host and guest don't work on Linux guest running KDE with Wayland, so if we want KDE we are forced to use X11, which is inferior. This is a very old bug, so I should probably just use Gnome instead of KDE.

#### Removing modifier key delay

By default modifier keys are sent to the host, this can cause delayed actions on the guest, for example pressing cmd to open Gnome activities will be delayed.  
To prevent this:

- Open VMWare settings -> Keyboard and Mouse tab
- In `MacOS shortcuts` sub-tab, remove checkbox from `Enable Mac OS Host Keyboard Shortcuts`
- In `Fusion Shortcuts` sub-tab and ensure `Minimize Window` shortcut is enabled

#### Switching out of VMWare Fusion Pro

I want to be able to use modifier keys inside the VM without affecting MacOS.

By default there are 3 keyboard shortcuts to switch out of VMWare without closing it:

- `ctrl` + `cmd` + ungrab mouse cursor
- `cmd` + `m` - minimize window
- `cmd` + `h` - hide windows  
  **Note**: VMWare does not allow you to modify those.

Since Karabiner-Elements is low level remapping, any remapping I make in it will affect both the host and the guest.  
This means I can write a mapping that maps `some shortcut` to `ctrl` + `cmd` in order to exit the vm.  
This also means I could reuse the mapping for switching to VMWare as the mapping to switch out, but that mapping can't rely on the hyper key without conflicts or complicated logic, and I want all app switching to be through the hyper key.  
Taking all of this into account I decided that the few extra key presses i.e. (`cmd` + `h` -> the actual app shortcut I want) is good enough.

### Finicky - open URLs in a specific browser / Chrome profile

`brew install --cask finicky`  
Open Finicky once and allow it to become the default browser, it then routes every link to a browser (and profile) based on rules in the config file.  
The `install.sh` script will place the config at `~/.finicky.ts`.  
To check if the config loaded correctly (or see errors), open Finicky manually.

I use it to run several local instances of the same web app in parallel (one per git worktree, each on a different port).  
Cookies are scoped by hostname and not by port, so all `localhost` instances share the same cookies, i.e. logging out in one logs you out of all of them.  
To keep them separate, each port is opened in its own Chrome profile:

- `localhost:9441` -> `Michael`
- `localhost:9442` -> `Michael 2`
- `localhost:9443` -> `Michael 3`
- `localhost:9444` -> `Michael 4`
- anything else -> `Michael`

## Configurations

### Show full path in terminal (zsh)

`nvim ~/.zshrc`  
for custom device name (hostname)

```
# update how command line prompt looks, show full file path
PS1='%n@<your device name> %d %# '
```

for actual hostname

```
# update how command line prompt looks, show full file path
PS1='%n@%m %d %# '
```

### Custom commands for ~/.zshrc

```
# ------ custom commands ------

echo_and_run() { echo "\$ $*" ; "$@" ; }

# replace common npm commands with shortened commands without "run"
# i.e. "npm run start" becomes "npm start"
npm() {
    if [[ "$1" == "build" || "$1" == "start" || "$1" == "lint" || "$1" == "dev" ]]; then
        local cmd="$1"
        shift
        echo "Running: npm run $cmd $@"
        command npm run "$cmd" "$@"
    else
        echo "Running: npm $@"
        command npm "$@"
    fi
}

brew() {
    # brew up - full update for brew, brew packages and brew casks (apps)
    # Note: we do not need to add logic to gracefully close cask apps before updating, this is handled by brew for apps that need it
    if [ "$1" = "up" ]; then
	echo_and_run brew update && echo_and_run brew outdated --greedy && echo_and_run brew upgrade --greedy && echo_and_run brew cleanup
    else
        command brew "$@"
    fi
}

# Copy all commit messages that are not yet in main to the clipboard, and open GH create PR page
alias ghpr='git log main..HEAD --reverse --pretty=format:"- %s" | pbcopy && gh pr create --web'

```

### External Storage

#### Change brew cask default install folder

`nvim ~/.zprofile`  
add the following line:  
`export HOMEBREW_CASK_OPTS="--appdir=/Volumes/MSI-M461-1TB/Applications --fontdir=/Library/Fonts"`

#### Symlink external Applications folder to System Applications folder

If you want a custom icon for the external storage Applications folder, add the icon before creating the symlink.

To set a custom icon:

- Copy an application icon from the web (or another folder through CMD + I)
- `CMD + I` the folder you wish to set an icon for
- click the icon and paste

To create the symlink:  
`ln -s /Volumes/MSI-M461-1TB/Applications /Applications/ExternalSSD`

### Git

`brew install git`  
To be able to authenticate via the browser we need to install git-credential-manager
`brew install --cask git-credential-manager`  
When cloning make sure to clone via HTTPS URL

### VSCode

After installing VSCode, we want to add VSCode CLI to path:  
In VSCode open Command Palette and type `Shell Command: Install 'code' command in PATH`

### Enable Touch ID for sudo

- `sudo cp /etc/pam.d/sudo_local.template /etc/pam.d/sudo_local`
- `sudo nvim /etc/pam.d/sudo_local`
- Uncomment `auth       sufficient     pam_tid.so` as per the instructions in the file

### Instant dock auto-hide delay and hide animation

In dock settings, enable: `Automatically hide and show the Dock`.

Then run:  
`defaults write com.apple.dock autohide-delay -float 0; defaults write com.apple.dock autohide-time-modifier -int 0; killall Dock`

to undo:  
`defaults delete com.apple.dock "autohide-delay"; defaults delete com.apple.dock "autohide-time-modifier"; killall Dock`

Now for each shortcut you want to add, do the following:

- Open automator
- Choose the type of your document: Quick Action
- Workflow receives: no input
- in: any application
- Under actions select: Run AppleScript
- write your script
- File -> save, and give the shortcut a name
- Assign a keyboard shortcut in System Settings -> Keyboard -> Keyboard Shortcuts -> Services -> General

### Enable key repeat on key press and hold

This is useful for things like VIM vscode integrations.  
`defaults write -g ApplePressAndHoldEnabled -bool false`

#### Scripts I'm using:

Volume up (^F3):

```
set vol to ((output volume of (get volume settings)) + 5)
if (vol > 100) then set vol to 100
set volume output volume (vol)
```

Volume down (^F2)

```
set vol to ((output volume of (get volume settings)) - 5)
if (vol < 0) then set vol to 0
set volume output volume (vol)
```

Mute/Unmute volume (^F1)

```
-- Get current mute state via the System Preferences AppleScript API
set currentMute to (do shell script "osascript -e 'output muted of (get volume settings)'")

if currentMute is "true" then
	-- Unmute the system
	do shell script "osascript -e 'set volume without output muted'"
else
	-- Mute the system
	do shell script "osascript -e 'set volume with output muted'"
end if
```

Play/Pause Apple Music (^F6)  
Unfortunately there's no simple way to simulate the mac keyboard play/pause key, instead we send play/pause to Apple Music

```
tell application "Music"
    if player state is playing then
        pause
    else
        play
    end if
end tell
```

Next track Apple Music (^F7)

```
if application "Music" is running then
	tell application "Music" to next track
end if
```

Previous track Apple Music (^F5)

```
if application "Music" is running then
	tell application "Music" to previous track
end if
```

### Antigravity CLI (`agy`)

Custom status line script [`agyStatusline.py`](./agyStatusline.py) (folder, branch, context %, quotas).  
`install.sh` symlinks it to `~/.gemini/antigravity-cli/agyStatusline.py`. Set in `~/.gemini/antigravity-cli/settings.json`:

```json
"statusLine": {
  "type": "command",
  "command": "python3 -S -u ~/.gemini/antigravity-cli/agyStatusline.py",
  "stack_with_default": true
}
```

### Claude Code status line

Custom status line script [`claudeStatusline.py`](./claudeStatusline.py) (folder, branch, model, effort, context %, rate limits).  
Rate limits, model and effort are cached per account (in `CLAUDE_CONFIG_DIR`, else `~/.claude`), since Claude Code only sends them after the first response; cached usage is shown with a `~` until fresh values arrive.  
`install.sh` symlinks it to `~/.claude/statusline.py`. Set in `~/.claude/settings.json`:

```json
"statusLine": {
  "type": "command",
  "command": "python3 ~/.claude/statusline.py",
  "padding": 0
}
```

### Claude Code second account (`clana`, optional)

[`clana-run.sh`](./clana-run.sh) runs `claude` with `CLAUDE_CONFIG_DIR=~/.claude-clana` for a second account while keeping settings, `CLAUDE.md`, history, skills, plugins, and projects symlinked to `~/.claude` so only auth differs.  
Not installed by `install.sh`; on machines that need it run [`install-clana.sh`](./install-clana.sh), which symlinks it to `~/.local/bin/clana`. Put `~/.local/bin` on your PATH in `~/.zprofile` (appended, so it never shadows Homebrew binaries):

```zsh
export PATH="$PATH:$HOME/.local/bin"
```

## TODO

- [ ] ~~Use f18 instead of ctrl + cmd + option + shift for hyperkey in Karabiner / Hammerspoon~~
  - This requires wonky workarounds because hs.hotkeybind requires modifier keys in the array and leaving the modifier array empty makes it so the key is always pressed, current hyperkey works well enough for now.

## Known Issues / Limitations

### App-switching hotkeys pull you to another desktop

Desired behavior: pressing an app hotkey should never switch me to a different
desktop. If the app has a window on the current desktop, focus it; otherwise
bring the app to the current desktop (new window for multi-window apps, move the
window for single-window apps).

This can't be done reliably from Hammerspoon on macOS 26 and 27 (re-tested on macOS 27.2.1 with Hammerspoon 1.1.1, November 2026):

- `hs.spaces.moveWindowToSpace` is broken on macOS 15+ — it returns `true` but
  does not actually move the window
  ([Hammerspoon #3698](https://github.com/Hammerspoon/hammerspoon/issues/3698)).
- The Accessibility API can't see windows on other desktops:
  `app:allWindows()` and `hs.window.get(id)` return nothing for an off-Space
  window, so Hammerspoon can't locate or move it. `hs.spaces.windowsForSpace()`
  does list window IDs across desktops, but there's no built-in way to map a
  window ID back to its owning app.

Workaround attempt: assign a follow-me app (e.g. Slack) to **All Desktops**.
This mostly works, but the sticky window pops to the top of the z-order on every
desktop switch. That pop is a WindowServer compositor effect below the layer
Hammerspoon can reach, so `focus()`/`raise()` can't stop it. Enabling
**Reduce Motion** (System Settings → Accessibility → Display) removes the
slide-in pop but leaves a brief flash.

The only reliable path for true "never switch desktops, summon the app to me"
behavior I can think of, is a window manager that owns window placement like AeroSpace.
I tried AeroSpace (config kept in `.aerospace.toml`) and dropped it: it doesn't
support ultrawide monitors well, a single window defaults to fullscreen, and
there's no way to split the screen into zones.
