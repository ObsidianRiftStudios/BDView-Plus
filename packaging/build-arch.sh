#!/bin/sh
# Build an Arch Linux package of BDView+, with its SHA-256 file.
#   packaging/build-arch.sh          -> releases/arch/
# Needs cargo (to collect the crates) and docker or podman. The package is built in a clean
# Arch container, so it can be built on any distribution.
# Install with:  sudo pacman -U ./releases/arch/bdview-plus-*.pkg.tar.zst
set -e
cd "$(dirname "$0")/.."
VERSION=$(sed -n 's/^version *= *"\(.*\)"/\1/p' Cargo.toml | head -n1)
NAME=bdview-plus-$VERSION
ENGINE=${ENGINE:-$(command -v podman || command -v docker)} || { echo "docker or podman is needed" >&2; exit 1; }

OUT=$PWD/releases/arch
WORK=$PWD/target/arch/work
rm -rf "$WORK"
# replace only this version's packages
rm -f "$OUT"/"$NAME"-*.pkg.tar.zst*
mkdir -p "$OUT" "$WORK/$NAME"

# Source archive: the tracked and not yet committed files, as they are in the working tree.
# Files deleted but not yet committed are still listed by git, so copy only those that exist.
git ls-files -z --cached --others --exclude-standard |
    xargs -0 sh -c 'for f; do if [ -e "$f" ]; then cp --parents "$f" "$0"; fi; done' "$WORK/$NAME"
tar -C "$WORK" -czf "$WORK/$NAME.tar.gz" "$NAME"
# Crates, so that makepkg needs no network.
cargo vendor --locked --quiet "$WORK/vendor" >/dev/null
tar -C "$WORK" -czf "$WORK/$NAME-vendor.tar.gz" vendor
sed "s/^pkgver=.*/pkgver=$VERSION/" packaging/arch/PKGBUILD > "$WORK/PKGBUILD"

"$ENGINE" run --rm -v "$WORK:/src:ro,Z" -v "$OUT:/out:Z" \
    -e OWNER="$(id -u):$(id -g)" docker.io/library/archlinux:latest bash -ec '
    . /src/PKGBUILD
    pacman -Syu --noconfirm --needed base-devel "${depends[@]}" "${makedepends[@]}" >/dev/null
    # makepkg refuses to run as root
    useradd -m build
    cp -r /src /tmp/pkg
    chown -R build /tmp/pkg
    su build -c "cd /tmp/pkg && PKGDEST=/tmp/pkg/out makepkg"
    cp /tmp/pkg/out/*.pkg.tar.zst /out/
    # rootless podman already maps container root to the calling user
    [ -e /run/.containerenv ] || chown "$OWNER" /out/*.pkg.tar.zst
'
rm -rf "$WORK"
# the checksum names the file only, so "sha256sum -c" works wherever the two files are downloaded
(cd "$OUT" && for p in "$NAME"-*.pkg.tar.zst; do sha256sum "$p" > "$p.sha256"; done)
echo "built:"
ls "$OUT"/"$NAME"-*
