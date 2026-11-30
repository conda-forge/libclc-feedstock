#!/bin/bash
set -ex

if [[ "${CONDA_BUILD_CROSS_COMPILATION:-0}" == "1" ]]; then
  TOOLS_PREFIX=${BUILD_PREFIX}
else
  TOOLS_PREFIX=${PREFIX}
fi

LIBCLC_TARGETS=(
  amdgcn-amd-amdhsa-llvm
  nvptx64-nvidia-cuda
  spirv32-unknown-unknown
  spirv64-unknown-unknown
  spirv64-unknown-vulkan
)

for target in "${LIBCLC_TARGETS[@]}"; do
  mkdir -p build-${target}
  pushd build-${target}

  cmake \
    ${CMAKE_ARGS} \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_MODULE_PATH=${PREFIX}/lib/cmake/llvm \
    -DCMAKE_FIND_ROOT_PATH_MODE_INCLUDE=BOTH \
    -DLLVM_DEFAULT_TARGET_TRIPLE=${target} \
    -DCMAKE_CLC_COMPILER=${TOOLS_PREFIX}/bin/clang \
    -DCMAKE_AR=${TOOLS_PREFIX}/bin/llvm-ar \
    -DCMAKE_RANLIB=${TOOLS_PREFIX}/bin/llvm-ranlib \
    -DLLVM_TOOL_llvm-link=${TOOLS_PREFIX}/bin/llvm-link \
    -DLLVM_TOOL_opt=${TOOLS_PREFIX}/bin/opt \
    -DLLVM_SPIRV=${TOOLS_PREFIX}/bin/llvm-spirv \
    ../libclc

  make -j${CPU_COUNT}
  make install
  popd
done
