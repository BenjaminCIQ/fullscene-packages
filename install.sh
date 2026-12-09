#!/bin/sh
# Installs the Fullscene home box from its package source (EDGE_SPEC 11). Run by the install line, which checks
# this file's SHA-256 first; it carries our source with its key, and the source's limits.
#   sudo sh fullscene-install.sh [stable|early]
set -eu
channel=${1:-stable}
case $channel in
stable | early) ;;
*)
	echo "usage: sudo sh fullscene-install.sh [stable|early]" >&2
	exit 2
	;;
esac
if [ "$(id -u)" != 0 ]; then
	echo "Run this with sudo." >&2
	exit 1
fi
. /etc/os-release
if [ "$(dpkg --print-architecture)" != arm64 ] || [ "${VERSION_ID:-}" != 13 ]; then
	echo "The home box needs 64-bit Debian 13, or the Raspberry Pi OS built on it." >&2
	exit 1
fi
src=/etc/apt/sources.list.d/fullscene-box.sources
cat >"$src" <<'EOF'
# Fullscene home box: our package source and its key (EDGE_SPEC 11). Installed by the fullscene-box package.
# Suites is the channel: stable, or early for the developer's own box.
Types: deb
URIs: https://benjaminciq.github.io/fullscene-packages/
Suites: stable
Components: main
Architectures: arm64
Signed-By:
 -----BEGIN PGP PUBLIC KEY BLOCK-----
 .
 mDMEaxnGHxYJKwYBBAHaRw8BAQdA711tEhOypQpl8snsRpvB45pNWeMaFyTNx2bm
 bb3mo160EkZ1bGxzY2VuZSBwYWNrYWdlc4iQBBMWCgA4FiEEz+ISxaTyoq/la/CY
 oAxJy9/YbYQFAmsZxh8CGwMFCwkIBwIGFQoJCAsCBBYCAwECHgECF4AACgkQoAxJ
 y9/YbYSM0AEAtkSY6SrpQE+Ky2ai+JKbFAAN2g/ML1VJYZB1Wbo8/NcA/2GHxi8+
 kozCW40+K/7/pZ7gWsUYn+TzqxMbiVg35NkF
 =A0pH
 -----END PGP PUBLIC KEY BLOCK-----
EOF
sed -i "s/^Suites: .*/Suites: $channel/" "$src"
cat >/etc/apt/preferences.d/fullscene-box <<'EOF'
# Fullscene home box (EDGE_SPEC 11): our package source may supply only our own package.
Package: *
Pin: release o=Fullscene
Pin-Priority: -1

Package: fullscene-box
Pin: release o=Fullscene
Pin-Priority: 500
EOF
apt-get -q update
# confold: keep the channel written above when the package brings its own copy of the source.
DEBIAN_FRONTEND=noninteractive apt-get -q -y install -o Dpkg::Options::=--force-confold fullscene-box
