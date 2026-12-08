
# Universal Git Switcher

A Git repository finder and directory switcher for Termux.

## Features

- Searches the entire Termux HOME directory.
- No fixed repository directory.
- No hardcoded repository names.
- Finds nested Git repositories.
- Supports Git worktrees.
- Supports full repository paths.
- Detects duplicate repository names.
- Interactive repository selection.
- Displays current branch and remote URLs.
- Bash and Zsh support.

## Installation

Make the installer executable:

    chmod +x install-git-switcher.sh

Run:

    ./install-git-switcher.sh

Reload Bash:

    source ~/.bashrc

For Zsh:

    source ~/.zshrc

## Usage

### List all repositories

    git remote

### Find by repository name

    git remote linux

    git remote cpp-academy

### Find by full path

    git remote /data/data/com.termux/files/home/projects/linux

### Normal Git commands

    git status

    git remote -v

    git remote add origin <url>

    git remote set-url origin <url>

    git push

    git pull

## Search Scope

Search root:

    $HOME

Termux default:

    /data/data/com.termux/files/home/

Repositories outside HOME are not searched.

## Duplicate Names

If multiple repositories have the same directory name,
the switcher displays a numbered selection list.

## Supported Repository Types

- Normal Git repositories
- Git worktrees

Bare repositories are not included in the automatic search.

## Important Notes

- Search runs when you execute the command.
- Large HOME directories may take longer to search.
- Hidden directories are included.
- Symlinked directories are not followed by default.
- It does not modify commits, branches, remotes or files.
- `git remote` without arguments is used to list
  discovered repositories instead of Git's normal
  remote-name listing.

## Uninstall

Remove the Git Switcher source line from:

    ~/.bashrc
    ~/.zshrc

Then run:

    rm -rf ~/.config/git-switcher

Restart Termux.

