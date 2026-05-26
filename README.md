# scripts

Personal CLI helpers, shared across machines via symlinks.

## What's in here

- `home/.local/bin/gh-install` — authenticate `gh` via device-code flow (works around the hang on niri+Firefox)
- `home/.local/bin/gh-ship` — turn the current directory into a fresh GitHub repo and push
- `home/.config/fish/functions/create.fish` — scaffold a new project in `~/Development/apps/`

## Install on a fresh machine

```bash
# 1. Install prerequisites (Arch example)
sudo pacman -S git github-cli

# 2. Clone this repo
git clone https://github.com/eroseman82/scripts.git ~/Development/apps/scripts

# 3. Run the installer (creates symlinks from $HOME into the repo)
cd ~/Development/apps/scripts && ./install.sh

# 4. Log gh into GitHub
gh-install
```

Open a new fish shell so the `create` function is picked up.

## How it works

`install.sh` walks every file under `home/` and creates a symlink at the matching path under `$HOME`. So `home/.local/bin/gh-ship` becomes `~/.local/bin/gh-ship` as a symlink pointing back into the repo.

This means **editing a script in the repo IS editing the live script** — no re-install after every tweak. Just `git commit && git push` when you're happy.

## Add a new script

1. Drop the file at its mirrored path inside `home/` — e.g., a new bash helper goes in `home/.local/bin/foo`, a new fish function goes in `home/.config/fish/functions/bar.fish`.
2. `./install.sh` to create the symlink.
3. `git add` + `git commit` + `git push`.

## Sync on another machine

```bash
cd ~/Development/apps/scripts
git pull
./install.sh   # only does work if there are new files
```

If a real file is in the way at a destination (e.g., you wrote a script directly under `~/.local/bin/` before adding it to the repo), `install.sh` will refuse to clobber it. Pass `--force` to back it up (as `<path>.bak.<timestamp>`) and replace with the symlink.
