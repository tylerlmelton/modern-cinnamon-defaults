#!/usr/bin/env bash
set -euo pipefail

# Capture currently enabled Cinnamon applets, extensions, panel layout, and
# spice configuration files from the active desktop user into this repository.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SPICES_SRC="${XDG_CONFIG_HOME:-$HOME/.config}/cinnamon/spices"
SPICES_DEST="$REPO_ROOT/spices"
SCHEMA_FILE="$REPO_ROOT/schemas/zz-modern-cinnamon-defaults.gschema.override"
DCONF_FILE="$REPO_ROOT/dconf/panel-layout.dconf"

if ! command -v dconf >/dev/null 2>&1; then
    echo "Error: dconf is required." >&2
    exit 1
fi

KEYS=(
    enabled-applets
    enabled-extensions
    next-applet-id
    panel-edit-mode
    panel-zone-icon-sizes
    panel-zone-symbolic-icon-sizes
    panel-zone-text-sizes
    panels-autohide
    panels-enabled
    panels-height
    panels-hide-delay
    panels-show-delay
)

mkdir -p "$(dirname "$SCHEMA_FILE")" "$(dirname "$DCONF_FILE")"

{
    echo "[org.cinnamon]"
    for key in "${KEYS[@]}"; do
        val="$(dconf read "/org/cinnamon/$key")"
        if [[ -n "$val" ]]; then
            echo "${key}=${val}"
        fi
    done
} > "$SCHEMA_FILE"

{
    echo "[/]"
    for key in "${KEYS[@]}"; do
        val="$(dconf read "/org/cinnamon/$key")"
        if [[ -n "$val" ]]; then
            echo "${key}=${val}"
        fi
    done
} > "$DCONF_FILE"

# Extract enabled applet and extension UUIDs and copy their spice configs
rm -rf "$SPICES_DEST"
mkdir -p "$SPICES_DEST"

python3 - "$SPICES_SRC" "$SPICES_DEST" <<'PY'
import os, re, shutil, subprocess, sys

spices_src, spices_dest = sys.argv[1], sys.argv[2]
applets_raw = subprocess.check_output(["dconf", "read", "/org/cinnamon/enabled-applets"], text=True).strip()
exts_raw = subprocess.check_output(["dconf", "read", "/org/cinnamon/enabled-extensions"], text=True).strip()

uuids = set()
for item in re.findall(r"'([^']+)'", applets_raw):
    parts = item.split(":")
    if len(parts) >= 4:
        uuids.add(parts[3])
for item in re.findall(r"'([^']+)'", exts_raw):
    uuids.add(item)

for uuid in sorted(uuids):
    src_dir = os.path.join(spices_src, uuid)
    if os.path.isdir(src_dir):
        dst_dir = os.path.join(spices_dest, uuid)
        shutil.copytree(src_dir, dst_dir)
        for root, dirs, files in os.walk(dst_dir):
            os.chmod(root, 0o755)
            for fname in files:
                os.chmod(os.path.join(root, fname), 0o644)
        print(f"Captured: {uuid}")
    else:
        print(f"Skipped (no config dir): {uuid}")
PY

echo ""
echo "Updated:"
echo "  - $SCHEMA_FILE"
echo "  - $DCONF_FILE"
echo "  - $SPICES_DEST/"
echo "Remember to review 'git diff' for personal paths, API keys, or coordinates before committing."
