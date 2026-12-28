#!/usr/bin/env bash
# Installs the official ET: Legacy release from https://www.etlegacy.com
# To update, change all three values from https://www.etlegacy.com/download (Linux x86_64, archive).
set -ex

ETL_VERSION=v2.86.2
ETL_FILE_ID=785
ETL_SHA256=7f0d5aa3f630cbe6574592d1f41b2feb5542c5e7decada30f84251b3f8908018
SCRIPT_PATH="$( cd "$(dirname "$0")" ; pwd -P )"

apt-get update
apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        libgl1 \
        libopenal1 \
        libx11-6 \
        libxcursor1 \
        libxi6 \
        libxrandr2 \
        libxss1 \
        wmctrl \
        x11-utils \
        zenity

TMP=$(mktemp -d)
curl -fsSL --retry 5 --connect-timeout 20 --speed-limit 10000 --speed-time 30 --retry-all-errors -o "$TMP/etl.tar.gz" "https://www.etlegacy.com/download/file/${ETL_FILE_ID}"
echo "${ETL_SHA256}  $TMP/etl.tar.gz" | sha256sum -c -
mkdir -p /opt/etlegacy
tar -xzf "$TMP/etl.tar.gz" -C /opt/etlegacy --strip-components=1 --no-same-owner
rm -rf "$TMP"
test -x /opt/etlegacy/etl.x86_64
echo "$ETL_VERSION" > /opt/etlegacy/VERSION

install -m 755 "$SCRIPT_PATH/launcher.sh" /opt/etlegacy/launcher.sh
install -m 644 "$SCRIPT_PATH/EULA_Wolfenstein_Enemy_Territory.txt" /opt/etlegacy/

ICON=$(find /opt/etlegacy/icons -name '*.png' -o -name '*.svg' | sort | tail -1)
cat > /usr/share/applications/etlegacy.desktop <<DESKTOP
[Desktop Entry]
Type=Application
Name=ET: Legacy
Comment=Wolfenstein: Enemy Territory team shooter
Exec=/opt/etlegacy/launcher.sh
Icon=$ICON
Terminal=false
Categories=Game;ActionGame;
DESKTOP
mkdir -p $HOME/Desktop
install -m 755 /usr/share/applications/etlegacy.desktop $HOME/Desktop/etlegacy.desktop

chown -R 1000:1000 /opt/etlegacy
apt-get clean
rm -rf /var/lib/apt/lists/*
