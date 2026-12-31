# shellcheck shell=bash
# How tools/widget-home.sh tells what it finds. Sourced after lib.sh, never run.
set -euo pipefail
: "${TOOLS_DIR:?lib.sh is not loaded}"

# What is printed: the tests write here from inside of the iPhone, too.
OUT=/tmp/look-out
# What stays on the machine.
WORK=/tmp/look-work
PRODUCTS="${WORK}/build/Build/Products"
LIMIT="${TOOLS_DIR}/mac/limit.sh"
# The iPhone of the simulator, which the script looks for.
PHONE=""
# When the script has to be done, in seconds, before the job of 45 minutes is ended.
END=2560
export OUT WORK PRODUCTS LIMIT PHONE END
# All printed files have less bytes than this. As text in the log, they take a third more.
ROOM=4500000
used=0

step() { printf '=== %s (%s s)\n' "$*" "${SECONDS}"; }

# Prints files as text, each between two marks and only once, as long as there is room.
emit() {
  local file name bytes
  for file in "$@"; do
    name="${file##*/}"
    [[ -s "${file}" && ! -e "${WORK}/printed-${name}" ]] || continue
    bytes="$(wc -c <"${file}" | tr -d ' ')"
    if ((used + bytes > ROOM)); then
      printf 'no room for %s with %s bytes\n' "${name}" "${bytes}"
      continue
    fi
    used=$((used + bytes))
    touch "${WORK}/printed-${name}"
    printf 'file-begin %s %s\n' "${name}" "${bytes}"
    base64 <"${file}" | tr -d '\n' | fold -w 4000
    printf '\nfile-end %s\n' "${name}"
  done
}

# Prints texts, packed.
emit_texts() {
  local file
  for file in "$@"; do
    [[ -s "${file}" ]] || continue
    gzip -9 <"${file}" >"${WORK}/${file##*/}.gz"
    emit "${WORK}/${file##*/}.gz"
  done
}

# Keeps a picture of the screen as it is.
take_picture() {
  "${LIMIT}" 30 xcrun simctl io "${PHONE}" screenshot "${WORK}/$1.png" >/dev/null 2>&1 &&
    sips -s format jpeg -s formatOptions 60 -Z 956 "${WORK}/$1.png" \
      --out "${OUT}/$1.jpg" >/dev/null
}

# Tells what the tool for the intents has said, and in which bundles the one of the widget is.
tell_intents() {
  local folder found
  step "App Intents"
  grep -iE 'AppIntentsPackage|Metadata extraction|(warning|error|note): .*(intent|metadata)' \
    "${WORK}/build.log" | sed "s|${PWD}/||g" | cut -c 1-400 | sort | uniq -c | head -n 30
  find "${PRODUCTS}" -name Metadata.appintents | sort >"${WORK}/intents.txt"
  while IFS= read -r folder; do
    found=no
    if grep -rq ReadWeek "${folder}"; then found=yes; fi
    printf 'ReadWeek is in %s: %s\n' "${folder#"${PRODUCTS}/"}" "${found}"
    jq -c '[.actions[]? | {identifier, fullyQualifiedTypeName, openAppWhenRun, isDiscoverable}]' \
      "${folder}/extract.actionsdata" | cut -c 1-900
  done <"${WORK}/intents.txt"
  printf 'bundles with such a folder: %s\n' "$(grep -c . "${WORK}/intents.txt" || true)"
}

# Follows what the widget writes down, until somebody ends it.
watch_log() {
  xcrun simctl spawn "${PHONE}" log stream --style compact --predicate 'subsystem == "look"' \
    >"${OUT}/look.txt" 2>/dev/null
}

# Writes down every few seconds how much memory the widget and the app have, in kilobytes.
watch_memory() {
  local ids now
  while true; do
    ids="$(pgrep -f 'Widgets[.]appex/Widgets|Calendar Hours[.]app/Calendar Hours' | tr '\n' ',')"
    now="$(date +%s)"
    if [[ -n "${ids}" ]]; then
      ps -o pid= -o rss= -o etime= -o %cpu= -o command= -p "${ids%,}" | cut -c 1-300 |
        sed "s/^/${now} /"
    fi
    sleep 4
  done >"${OUT}/memory.txt" 2>/dev/null
}

# Tells the process of the widget and its memory, also the most that it has had.
tell_extension() {
  local id
  id="$(pgrep -f 'Widgets[.]appex/Widgets' | head -n 1)"
  step "the process of the widget is ${id:-gone}"
  [[ -n "${id}" ]] || return 0
  "${LIMIT}" 60 sudo footprint -p "${id}" 2>&1 | head -n 12
  "${LIMIT}" 60 sudo vmmap -summary "${id}" 2>&1 | grep 'Physical footprint'
}

# Cuts a film to the widget, makes it small enough and prints it. Its times stay as they are. It
# leaves the time that everything after it needs.
# Usage: cut_film <name> <bytes>
cut_film() {
  local x y width height quality left bytes=0 small="${WORK}/small-$1.mp4"
  if [[ ! -s "${WORK}/$1.mp4" || ! -s "${WORK}/$1.place" ]]; then
    printf 'there is no film %s\n' "$1"
    return
  fi
  tail -n 1 "${WORK}/$1.place" >"${WORK}/$1.last"
  read -r x y width height <"${WORK}/$1.last"
  for quality in 25 31 37; do
    left=$((END - SECONDS - 60))
    if ((left < 30)); then
      printf 'no time is left to cut %s\n' "$1"
      break
    fi
    # The screen has three pixels for each point.
    "${LIMIT}" "${left}" ffmpeg -hide_banner -loglevel error -nostdin -y \
      -i "${WORK}/$1.mp4" -an -vf \
      "crop=3*(${width}+20):3*(${height}+20):3*(${x}-10):3*(${y}-10),scale=560:-2:flags=area" \
      -fps_mode passthrough -enc_time_base demux -c:v libx264 -preset fast -crf "${quality}" \
      -pix_fmt yuv420p "${small}" || break
    mv "${small}" "${OUT}/$1.mp4"
    bytes="$(wc -c <"${OUT}/$1.mp4" | tr -d ' ')"
    if ((bytes < $2)); then break; fi
  done
  printf 'the film %s: %s bytes, cut to %s x %s at %s, %s\n' \
    "$1" "${bytes}" "${width}" "${height}" "${x}" "${y}"
  emit "${OUT}/$1.mp4"
}

# Tells what the system knows of the run: crashes, what the app and the widget share, where the
# icons lie, and what the parts that show widgets have written down during the first film.
tell_system() {
  local file group start end
  local icons="data/Library/SpringBoard/IconState.plist"
  step "crashes"
  for file in "${HOME}"/Library/Logs/DiagnosticReports/*.ips; do
    case "${file##*/}" in
      Widgets* | Calendar* | SpringBoard* | chronod* | linkd*)
        printf '%s\n' "${file##*/}"
        tail -n +2 "${file}" |
          jq -r '"\(.captureTime): \(.exception), \(.termination)"' | cut -c 1-600
        ;;
      *) ;;
    esac
  done
  step "what the app and the widget share"
  group="$(xcrun simctl get_app_container "${PHONE}" com.thomasbirkmaier.calendar-hours groups |
    cut -f 2 | head -n 1)"
  plutil -p "${group}"/Library/Preferences/group.*.plist | cut -c 1-200 | head -n 30
  plutil -convert xml1 -o "${OUT}/icons.txt" \
    "${HOME}/Library/Developer/CoreSimulator/Devices/${PHONE}/${icons}"
  [[ -s "${WORK}/testTaps.end" ]] || return 0
  start="$(<"${WORK}/testTaps.start")"
  end="$(<"${WORK}/testTaps.end")"
  "${LIMIT}" 100 xcrun simctl spawn "${PHONE}" log show --start "${start}" --end "${end}" --info \
    --style compact --predicate 'process == "chronod" OR process == "linkd" OR process == "Widgets"
      OR (process == "SpringBoard" AND (subsystem CONTAINS "chrono" OR subsystem CONTAINS "idget"
      OR subsystem CONTAINS "appintents"))' 2>/dev/null |
    cut -c 1-360 | tail -c 5000000 >"${OUT}/system.txt"
  step "the log of the system is there"
}

# Prints what is complete while the last test still runs.
print_first() {
  local file
  step "what the tests have done"
  cp "${OUT}/notes.txt" "${WORK}/first-notes.txt"
  cat "${WORK}/first-notes.txt"
  emit_texts "${WORK}/first-notes.txt"
  for file in "${OUT}"/{film,test}-*.txt; do
    if [[ "${file}" != *testChoiceEnds* ]]; then emit_texts "${file}"; fi
  done
  emit "${OUT}"/*-widget.jpg "${OUT}"/*-{now,back}.jpg
}

# Prints everything else, the most important first.
print_rest() {
  step "what the widget has done"
  sed -n 's/.*LOOK //p' "${OUT}/look.txt" | head -n 400
  step "its memory and that of the app, in kilobytes"
  awk '{ key = (/[.]appex/ ? "widget " : "app ") $2
      if (!(key in first)) first[key] = $1
      last[key] = $1
      if ($3 > most[key]) most[key] = $3 }
    END { for (key in first) print key ":", most[key], "from", first[key], "to", last[key] }' \
    "${OUT}/memory.txt"
  emit_texts "${OUT}"/{notes,look,memory,film-testChoiceEnds,test-testChoiceEnds}.txt
  emit "${OUT}"/{choice*,opened,neighbours}.jpg
  emit_texts "${OUT}"/tree-*.txt "${OUT}/icons.txt"
  emit "${OUT}"/after-*.jpg "${OUT}"/add*.jpg "${OUT}"/*.jpg
  emit_texts "${OUT}/system.txt"
}
