# shellcheck shell=bash
# Says which Swift packages there are and what is asked of them. Sourced after lib.sh, never run.
set -euo pipefail

# These packages need Apple frameworks, so only a Mac builds them. Spaces separate the names.
export APPLE_ONLY="HoursDevice HoursUI"
# The tests of these packages run every line of their sources.
export FULLY_COVERED="HoursCore HoursScreen"
# The tests of these packages share the main actor. All at once, each of them would wait for the
# others while the time that it may take runs out.
export ONE_BY_ONE="HoursUI"

# Prints the manifests on disk whose name matches the pattern, one per line. It does not enter the
# hidden folders and DerivedData, where builds that run at the same time add and remove files.
manifests() {
  find . -name '.?*' -prune -o -name DerivedData -prune -o -name "$1" -print |
    sed 's|^\./||' | sort
}

# Prints the folder of every package, one per line.
package_folders() {
  local manifest
  manifests Package.swift | while IFS= read -r manifest; do dirname "${manifest}"; done
}

# Prints the Swift files on disk in a folder of a package, one per line.
swift_files() {
  find "$1" -name '.?*' -prune -o -name '*.swift' -print
}

# Runs a function on the folder of every package that this system can build, and notes the others.
each_package() {
  local folders folder name skipped=""
  folders="$(package_folders)"
  for folder in ${folders}; do
    name="${folder##*/}"
    if [[ "${SYSTEM:?lib.sh is not loaded}" != Darwin && " ${APPLE_ONLY} " == *" ${name} "* ]]; then
      skipped="${skipped:+${skipped}, }${name}"
    else
      printf '%s\n' "${folder}"
      "$1" "${folder}"
    fi
  done
  if [[ -n "${skipped}" ]]; then printf 'note: skipped here: %s\n' "${skipped}"; fi
}
