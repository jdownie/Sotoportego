#!/bin/sh
#
# Build a Haiku .hpkg for Sotoportego.
#
# Layout inside the package: apps/Sotoportego/{Sotoportego, sotoportego_server,
# sotoportego_cli}. Installs to /boot/system (or ~/config) via `pkgman install`
# or by dropping the file into a packages/ directory.
#
set -e

# Repository root (this script lives in scripts/).
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

VERSION=0.2.3-1

# Two different things are called "architecture" on Haiku, and on a 32-bit
# *hybrid* image they are not the same string:
#
#   * object directories are named by makefile-engine from `uname -m` (which
#     reports BePC there, mapped to x86) plus the compiler major, e.g.
#     objects.x86-cc15-release;
#   * a package must declare the image's *primary* architecture -- the one
#     pkgman will accept. `getarch -p` reports x86_gcc2 there even when the
#     shell has been switched to the secondary toolchain with `setarch x86`.
#     HaikuPorts labels its secondary-arch builds exactly this way:
#     openvpn_x86-<version>-x86_gcc2.hpkg.
#
# Using a single value for both produces an architecture=x86 package that pkgman
# refuses with a bare "package … is not installable" and no hint why.
CPU=$(uname -m)
[ "$CPU" = "BePC" ] && CPU=x86
CC_TAG="cc$(cc -dumpversion 2>/dev/null | cut -d. -f1)"
PKG_ARCH=$(getarch -p 2>/dev/null || getarch)
OUT="$ROOT/dist/sotoportego-$VERSION-$PKG_ARCH.hpkg"

# The project needs C++11 (lambdas, in VPNGateFetcher.cpp among others) and the
# legacy gcc2 cannot compile it. Say that here rather than dying in the parser.
if [ "$CC_TAG" = "cc2" ]; then
	echo "error: 'cc' is gcc2 ($(cc -dumpversion 2>/dev/null)); this project needs the" >&2
	echo "       modern compiler. On a 32-bit hybrid image, run:" >&2
	echo "         setarch x86 $0" >&2
	exit 1
fi

# Build everything first.
make

# Locate the release object directory per binary. Match the *current* compiler
# rather than any objects.<cpu>-*-release: a stale gcc2 directory sitting beside
# a good build is otherwise picked up as the newest by mtime, and packaged.
find_binary() {
	# $1 = source subdir, $2 = binary name
	local dir
	dir=$(ls -dt "src/$1"/objects."$CPU"-"$CC_TAG"-*-release 2>/dev/null | head -n 1)
	echo "$dir/$2"
}

GUI=$(find_binary gui Sotoportego)
SERVER=$(find_binary server sotoportego_server)
CLI=$(find_binary cli sotoportego_cli)

for f in "$GUI" "$SERVER" "$CLI"; do
	if [ ! -f "$f" ]; then
		echo "error: missing binary $f (build failed?)" >&2
		exit 1
	fi
done

# Stage the package tree.
STAGE=$(mktemp -d /tmp/sotoportego-pkg.XXXXXX)
trap 'rm -rf "$STAGE"' EXIT

mkdir -p "$STAGE/apps/Sotoportego"
cp "$GUI"    "$STAGE/apps/Sotoportego/Sotoportego"
cp "$SERVER" "$STAGE/apps/Sotoportego/sotoportego_server"
cp "$CLI"    "$STAGE/apps/Sotoportego/sotoportego_cli"
# The checked-in PackageInfo carries an @ARCH@ placeholder so it stays
# arch-agnostic; fill it in with the *package* architecture (the image's primary,
# not the shell's toolchain arch — see the note at the top of this script).
sed "s/@ARCH@/$PKG_ARCH/" packaging/sotoportego.PackageInfo > "$STAGE/.PackageInfo"

mkdir -p "$ROOT/dist"
rm -f "$OUT"
package create -C "$STAGE" "$OUT"

echo "Created $OUT"
