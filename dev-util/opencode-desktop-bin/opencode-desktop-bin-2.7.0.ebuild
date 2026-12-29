# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop unpacker xdg

DESCRIPTION="Open source AI coding desktop application (binary version)"
HOMEPAGE="https://opencode.ai"
SRC_URI="https://github.com/anomalyco/opencode/releases/download/v${PV}/opencode-desktop-linux-amd64.deb -> ${P}.deb"

S="${WORKDIR}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="amd64"
IUSE="+cli"
RESTRICT="bindist mirror strip"

QA_PREBUILT="opt/opencode-desktop/*"
QA_PRESTRIPPED="opt/opencode-desktop/.*"
QA_FLAGS_IGNORED="opt/opencode-desktop/.*"

RDEPEND="
	app-accessibility/at-spi2-core:2
	app-crypt/libsecret
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/fontconfig
	media-libs/freetype
	media-libs/mesa[gbm(+)]
	net-print/cups
	sys-apps/dbus
	sys-apps/util-linux
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libXScrnSaver
	x11-libs/libXtst
	x11-libs/libdrm
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/pango
	x11-misc/xdg-utils
"

BDEPEND="app-arch/tar"

src_install() {
	exeinto /opt/opencode-desktop
	newexe usr/bin/opencode opencode-desktop
	newexe usr/share/opencode/opencode-cli opencode-cli

	insinto /opt/opencode-desktop
	doins usr/share/opencode/opencode-cli.version

	dosym -r /opt/opencode-desktop/opencode-desktop /usr/bin/opencode-desktop
	use cli && dosym -r /opt/opencode-desktop/opencode-cli /usr/bin/opencode

	# Install desktop icons
	if [[ -d usr/share/icons ]]; then
		insinto /usr/share/icons
		doins -r usr/share/icons/*
	fi

	# Install desktop entries, pointing them at the renamed GUI launcher
	local -a desktop_entries=( usr/share/applications/*.desktop )
	if [[ ${#desktop_entries[@]} -gt 0 && -e ${desktop_entries[0]} ]]; then
		local desktop_file
		mkdir -p "${T}/applications" || die
		for desktop_file in "${desktop_entries[@]}"; do
			sed \
				-e 's|^Exec=/usr/bin/opencode$|Exec=/usr/bin/opencode-desktop|' \
				-e 's|^Exec=/usr/bin/opencode |Exec=/usr/bin/opencode-desktop |' \
				"${desktop_file}" > "${T}/applications/${desktop_file##*/}" || die
		done
		domenu "${T}"/applications/*.desktop
	else
		make_desktop_entry "opencode-desktop" "OpenCode" "ai.opencode" "Development;"
	fi
}
