# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit optfeature systemd

MY_PN="${PN%-bin}"
MY_URI="https://github.com/garethgeorge/${MY_PN}/releases/download/v${PV}"

DESCRIPTION="Web UI and orchestrator for restic backups (binary package)"
HOMEPAGE="https://garethgeorge.github.io/backrest https://github.com/garethgeorge/backrest"
SRC_URI="
	amd64? ( ${MY_URI}/${MY_PN}_Linux_x86_64.tar.gz -> ${P}-amd64.tar.gz )
	arm64? ( ${MY_URI}/${MY_PN}_Linux_arm64.tar.gz -> ${P}-arm64.tar.gz )
"
S="${WORKDIR}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND=">=app-backup/restic-0.20.0"

QA_PREBUILT="usr/bin/backrest"

src_install() {
	dobin "${MY_PN}"
	dodoc README.md CHANGELOG.md

	systemd_dounit "${FILESDIR}/${MY_PN}.service"
	newinitd "${FILESDIR}/${MY_PN}.initd" "${MY_PN}"
	newconfd "${FILESDIR}/${MY_PN}.confd" "${MY_PN}"
}

pkg_postinst() {
	optfeature "rclone remote storage backend support" net-misc/rclone

	elog "By default, the Backrest service listens on http://127.0.0.1:9898."
	elog "OpenRC users can configure options in ${EROOT}/etc/conf.d/${MY_PN}."
	elog "systemd users can customize the unit via 'systemctl edit ${MY_PN}.service'."
}
