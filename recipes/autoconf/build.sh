PKG_CODE="SSTaconf"
VERSION="2.73"
URL="https://ftpmirror.gnu.org/gnu/autoconf/autoconf-2.73.tar.xz"
SHA256="9fd672b1c8425fac2fa67fa0477b990987268b90ff36d5f016dae57be0d6b52e"

build_autoconf() {
    banner "Building: autoconf ${VERSION}"
    local dest="${STAGING}/autoconf"
    rm -rf "$dest" "${WORK}/autoconf-${VERSION}"

    download "${URL}" "${SOURCES}/autoconf-${VERSION}.tar.xz"
    verify_sha256 "${SOURCES}/autoconf-${VERSION}.tar.xz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/autoconf-${VERSION}.tar.xz"

    # autoconf is a pure Perl/shell package -- it doesn't need cross-compilation
    # in the traditional sense, but we install it to the target prefix.
    cd "${WORK}/autoconf-${VERSION}"
    log "  Configuring autoconf..."
    ./configure --prefix="${PREFIX}" \
        > "${LOGS}/autoconf-configure.log" 2>&1

    log "  Installing autoconf..."
    logged_make "${LOGS}/autoconf-install.log" install DESTDIR="${dest}" || return 1

    # Point installed scripts at the packaged Solaris interpreters.
    local program
    for program in autoconf autoheader autom4te autoreconf autoscan autoupdate ifnames; do
        sed -i "s|/usr/bin/perl|${PREFIX}/bin/perl|g; s|/usr/bin/m4|${PREFIX}/bin/m4|g" \
            "${dest}${PREFIX}/bin/${program}" || return 1
    done

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/autoconf"
}
