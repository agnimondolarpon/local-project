
#!/data/data/com.termux/files/usr/bin/bash

set -eu

INSTALL_DIR="$HOME/.config/git-switcher"
FUNCTION_FILE="$INSTALL_DIR/git-switcher.sh"

mkdir -p "$INSTALL_DIR"

cat > "$FUNCTION_FILE" <<'FUNCTION'
git() {
    # Make array behavior compatible with Bash in Zsh.
    if [[ -n "${ZSH_VERSION-}" ]]; then
        emulate -L bash
    fi

    # Preserve standard Git remote subcommands.
    if [[ "${1-}" == "remote" ]]; then
        if [[ $# -gt 2 ]]; then
            command git "$@"
            return $?
        fi

        if [[ $# -eq 2 ]]; then
            case "$2" in
                -v|--verbose|-h|--help|add|rename|remove|rm|set-head|prune|update|set-branches|get-url|set-url|show)
                    command git "$@"
                    return $?
                    ;;
            esac
        fi

        local query="${2-}"
        local marker candidate target=""
        local i choice
        local -a repos=()
        local -a matches=()

        # Search only inside Termux HOME.
        # Detect regular repositories and Git worktrees.
        while IFS= read -r -d '' marker; do
            candidate="${marker%/.git}"
            repos+=("$candidate")
        done < <(
            find "$HOME" \
                \( -type d -name .git -prune -print0 \) -o \
                \( -type f -name .git -print0 \) \
                2>/dev/null
        )

        # No argument: list all discovered repositories.
        if [[ $# -eq 1 ]]; then
            if [[ ${#repos[@]} -eq 0 ]]; then
                echo "[INFO] No Git repositories found in $HOME"
                return 0
            fi

            echo ""
            echo "================================"
            echo "       GIT REPOSITORIES"
            echo "================================"

            for ((i=0; i<${#repos[@]}; i++)); do
                printf '%d. %s\n' "$((i + 1))" "${repos[$i]}"
            done

            echo "================================"
            return 0
        fi

        # Direct path support.
        if [[ -d "$query/.git" || -f "$query/.git" ]]; then
            target="$query"
        else
            # Search by exact repository directory name.
            for candidate in "${repos[@]}"; do
                if [[ "${candidate##*/}" == "$query" ]]; then
                    matches+=("$candidate")
                fi
            done
        fi

        if [[ -z "$target" ]]; then
            if [[ ${#matches[@]} -eq 0 ]]; then
                echo "[FAILED] Repository not found: $query"
                echo "Search location: $HOME"
                return 1
            fi

            if [[ ${#matches[@]} -eq 1 ]]; then
                target="${matches[0]}"
            else
                echo ""
                echo "[INFO] Multiple repositories found: $query"

                for ((i=0; i<${#matches[@]}; i++)); do
                    printf '%d. %s\n' "$((i + 1))" "${matches[$i]}"
                done

                printf "Choose repository number: "
                read -r choice

                if [[ ! "$choice" =~ ^[0-9]+$ ]] ||
                   (( choice < 1 || choice > ${#matches[@]} )); then
                    echo "[FAILED] Invalid selection."
                    return 1
                fi

                target="${matches[$((choice - 1))]}"
            fi
        fi

        if ! builtin cd -- "$target"; then
            echo "[FAILED] Could not enter: $target"
            return 1
        fi

        echo ""
        echo "================================"
        echo "      UNIVERSAL GIT SWITCHER"
        echo "================================"
        echo "[SUCCESS] Repository switched!"
        echo "Name      : ${PWD##*/}"
        echo "Directory : $PWD"

        local branch
        branch="$(command git branch --show-current 2>/dev/null || true)"

        echo "Branch    : ${branch:-Detached HEAD}"
        echo ""
        echo "Current Remotes:"
        command git remote -v

        echo "================================"
        echo ""

        return 0
    fi

    command git "$@"
}
FUNCTION

SOURCE_LINE='[ -f "$HOME/.config/git-switcher/git-switcher.sh" ] && source "$HOME/.config/git-switcher/git-switcher.sh"'

for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    touch "$rc"

    if ! grep -Fqx "$SOURCE_LINE" "$rc"; then
        {
            echo ""
            echo "# Universal Git Switcher"
            echo "$SOURCE_LINE"
        } >> "$rc"

        echo "[ADDED] $rc"
    else
        echo "[OK] Already configured: $rc"
    fi
done

echo ""
echo "[SUCCESS] Universal Git Switcher installed!"
echo ""
echo "Reload your shell:"
echo "source ~/.bashrc"
echo ""
echo "Commands:"
echo "git remote"
echo "git remote linux"
echo "git remote /full/path/to/repository"

