PKG_CODE="SSTaconf"
VERSION="2.73"
URL="https://ftpmirror.gnu.org/gnu/autoconf/autoconf-2.73.tar.xz"
SHA256=""

build_autoconf() {
    banner "Building: autoconf ${VERSION}"
    local dest="${STAGING}/autoconf"
    rm -rf "$dest" "${WORK}/autoconf-${VERSION}"

    download "${URL}" "${SOURCES}/autoconf-${VERSION}.tar.xz"
    cd "$WORK" && tar xf "${SOURCES}/autoconf-${VERSION}.tar.xz"

    # autoconf is a pure Perl/shell package -- it doesn't need cross-compilation
    # in the traditional sense, but we install it to the target prefix.
    cd "${WORK}/autoconf-${VERSION}"
    log "  Configuring autoconf..."
    ./configure --prefix="${PREFIX}" \
        > "${LOGS}/autoconf-configure.log" 2>&1

    log "  Installing autoconf..."
    logged_make "${LOGS}/autoconf-install.log" install DESTDIR="${dest}"

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/autoconf"
}
