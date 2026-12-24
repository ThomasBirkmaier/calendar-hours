#!/usr/bin/env bash
# Runs a command on this repository inside a container image, as the current user.
# Usage: tools/in-container.sh <image> <command …>
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/lib.sh"

image="$1"
shift
user="$(id -u)"
group="$(id -g)"
exec docker run --rm --init --user "${user}:${group}" --env HOME=/tmp \
  --volume "${CHECK_ROOT}:${CHECK_ROOT}" --workdir "${CHECK_ROOT}" "${image}" "$@"
