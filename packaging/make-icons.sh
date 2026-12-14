#!/bin/sh
# Builds the hicolor icon sizes from the logo, assets/bdview-plus.png.
#   packaging/make-icons.sh DIR      writes DIR/<size>x<size>/apps/bdview-plus.png
# Needs ImageMagick. The packaging scripts call this; no generated icons are kept in the repository.
set -e
cd "$(dirname "$0")/.."
[ $# -eq 1 ] || { echo "usage: $0 DIR" >&2; exit 1; }
conv=$(command -v magick || command -v convert) || { echo "ImageMagick is needed to build the icons" >&2; exit 1; }
for s in 16 22 24 32 48 64 128 256 512; do
    mkdir -p "$1/${s}x${s}/apps"
    "$conv" assets/bdview-plus.png -filter Lanczos -resize ${s}x${s} "$1/${s}x${s}/apps/bdview-plus.png"
done
