function create --description "Scaffold a new project in ~/Development/apps and cd into it"
    set -l base "$HOME/Development/apps"

    read -P "Project name: " name
    if test -z "$name"
        echo "no name given, aborting" >&2
        return 1
    end

    # spaces -> hyphens, strip anything that isn't alnum / . / _ / -
    set -l clean (string replace -a ' ' '-' -- $name | string replace -ra '[^A-Za-z0-9._-]' '')
    if test -z "$clean"
        echo "name has no valid characters, aborting" >&2
        return 1
    end

    set -l dir "$base/$clean"
    if test -e "$dir"
        echo "error: $dir already exists" >&2
        return 1
    end

    mkdir -p "$base"
    mkdir "$dir"
    cd "$dir"

    # Stub README
    echo "# $clean" > README.md

    # Minimal starter .gitignore — covers secrets and common OS/editor junk
    printf '%s\n' \
        '# Secrets' \
        '.env' \
        '.env.*' \
        '!.env.example' \
        '' \
        '# OS / editor' \
        '.DS_Store' \
        '.vscode/' \
        '.idea/' \
        '*.swp' \
        '' \
        '# Logs' \
        '*.log' > .gitignore

    git init -b main -q
    git add -A
    git -c commit.gpgsign=false commit -q -m "Initial commit"

    echo
    echo "✓ $dir"
    echo "  on branch main with 1 commit"
    echo "  ready — run 'gh-ship' when you want to push it to GitHub"
end
