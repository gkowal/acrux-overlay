# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit go-module shell-completion sysroot

DESCRIPTION="GitHub's official command line tool"
HOMEPAGE="https://cli.github.com/ https://github.com/cli/cli"
SRC_URI="https://github.com/cli/cli/archive/v${PV}.tar.gz -> ${P}.tar.gz"
SRC_URI+=" https://gentoo.clarokowal.com/${CATEGORY}/${PN}/${P}-deps.tar.xz"
S="${WORKDIR}/cli-${PV}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="amd64"

BDEPEND=">=dev-lang/go-1.27.3"

QA_PRESTRIPPED=usr/bin/gh

src_compile() {
	emake \
		GH_VERSION="v${PV}" \
		bin/gh manpages

	einfo "generating shell completion files"
	sysroot_try_run_prefixed bin/gh completion -s bash > "${T}"/gh.bash || die
	sysroot_try_run_prefixed bin/gh completion -s zsh > "${T}"/gh.zsh || die
	sysroot_try_run_prefixed bin/gh completion -s fish > "${T}"/gh.fish || die
}

src_install() {
	dobin bin/gh
	dodoc README.md
	doman share/man/man1/*

	[[ -s "${T}"/gh.bash ]] && newbashcomp "${T}"/gh.bash gh
	[[ -s "${T}"/gh.zsh ]] && newzshcomp "${T}"/gh.zsh _gh
	[[ -s "${T}"/gh.fish ]] && dofishcomp "${T}"/gh.fish
}
