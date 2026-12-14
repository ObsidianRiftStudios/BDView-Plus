#!/bin/sh
# Build an .rpm package of BDView+ for UltramarineOS / Fedora, with its SHA-256 file.
#   packaging/build-rpm.sh          -> releases/fedora/  (Ultramarine 45)
#   packaging/build-rpm.sh 44       -> releases/fedora/  (Ultramarine 44)
# Needs cargo (to collect the crates) and docker or podman. The package is built in a clean
# Fedora container of the chosen release, so it can be built on any distribution.
# Install with:  sudo dnf install ./releases/fedora/bdview-plus-*.fc45.x86_64.rpm
set -e
cd "$(dirname "$0")/.."
RELEASE=${1:-45}
VERSION=$(sed -n 's/^version *= *"\(.*\)"/\1/p' Cargo.toml | head -n1)
NAME=bdview-plus-$VERSION
ENGINE=${ENGINE:-$(command -v podman || command -v docker)} || { echo "docker or podman is needed" >&2; exit 1; }

OUT=$PWD/releases/fedora
WORK=$PWD/target/rpm/work
rm -rf "$WORK"
# replace only this version's packages for this Fedora release
rm -f "$OUT"/*-"$VERSION"-*.fc"$RELEASE".*rpm*
mkdir -p "$OUT" "$WORK/$NAME"

# Source archive: the tracked and not yet committed files, as they are in the working tree.
git ls-files -z --cached --others --exclude-standard |
    xargs -0 sh -c 'for f; do if [ -e "$f" ]; then cp --parents "$f" "$0"; fi; done' "$WORK/$NAME"
tar -C "$WORK" -czf "$WORK/$NAME.tar.gz" "$NAME"
# Crates, so that rpmbuild (and mock or Koji) needs no network.
cargo vendor --locked --quiet "$WORK/vendor" >/dev/null
tar -C "$WORK" -czf "$WORK/$NAME-vendor.tar.gz" vendor
cp packaging/rpm/bdview-plus.spec "$WORK/"

"$ENGINE" run --rm -v "$WORK:/src:ro,Z" -v "$OUT:/out:Z" \
    -e VERSION="$VERSION" -e OWNER="$(id -u):$(id -g)" "registry.fedoraproject.org/fedora:$RELEASE" sh -ec '
    dnf -y -q install rpm-build "dnf-command(builddep)" >/dev/null
    dnf -y -q builddep /src/bdview-plus.spec >/dev/null
    rpmbuild -bb /src/bdview-plus.spec --define "_topdir /tmp/rpm" \
        --define "_sourcedir /src" --define "pkg_version $VERSION"
    cp /tmp/rpm/RPMS/*/*.rpm /out/
    # rootless podman already maps container root to the calling user
    [ -e /run/.containerenv ] || chown "$OWNER" /out/*.fc*.rpm
'
rm -rf "$WORK"
# checksums name the file only, so "sha256sum -c" works wherever the two files are downloaded
(cd "$OUT" && for p in *.fc"$RELEASE".*.rpm; do sha256sum "$p" > "$p.sha256"; done)
echo "built:"
ls "$OUT"/*.fc"$RELEASE".*rpm*
