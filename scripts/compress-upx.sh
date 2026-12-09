#!/usr/bin/env bash
# Compresses a built tailscale binary with UPX (--best --lzma) natively,
# writing <binary>.upx alongside the uncompressed binary.
#
# Usage: scripts/compress-upx.sh <arch> <binary-path>
#
# UPX is run from PATH (override with UPX_BIN). The workflow's "Install UPX"
# step downloads a pinned UPX release onto PATH; locally, install it with
# your package manager or from https://github.com/upx/upx/releases.
#
# Skips architectures unsupported by UPX (loong64, mips64, mips64le, s390x) with
# a warning, leaving only the uncompressed binary.
set -euo pipefail

if [ "$#" -ne 2 ]; then
	echo "usage: $0 <arch> <binary-path>" >&2
	exit 2
fi

arch="$1"
bin_path="$2"

if [ ! -f "$bin_path" ]; then
	echo "::error::Binary not found: $bin_path" >&2
	exit 1
fi

case "$arch" in
loong64 | mips64 | mips64le | s390x)
	echo "::warning::UPX does not support $arch; skipping compression and keeping uncompressed binary only."
	exit 0
	;;
esac

upx_bin="${UPX_BIN:-upx}"
if ! command -v "$upx_bin" >/dev/null 2>&1; then
	echo "::error::UPX not found (looked for '$upx_bin' on PATH). Install UPX locally (e.g. 'sudo apt-get install -y upx' on Debian/Ubuntu, or 'brew install upx' on macOS) or download it from https://github.com/upx/upx/releases" >&2
	exit 1
fi

dir="$(cd "$(dirname "$bin_path")" && pwd)"
bin="$(basename "$bin_path")"
out="${bin}.upx"

rm -f "$dir/$out"
echo "Compressing $bin with UPX (--best --lzma)"
"$upx_bin" --best --lzma -o "$dir/$out" "$dir/$bin"

"$upx_bin" -t "$dir/$out"

ls -lh "$dir/$bin" "$dir/$out"
