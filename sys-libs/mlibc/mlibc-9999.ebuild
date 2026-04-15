# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="mlibc C library"
HOMEPAGE="https://github.com/managarm/mlibc"

inherit crossdev meson git-r3

EGIT_REPO_URI="https://github.com/YakDist/mlibc.git"
EGIT_BRANCH="master"

# Subproject commits
FRIGG_COMMIT="58fb2ab734934cf4b245f833797ab5eeefeb60c0"
FREESTND_C_COMMIT="d33711241b46ecb8f2ad33927fcefdcb3ac0162e"
FREESTND_CXX_COMMIT="a6b351e0ab3e74e5789b01fa1447e4cd62373da7"
LIBSMARTER_COMMIT="f7d061bc37d485418344452c7ceb28d5df3ba85d"

SRC_URI="
    https://github.com/managarm/frigg/archive/${FRIGG_COMMIT}.tar.gz -> frigg-${FRIGG_COMMIT}.tar.gz
    https://github.com/osdev0/freestnd-c-hdrs/archive/${FREESTND_C_COMMIT}.tar.gz -> freestnd-c-hdrs-${FREESTND_C_COMMIT}.tar.gz
    https://github.com/osdev0/freestnd-cxx-hdrs/archive/${FREESTND_CXX_COMMIT}.tar.gz -> freestnd-cxx-hdrs-${FREESTND_CXX_COMMIT}.tar.gz
    https://github.com/managarm/libsmarter/archive/${LIBSMARTER_COMMIT}.tar.gz -> libsmarter-${LIBSMARTER_COMMIT}.tar.gz
"

LICENSE=""

SLOT="0"

KEYWORDS="amd64"

IUSE="headers-only"

# A space delimited list of portage features to restrict. man 5 ebuild
# for details.  Usually not needed.
#RESTRICT="strip"

src_unpack() {
	git-r3_src_unpack
	unpack ${A}
}

src_prepare() {
	default

	mv "${WORKDIR}/frigg-${FRIGG_COMMIT}" \
        "${S}/subprojects/frigg" || die

	mv "${WORKDIR}/freestnd-c-hdrs-${FREESTND_C_COMMIT}" \
        "${S}/subprojects/freestnd-c-hdrs" || die

    mv "${WORKDIR}/freestnd-cxx-hdrs-${FREESTND_CXX_COMMIT}" \
        "${S}/subprojects/freestnd-cxx-hdrs" || die

    mv "${WORKDIR}/libsmarter-${LIBSMARTER_COMMIT}" \
        "${S}/subprojects/libsmarter" || die
}

src_configure() {
	local emesonargs=(
		# Force fallback for all bundled deps to ensure consistency
        --force-fallback-for=frigg,freestnd-c-hdrs,freestnd-cxx-hdrs,libsmarter
	)

	# crossdev expects headers-only instead of headers_only
	if use headers-only; then
		einfo "BUILDING HEADERS ONLY"
		emesonargs+=(-Dheaders_only=true)
		# try to get meson.eclass to generate a cross file for Yak
		CHOST="x86_64-pc-yak-mlibc"
	fi

	target_is_not_host && sysroot=/usr/${CTARGET}

	emesonargs+=(--prefix=${EPREFIX}${sysroot}/usr)

	meson_src_configure
}

#src_compile() {
	# emake is a script that calls the standard GNU make with parallel
	# building options for speedier builds (especially on SMP systems).
	# Try emake first.  It might not work for some packages, because
	# some makefiles have bugs related to parallelism, in these cases,
	# use emake -j1 to limit make to a single process.  The -j1 is a
	# visual clue to others that the makefiles have bugs that have been
	# worked around.

	#emake
#}

# The following src_install function is implemented as default by portage, so
# you only need to call it, if you need different behaviour.
#src_install() {
	# You must *personally verify* that this trick doesn't install
	# anything outside of DESTDIR; do this by reading and
	# understanding the install part of the Makefiles.
	# This is the preferred way to install.
	#emake DESTDIR="${D}" install

	# When you hit a failure with emake, do not just use make. It is
	# better to fix the Makefiles to allow proper parallelization.
	# If you fail with that, use "emake -j1", it's still better than make.

	# For Makefiles that don't make proper use of DESTDIR, setting
	# prefix is often an alternative.  However if you do this, then
	# you also need to specify mandir and infodir, since they were
	# passed to ./configure as absolute paths (overriding the prefix
	# setting).
	#emake \
	#	prefix="${D}"/usr \
	#	mandir="${D}"/usr/share/man \
	#	infodir="${D}"/usr/share/info \
	#	libdir="${D}"/usr/$(get_libdir) \
	#	install
	# Again, verify the Makefiles!  We don't want anything falling
	# outside of ${D}.
#}
