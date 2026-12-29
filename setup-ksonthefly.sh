#!/bin/sh
# Install or remove ksonthefly for TeX Live on Linux and WSL.
#   sh setup-ksonthefly.sh          install and build the package index
#   sh setup-ksonthefly.sh remove   remove it again
# TeX Live is found through kpsewhich on the PATH. Do not run this with sudo:
# packages are installed later by the user who compiles.
set -eu

die() { echo "setup-ksonthefly: $*" >&2; exit 1; }

command -v kpsewhich >/dev/null 2>&1 ||
    die "kpsewhich not found; add the TeX Live bin folder to PATH"
bindir=$(kpsewhich -var-value SELFAUTOLOC)
dist=$(kpsewhich -var-value TEXMFDIST)
[ -d "$bindir" ] && [ -d "$dist" ] || die "cannot locate TeX Live"
hookdir=$dist/scripts/ksonthefly
src=$(cd "$(dirname "$0")" && pwd)/scripts/ksonthefly
marker="# installed by setup-ksonthefly"
echo "TeX Live: $bindir"

# true if the file does not exist or was written by this script
ours() { [ ! -e "$1" ] || grep -qF "$marker" "$1"; }

for name in mktextex ksonthefly; do
    ours "$bindir/$name" || die "$bindir/$name exists and is not ours"
done

# tlmgr has to work for this user, during a compile
[ -x "$bindir/tlmgr" ] ||
    die "no tlmgr here. TeX Live from a Linux distribution (apt, dnf) cannot
  be used; install TeX Live from https://tug.org/texlive/"
[ -w "$dist" ] && [ -w "$bindir" ] ||
    die "$dist is not writable by $(id -un), so packages cannot be installed
  while compiling. Install TeX Live in your home folder, or change the owner:
  sudo chown -R $(id -un) $(dirname "$dist")"

if [ "${1:-}" = remove ]; then
    rm -f "$bindir/mktextex" "$bindir/ksonthefly"
    for f in mktextex.tlu ksonthefly.tlu make-fontindex.tlu fontnames.tsv; do
        rm -f "$hookdir/$f"
    done
    rmdir "$hookdir" 2>/dev/null || true
    "$bindir/mktexlsr" "$dist"
    echo "Removed. Installed packages and the index are left as they are."
    exit 0
fi

[ -f "$src/mktextex.tlu" ] || die "not found: $src/mktextex.tlu"

echo "[1/4] copying the scripts to $hookdir"
mkdir -p "$hookdir"
cp "$src"/*.tlu "$src/fontnames.tsv" "$hookdir/"

echo "[2/4] creating mktextex and ksonthefly in $bindir"
for name in mktextex ksonthefly; do
    printf '#!/bin/sh\n%s\nexec texlua "%s" "$@"\n' \
        "$marker" "$hookdir/$name.tlu" > "$bindir/$name"
    chmod 755 "$bindir/$name"
done

echo "[3/4] updating the file name database"
"$bindir/mktexlsr" "$dist"

echo "[4/4] building the package index"
"$bindir/mktextex" --update-index

echo
echo "Done. Compile with:  ksonthefly pdflatex document.tex"
