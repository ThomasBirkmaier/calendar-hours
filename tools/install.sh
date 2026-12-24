#!/usr/bin/env bash
# Installs the pinned tools of the gate into .tools/. Safe to run again: an installed pin is kept.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/lib.sh"

STORE="$(dirname "${TOOLS_BIN}")"
MACHINE="$(uname -m)"

sha256() {
  if [[ "${SYSTEM}" == Darwin ]]; then shasum -a 256 "$1"; else sha256sum "$1"; fi | cut -d' ' -f1
}

# Unpacks an archive into a folder, whatever its format.
unpack() {
  case "$1" in
    *.zip) unzip -q "$1" -d "$2" ;;
    *) tar -xf "$1" -C "$2" ;;
  esac
}

# Prints the path of the program of a tool inside its unpacked folder.
program() {
  local name="$1" folder="$2"
  case "${name}" in
    node) printf '%s' "${folder}"/node-*/bin/node ;;
    reqseq) printf '%s' "${folder}/package/dist/bin.js" ;;
    shellcheck) printf '%s' "${folder}"/shellcheck-*/shellcheck ;;
    *) printf '%s' "${folder}/${name}" ;;
  esac
}

install_pin() {
  local name="$1" checksum="$2" url="$3"
  local folder="${STORE}/${checksum}" download archive found target
  if [[ ! -d "${folder}" ]]; then
    download="$(mktemp -d)"
    archive="${download}/${url##*/}"
    curl --fail --silent --show-error --location --retry 3 --output "${archive}" "${url}"
    found="$(sha256 "${archive}")"
    [[ "${found}" == "${checksum}" ]] || fail "${name}: expected ${checksum}, got ${found}"
    mkdir -p "${folder}.new"
    unpack "${archive}" "${folder}.new"
    mv "${folder}.new" "${folder}"
  fi
  target="$(program "${name}" "${folder}")"
  chmod +x "${target}"
  ln -sf "${target}" "${TOOLS_BIN}/${name}"
}

mkdir -p "${TOOLS_BIN}"
pins="$(grep -v '^#' "${TOOLS_DIR}/pins.txt")"
while read -r name version platform checksum url; do
  case "${platform}" in
    any | "${SYSTEM}-${MACHINE}") ;;
    *) continue ;;
  esac
  printf '%s %s\n' "${name}" "${version}"
  install_pin "${name}" "${checksum}" "${url}"
done <<<"${pins}"

git config core.hooksPath .githooks
