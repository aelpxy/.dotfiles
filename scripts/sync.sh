#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")/.." && pwd)"

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  GREEN=$'\e[38;2;60;180;100m' YELLOW=$'\e[38;2;240;190;60m' BOLD=$'\e[1m' DIM=$'\e[2m' RESET=$'\e[0m' DIFF_COLOR=always
else
  GREEN="" YELLOW="" BOLD="" DIM="" RESET="" DIFF_COLOR=never
fi

FILES=()
while IFS= read -r file; do
  FILES+=("$file")
done < "$DOTFILES/scripts/files.txt"
FILES+=(vscode/settings.json)

local_path() {
  case "$1" in
    vscode/settings.json)
      if [ "$(uname -s)" = "Darwin" ]; then
        echo "$HOME/Library/Application Support/Code/User/settings.json"
      else
        echo "$HOME/.config/Code/User/settings.json"
      fi
      ;;
    *)
      echo "$HOME/$1"
      ;;
  esac
}

copy() {
  mkdir -p "$(dirname "$2")"
  rm -f "$2"
  cp -P "$1" "$2"
}

for file in "${FILES[@]}"; do
  repo="$DOTFILES/$file"
  device="$(local_path "$file")"

  if [ ! -e "$device" ]; then
    read -rp "${YELLOW}?${RESET} ${BOLD}$file${RESET} is missing on this device, copy it from the repo? [y/N] " answer
    if [ "$answer" = "y" ]; then
      copy "$repo" "$device"
      echo "${GREEN}✓${RESET} copied $file to device"
    fi
    continue
  fi

  if cmp -s "$repo" "$device"; then
    echo "${GREEN}✓${RESET} ${DIM}$file${RESET}"
    continue
  fi

  echo
  echo "${YELLOW}!${RESET} ${BOLD}conflict in $file${RESET}"
  diff -u --color="$DIFF_COLOR" --label "repo/$file" --label "device/$file" "$repo" "$device" || true

  while true; do
    read -rp "  keep ${BOLD}[r]${RESET}epo, ${BOLD}[d]${RESET}evice or ${BOLD}[s]${RESET}kip? " answer
    case "$answer" in
      r) copy "$repo" "$device"; echo "${GREEN}✓${RESET} device updated from repo"; break ;;
      d) cp "$device" "$(realpath "$repo")"; echo "${GREEN}✓${RESET} repo updated from device"; break ;;
      s) echo "${DIM}- skipped${RESET}"; break ;;
    esac
  done
done

if command -v code >/dev/null; then
  list="$DOTFILES/vscode/extensions.txt"
  installed="$(code --list-extensions </dev/null 2>/dev/null | tr -d '\r' | grep -E '^[A-Za-z0-9-]+\.[A-Za-z0-9.-]+$' || true)"
  installed="$(sort -u <<<"$installed")"

  if [ "$installed" = "$(cat "$list")" ]; then
    echo "${GREEN}✓${RESET} ${DIM}vscode/extensions.txt${RESET}"
  else
    echo
    echo "${YELLOW}!${RESET} ${BOLD}vscode extensions changed${RESET}"
    diff -u --color="$DIFF_COLOR" --label "repo/vscode/extensions.txt" --label "device/extensions" "$list" - <<<"$installed" || true
    read -rp "  update extensions.txt from device? [y/N] " answer
    if [ "$answer" = "y" ]; then
      echo "$installed" > "$list"
      echo "${GREEN}✓${RESET} repo updated from device"
    fi
  fi
fi
