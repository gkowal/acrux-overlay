# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ROCM_VERSION="7.2"

inherit cmake rocm cuda

DESCRIPTION="Port of Facebook's LLaMA model in C/C++"
HOMEPAGE="https://github.com/ggml-org/llama.cpp"

SHADERC_REV="b64fd42c4a2a9d501c47aca5d3571f7673a5e9cc"
GLSLANG_REV="e1b562a8bed273a02f30b59b66a5d499793cede5"
SPIRV_TOOLS_REV="ef96ed763b43b59b33b31b362f09a02b729fa1c9"
SPIRV_HEADERS_REV="04fd3caa1e8267e4d95c806cad901181728e1006"

SRC_URI="
	https://github.com/ggml-org/llama.cpp/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	vulkan? (
		https://github.com/google/shaderc/archive/${SHADERC_REV}.tar.gz -> shaderc-${SHADERC_REV}.tar.gz
		https://github.com/KhronosGroup/glslang/archive/${GLSLANG_REV}.tar.gz -> glslang-${GLSLANG_REV}.tar.gz
		https://github.com/KhronosGroup/SPIRV-Tools/archive/${SPIRV_TOOLS_REV}.tar.gz -> SPIRV-Tools-${SPIRV_TOOLS_REV}.tar.gz
		https://github.com/KhronosGroup/SPIRV-Headers/archive/${SPIRV_HEADERS_REV}.tar.gz
			-> SPIRV-Headers-${SPIRV_HEADERS_REV}.tar.gz
	)
"
S="${WORKDIR}/llama.cpp-${PV}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="amd64"

CPU_FLAGS_X86=( avx avx2 f16c avx512f avx512_vnni avx512_bf16 avx512vbmi bmi1 bmi2 )
IUSE="curl openblas +openmp rocm vulkan cuda ${CPU_FLAGS_X86[@]/#/cpu_flags_x86_}"

REQUIRED_USE="
	rocm? ( ${ROCM_REQUIRED_USE} )
"

RDEPEND="
	curl? ( net-misc/curl:= )
	openblas? ( sci-libs/openblas:= )
	rocm? (
		>=dev-util/hip-${ROCM_VERSION}:=
		>=sci-libs/hipBLAS-${ROCM_VERSION}:=[${ROCM_USEDEP}]
	)
	vulkan? ( media-libs/vulkan-loader:= )
"
DEPEND="${RDEPEND}
	cuda? ( dev-util/nvidia-cuda-toolkit:= )
	vulkan? (
		dev-util/vulkan-headers
	)
"
BDEPEND="
	virtual/pkgconfig
"

src_prepare() {
	default
	if use vulkan; then
		mv "${WORKDIR}/glslang-${GLSLANG_REV}" "${WORKDIR}/shaderc-${SHADERC_REV}/third_party/glslang" || die
		mv "${WORKDIR}/SPIRV-Tools-${SPIRV_TOOLS_REV}" "${WORKDIR}/shaderc-${SHADERC_REV}/third_party/spirv-tools" || die
		mv "${WORKDIR}/SPIRV-Headers-${SPIRV_HEADERS_REV}" \
			"${WORKDIR}/shaderc-${SHADERC_REV}/third_party/spirv-headers" || die
	fi
	use cuda && cuda_src_prepare
	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DGGML_BLAS=$(usex openblas ON OFF)
		-DGGML_VULKAN=$(usex vulkan ON OFF)
		-DGGML_HIP=$(usex rocm ON OFF)
		-DGGML_OPENMP=$(usex openmp ON OFF)
		-DGGML_CURL=$(usex curl ON OFF)
		-DGGML_CUDA=$(usex cuda ON OFF)
		-DGGML_NATIVE=OFF
		-DBUILD_SHARED_LIBS=ON
		-DGGML_AVX=$(usex cpu_flags_x86_avx ON OFF)
		-DGGML_AVX2=$(usex cpu_flags_x86_avx2 ON OFF)
		-DGGML_F16C=$(usex cpu_flags_x86_f16c ON OFF)
		-DGGML_AVX512=$(usex cpu_flags_x86_avx512f ON OFF)
		-DGGML_AVX512_VNNI=$(usex cpu_flags_x86_avx512_vnni ON OFF)
		-DGGML_AVX512_BF16=$(usex cpu_flags_x86_avx512_bf16 ON OFF)
		-DGGML_AVX512_VBMI=$(usex cpu_flags_x86_avx512vbmi ON OFF)
	)

	if use openblas; then
		mycmakeargs+=(
			-DGGML_BLAS_VENDOR=OpenBLAS
		)
	fi

	if use rocm; then
		rocm_use_hipcc
		mycmakeargs+=(
			-DGPU_TARGETS="$(get_amdgpu_flags)"
			-DAMDGPU_TARGETS="$(get_amdgpu_flags)"
		)
	fi

	if use vulkan; then
		mycmakeargs+=(
			-DGGML_VULKAN_SHADERC_SOURCE_DIR="${WORKDIR}/shaderc-${SHADERC_REV}"
		)
	fi

	if use cuda; then
		mycmakeargs+=(
			-DCMAKE_CUDA_HOST_COMPILER="$(cuda_gccdir)/g++"
			-DCMAKE_CUDA_ARCHITECTURES="61"
		)
	fi

	cmake_src_configure
}
