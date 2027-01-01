#!/usr/bin/env bash
set -euo pipefail

# Capture currently enabled Cinnamon applets, extensions, panel layout,
# theme settings, and spice configuration files from the active desktop user.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SPICES_SRC="${XDG_CONFIG_HOME:-$HOME/.config}/cinnamon/spices"
SPICES_DEST="$REPO_ROOT/spices"
SCHEMA_FILE="$REPO_ROOT/schemas/zz-modern-cinnamon-defaults.gschema.override"
DCONF_FILE="$REPO_ROOT/dconf/panel-layout.dconf"
THEME_DCONF_FILE="$REPO_ROOT/dconf/theme.dconf"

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

write_section() {
    local schema="$1"
    local dconf_prefix="$2"
    shift 2
    local out=""
    for key in "$@"; do
        local val
        val="$(dconf read "${dconf_prefix}/${key}")"
        if [[ -n "$val" ]]; then
            out+="${key}=${val}"$'\n'
        fi
    done
    if [[ -n "$out" ]]; then
        printf '\n[%s]\n%s' "$schema" "$out"
    fi
}

mkdir -p "$(dirname "$SCHEMA_FILE")" "$(dirname "$DCONF_FILE")"

{
    echo "[org.cinnamon]"
    for key in "${KEYS[@]}"; do
        val="$(dconf read "/org/cinnamon/$key")"
        if [[ -n "$val" ]]; then
            echo "${key}=${val}"
        fi
    done
    write_section "org.cinnamon.theme" "/org/cinnamon/theme" name
    write_section "org.cinnamon.desktop.interface" "/org/cinnamon/desktop/interface" gtk-theme icon-theme cursor-theme
    write_section "org.cinnamon.desktop.wm.preferences" "/org/cinnamon/desktop/wm/preferences" theme
    write_section "org.gnome.desktop.interface" "/org/gnome/desktop/interface" gtk-theme icon-theme cursor-theme color-scheme
    write_section "org.x.apps.portal" "/org/x/apps/portal" color-scheme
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

{
    write_section "org/cinnamon/theme" "/org/cinnamon/theme" name
    write_section "org/cinnamon/desktop/interface" "/org/cinnamon/desktop/interface" gtk-theme icon-theme cursor-theme
    write_section "org/cinnamon/desktop/wm/preferences" "/org/cinnamon/desktop/wm/preferences" theme
    write_section "org/gnome/desktop/interface" "/org/gnome/desktop/interface" gtk-theme icon-theme cursor-theme color-scheme
    write_section "org/x/apps/portal" "/org/x/apps/portal" color-scheme
} | sed '1{/^$/d;}' > "$THEME_DCONF_FILE"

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
echo "  - $THEME_DCONF_FILE"
echo "  - $SPICES_DEST/"
echo "Remember to review 'git diff' for personal paths, API keys, or coordinates before committing."
