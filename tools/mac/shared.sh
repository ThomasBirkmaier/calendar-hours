# shellcheck shell=bash
# What the parts of tools/mac.sh have in common. Sourced after lib.sh, never run.
set -euo pipefail
: "${TOOLS_DIR:?lib.sh is not loaded}"

OUT=App/.build/mac
SOURCE="${OUT}/source"
PRODUCTS="${OUT}/build/Build/Products"
APP="${PRODUCTS}/Debug/Calendar Hours.app"
PICTURES="${OUT}/pictures"
LIMIT="${TOOLS_DIR}/mac/limit.sh"
# The name of the app, of its process and of its window as long as it shows no figures.
NAME="Calendar Hours"
export OUT SOURCE PRODUCTS APP PICTURES LIMIT NAME

# All pictures of a run have less bytes than this. As text in the log, they take a third more.
ROOM=7000000

# Prints a picture into the log, as nothing else that this run makes is kept. Its text stands
# between `picture-begin <name> <bytes> <check sum>` and `picture-end <name>`.
# Usage: print_picture <file in the folder of the pictures>
print_picture() {
  local name bytes sum all
  name="$(basename "$1")"
  bytes="$(wc -c <"$1" | tr -d ' ')"
  all="$(cat "${PICTURES}"/*.jpg | wc -c | tr -d ' ')"
  if ((all > ROOM)); then
    rm "$1"
    printf 'no room in the log for %s with %s bytes\n' "${name}" "${bytes}"
    return
  fi
  sum="$(cksum <"$1" | cut -d ' ' -f 1)"
  printf 'picture-begin %s %s %s\n' "${name}" "${bytes}" "${sum}"
  base64 <"$1" | tr -d '\n' | fold -w 2000
  printf '\npicture-end %s\n' "${name}"
}

# Makes a small JPEG of a picture that the system has taken, and prints it. Should that fail, the
# picture itself is better than none.
# Usage: show_picture <name> <file>
show_picture() {
  local side smaller=()
  mkdir -p "${PICTURES}"
  side="$(sips -g pixelWidth -g pixelHeight "$2" |
    awk '/pixel/ && $2 > most { most = $2 } END { print most + 0 }' || true)"
  # sips would also make a small picture larger.
  if ((side > 2000)); then smaller=(-Z 2000); fi
  sips -s format jpeg -s formatOptions 75 ${smaller[@]+"${smaller[@]}"} "$2" \
    --out "${PICTURES}/$1.jpg" >/dev/null || cp "$2" "${PICTURES}/$1.jpg"
  print_picture "${PICTURES}/$1.jpg"
}
