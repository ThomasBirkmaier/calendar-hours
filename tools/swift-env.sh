# shellcheck shell=bash
# Makes the pinned Swift toolchain usable for SwiftLint. Sourced after lib.sh, never run.

# On Linux, SwiftLint finds SourceKit only when told where the toolchain keeps it.
if [[ "${SYSTEM:?lib.sh is not loaded}" == Linux ]]; then
  swift="$(command -v swift)"
  swift="$(readlink -f "${swift}")"
  export LINUX_SOURCEKIT_LIB_PATH="${swift%/bin/*}/lib"
fi
