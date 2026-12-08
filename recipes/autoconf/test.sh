#!/bin/sh
# autoconf/test.sh — runs on the Solaris 7 VM after pkgadd of SSTaconf.
# Exit 0 = pass; non-zero = fail.
#
# autoconf is pure Perl/shell (no compiled code), so the test verifies
# the script installation and round-trips a minimal configure.ac.

set -e
SST_PREFIX="${SST_PREFIX:-/opt/sst}"
AUTOCONF=${SST_PREFIX}/bin/autoconf
M4=${SST_PREFIX}/bin/m4

[ -x "$AUTOCONF" ] || { echo "FAIL: $AUTOCONF not executable"; exit 1; }

# autoconf is a Perl script, not an ELF binary.
file "$AUTOCONF" | grep -qi "perl\|script\|text" \
    || { echo "FAIL: $AUTOCONF is not a script: $(file $AUTOCONF)"; exit 1; }

$AUTOCONF --version | head -1

tmp=/tmp/sst-autoconf-test.$$
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp"
cd "$tmp"

# Minimal configure.ac — just enough to exercise AC_INIT, AC_OUTPUT,
# and the m4 → configure generation path.
cat > configure.ac <<'AUTOCONF_IN'
AC_INIT([ssttest], [1.0])
AC_CONFIG_SRCDIR([configure.ac])
AC_PROG_CC
AC_OUTPUT
AUTOCONF_IN

$AUTOCONF 2>&1 || { echo "FAIL: autoconf generation failed"; exit 1; }

# Should have produced a configure script.
[ -f configure ] || { echo "FAIL: autoconf did not produce configure"; exit 1; }
[ -x configure ] || chmod +x configure

# Quick syntax check on the generated script — don't actually run
# configure (it might not find a cross-compiler path depending on
# snapshot state).
sh -n configure \
    || { echo "FAIL: generated configure has syntax errors"; exit 1; }

echo "PASS: autoconf configure.ac → configure round-trip"
