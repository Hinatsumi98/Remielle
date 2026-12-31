#!/usr/bin/env bash
# Check that shell scripts, Python scripts and JSON files parse.
set -uo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 1
failed=0
bad() { echo "::error file=$1::$2"; failed=1; }

while IFS= read -r -d '' file; do
    [[ -f "$file" && ! -L "$file" ]] || continue
    first="$(head -c 100 "$file" | tr -d '\0')"
    first="${first%%$'\n'*}"
    case "$file" in
        dots/.config/matugen/templates/*) ;; # Placeholders, not valid until Matugen fills them in
        */fuzzel-emoji.sh) ;;                # Has its emoji list after the script's exit
        *.py) python3 -c 'import ast,sys; ast.parse(open(sys.argv[1], encoding="utf-8").read())' "$file" || bad "$file" "Python syntax error" ;;
        *.json) python3 -m json.tool "$file" >/dev/null || bad "$file" "Invalid JSON" ;;
        *.sh | setup)
            [[ "$first" == *zsh* || "$first" == *fish* ]] && continue
            bash -n "$file" || bad "$file" "Shell syntax error"
            if command -v shellcheck >/dev/null; then
                shellcheck --shell=bash --severity=error "$file" || bad "$file" "ShellCheck error"
            fi
            ;;
    esac
done < <(git ls-files -z)

(( failed == 0 )) && echo "All scripts parse."
exit "$failed"
