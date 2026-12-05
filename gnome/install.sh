#!/bin/bash

# Build repalac as a Flatpak and install it for the current user.
#
# Needs only flatpak and the GNOME runtime (no SDK or flatpak-builder): the app is a single
# Python file, and the runtime already ships Python, PyGObject, libadwaita and ffmpeg.
#
# Usage: ./install.sh            build and install
#        ./install.sh --bundle   also write repalac.flatpak, to install on another machine

set -euo pipefail
cd "$(dirname "$(realpath "$0")")"

APP_ID=io.github.chayotesudado.Repalac
RUNTIME=org.gnome.Platform
VERSION=51
BRANCH=master
BUILD=.flatpak
REMOTE=repalac

flatpak info --user "$RUNTIME//$VERSION" &>/dev/null ||
  flatpak install --user -y flathub "$RUNTIME//$VERSION"

rm -rf "$BUILD/app"
flatpak build-init "$BUILD/app" "$APP_ID" "$RUNTIME" "$RUNTIME" "$VERSION"

install -Dm755 repalac "$BUILD/app/files/bin/repalac"
install -Dm644 "$APP_ID.desktop" "$BUILD/app/files/share/applications/$APP_ID.desktop"
install -Dm644 "icons/$APP_ID.svg" "$BUILD/app/files/share/icons/hicolor/scalable/apps/$APP_ID.svg"
install -Dm644 "icons/$APP_ID-symbolic.svg" "$BUILD/app/files/share/icons/hicolor/symbolic/apps/$APP_ID-symbolic.svg"
install -Dm644 ../LICENSE "$BUILD/app/files/share/licenses/$APP_ID/LICENSE"
install -Dm644 "$APP_ID.metainfo.xml" "$BUILD/app/files/share/metainfo/$APP_ID.metainfo.xml"

# The repo's appstream (what GNOME Software reads) is built from share/app-info. flatpak-builder
# would compose it from the metainfo; without it, wrap the metainfo into a catalog by hand.
mkdir -p "$BUILD/app/files/share/app-info/xmls"
{
  echo '<?xml version="1.0" encoding="UTF-8"?>'
  echo "<components version=\"0.16\" origin=\"$REMOTE\">"
  sed -e '/^<?xml/d' \
    -e "s|</component>|  <bundle type=\"flatpak\">app/$APP_ID/$(flatpak --default-arch)/$BRANCH</bundle>\n</component>|" \
    "$APP_ID.metainfo.xml"
  echo '</components>'
} | gzip -n >"$BUILD/app/files/share/app-info/xmls/$APP_ID.xml.gz"

# Home and removable drives, so paths stay readable and output can go next to the FLACs.
# Folders elsewhere still work through the file chooser and drag and drop (portals).
flatpak build-finish "$BUILD/app" \
  --command=repalac \
  --share=ipc \
  --socket=wayland \
  --socket=fallback-x11 \
  --device=dri \
  --filesystem=home \
  --filesystem=/run/media

flatpak build-export --update-appstream "$BUILD/repo" "$BUILD/app" "$BRANCH"

# Install from the local repo as a real remote, not from a bundle. A bundle leaves a remote with
# no URL, and GNOME Software then fails to refresh it and hides other installed apps too.
flatpak remote-add --user --if-not-exists --no-gpg-verify \
  --title="Repalac (local build)" "$REMOTE" "file://$PWD/$BUILD/repo"
flatpak update --user -y --appstream "$REMOTE"
flatpak install --user -y --reinstall "$REMOTE" "app/$APP_ID//$BRANCH"

if [[ ${1:-} == --bundle ]]; then
  flatpak build-bundle "$BUILD/repo" repalac.flatpak "$APP_ID" "$BRANCH" \
    --runtime-repo=https://dl.flathub.org/repo/flathub.flatpakrepo
  echo "Wrote $PWD/repalac.flatpak"
fi

echo "Installed. Find \"Repalac\" in Activities, or run: flatpak run $APP_ID"
