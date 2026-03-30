#!/usr/bin/env bash
set -euo pipefail

DRY_RUN=false
ARGS=()

for arg in "$@"; do
  case "$arg" in
    --dry-run|-n)
      DRY_RUN=true
      ;;
    *)
      ARGS+=("$arg")
      ;;
  esac
done

if [ "${#ARGS[@]}" -ne 2 ]; then
  echo "Usage: $0 [--dry-run|-n] <SRC_ROOT> <DEST_ROOT>"
  exit 1
fi

SRC_ROOT="${ARGS[0]}"
DEST_ROOT="${ARGS[1]}"

if [ ! -d "$SRC_ROOT" ]; then
  echo "Source root not found: $SRC_ROOT"
  exit 1
fi

find_immediate_dirs() {
  find "$1" -mindepth 1 -maxdepth 1 -type d -print0
}

while IFS= read -r -d '' DIR; do
  BASENAME="$(basename "$DIR")"
  FIRST_CHAR="${BASENAME:0:1}"
  FIRST_CHAR="${FIRST_CHAR^^}"

  case "$FIRST_CHAR" in
    [A-Z])
      DEST_DIR="$DEST_ROOT/$FIRST_CHAR"
      ;;
    *)
      DEST_DIR="$DEST_ROOT/0-9"
      ;;
  esac

  TARGET="$DEST_DIR/$BASENAME"

  if [ -e "$TARGET" ]; then
    echo "Skipping (exists): $TARGET"
    continue
  fi

  if [ "$DRY_RUN" = true ]; then
    echo "[DRY-RUN] mkdir -p \"$DEST_DIR\""
    echo "[DRY-RUN] mv \"$DIR\" \"$DEST_DIR/\""
  else
    mkdir -p "$DEST_DIR"
    echo "Moving: $DIR -> $DEST_DIR/"
    mv "$DIR" "$DEST_DIR/"
  fi
done < <(find_immediate_dirs "$SRC_ROOT")
