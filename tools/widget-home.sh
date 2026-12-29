#!/usr/bin/env bash
# Puts the large widget on the Home Screen of an iPhone of the simulator, taps it, films it and
# prints everything that it finds, for one run on a Mac of GitHub. Never goes to main.
# shellcheck source=tools/lib.sh
source "$(dirname "$0")/lib.sh"
# shellcheck source=tools/widget-home/report.sh
source "${TOOLS_DIR}/widget-home/report.sh"
# Whatever fails, the next step still tells something.
set +e

[[ "${SYSTEM}" == Darwin && "${RUNNER_ENVIRONMENT:-}" == github-hosted ]] ||
  fail "this runs only on a Mac of GitHub"
DEVELOPER_DIR="/Applications/Xcode_$(<.xcode-version).app/Contents/Developer"
export DEVELOPER_DIR HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1 HOMEBREW_NO_ASK=1

# How many seconds the script needs after the tests, before its END.
AFTER=300
# Until when the app has to be built.
BUILT=1300
# The longest test, which waits until the choice of a week ends by itself.
CHOICE=520
# Whether this run only films the changes in slow motion.
ONLY_SLOW=false
status=0
failed=""

# Prints the identifier of an iPhone with the newest system, which stands last in the list.
find_phone() {
  xcrun simctl list devices available | sed -nE "s/^ *$1 \\(([0-9A-F-]+)\\).*/\\1/p" | tail -n 1
}

start_phone() {
  "${LIMIT}" 1200 xcrun simctl bootstatus "${PHONE}" -b >"${WORK}/boot.log" 2>&1
  printf 'the start of the iPhone ended with %s after %s s\n' "$?" "${SECONDS}" \
    >"${WORK}/boot.end"
}

install_ffmpeg() {
  command -v ffmpeg || "${LIMIT}" 900 brew install ffmpeg
}

# After an error, it goes on with what does not need the file, so that one run tells as much as
# possible.
build() {
  "${LIMIT}" "$((BUILT - SECONDS))" xcodebuild build-for-testing \
    -project App/CalendarHours.xcodeproj -scheme CalendarHours -configuration Debug \
    -destination "platform=iOS Simulator,id=${PHONE}" \
    -derivedDataPath "${WORK}/build" -onlyUsePackageVersionsFromResolvedFile \
    -IDEBuildingContinueBuildingAfterErrors=YES COMPILER_INDEX_STORE_ENABLE=NO \
    >"${WORK}/build.log" 2>&1
}

# Gives the iPhone the app and keeps an introduction of its keyboard away.
prepare_phone() {
  local domain app="${PRODUCTS}/Debug-iphonesimulator/Calendar Hours.app"
  "${LIMIT}" 180 xcrun simctl install "${PHONE}" "${app}"
  xcrun simctl ui "${PHONE}" appearance light
  for domain in com.apple.Preferences com.apple.keyboard.preferences; do
    xcrun simctl spawn "${PHONE}" defaults write "${domain}" \
      DidShowContinuousPathIntroduction -bool true
  done
}

# Films the screen. The lines of the recorder get the milliseconds since 1970, and one of them says
# when the film starts.
start_film() {
  date '+%Y-%m-%d %H:%M:%S' >"${WORK}/$1.start"
  # Only a job with a group of its own hears the interrupt that ends the film.
  set -m
  xcrun simctl io "${PHONE}" recordVideo --codec h264 --force "${WORK}/$1.mp4" 2>&1 |
    perl -MTime::HiRes=time -ne 'BEGIN { $| = 1 } printf "%.0f %s", 1000 * time, $_' \
      >"${OUT}/film-$1.txt" &
  set +m
  sleep 3
}

stop_film() {
  local film="recordVideo.*/$1[.]mp4"
  date '+%Y-%m-%d %H:%M:%S' >"${WORK}/$1.end"
  pkill -INT -f "${film}"
  for _ in {1..40}; do
    pgrep -f "${film}" >/dev/null || return 0
    sleep 1
  done
  printf 'the film %s does not end\n' "$1"
  pkill -KILL -f "${film}"
}

# Runs one test, as far as there is time for it, and keeps in `status` how it ended.
# Usage: run_test <name> <seconds>
run_test() {
  local log="${OUT}/test-$1.txt" seconds="$2" left=$((END - AFTER - SECONDS))
  if ((left < seconds)); then seconds="${left}"; fi
  if ((seconds < 90)); then
    printf '=== no time for %s\n' "$1"
    failed+=" $1(no time)"
    status=1
    return
  fi
  "${LIMIT}" "${seconds}" xcodebuild test-without-building -xctestrun "${tests[0]}" \
    -destination "platform=iOS Simulator,id=${PHONE}" -parallel-testing-enabled NO \
    -resultBundlePath "${WORK}/$1-${SECONDS}.xcresult" -collect-test-diagnostics never \
    -only-testing:"CalendarHoursUITests/WidgetLookTests/$1" >"${log}" 2>&1
  status="$?"
  printf '=== %s ended with %s after %s s\n' "$1" "${status}" "${SECONDS}"
  grep -E 'error: |^Test Case .* (passed|failed)|^stopped, ' "${log}" |
    sed "s|${PWD}/||g" | cut -c 1-900 | head -n 40
  cp "${OUT}/place.txt" "${WORK}/$1.place" 2>/dev/null
  if [[ "${status}" -ne 0 ]]; then
    failed+=" $1"
    take_picture "after-$1"
  fi
}

film_test() {
  start_film "$1"
  run_test "$1" "$2"
  stop_film "$1"
}

# Lets the iPhone move everything slowly, or not, as the menu of the Simulator does.
move_slowly() {
  local name=com.apple.UIKit.SimulatorSlowMotionAnimationState
  xcrun simctl spawn "${PHONE}" notifyutil -s "${name}" "$1" -p "${name}" -g "${name}"
}

film_slowly() {
  move_slowly 1
  film_test "$1" 240
  move_slowly 0
}

run_tests() {
  run_test testAdd 540
  # The first one also meets whatever a new iPhone shows only once.
  if [[ "${status}" -ne 0 ]]; then
    failed=""
    run_test testAdd 540
  fi
  if [[ ! -f "${OUT}/place.txt" ]]; then
    printf '=== there is no widget, so the other tests would find nothing\n'
    return
  fi
  tell_extension
  run_test testLight 300
  if [[ "${ONLY_SLOW}" == true ]]; then
    film_slowly testSlow
    run_test testClear 300
    film_slowly testSlowClear
    return
  fi
  film_test testTaps 420
  tell_extension
  film_test testQuickTaps 300
  film_test testWithoutApp 300
  xcrun simctl ui "${PHONE}" appearance dark
  sleep 3
  run_test testDark 240
  xcrun simctl ui "${PHONE}" appearance light
  run_test testClear 300
  run_test testTinted 300
  run_test testNeighbours 360
}

mkdir -p "${OUT}" "${WORK}"
chmod 777 "${OUT}"
step "the machine"
sysctl hw.ncpu hw.memsize
xcodebuild -version
PHONE="$(find_phone 'iPhone 18 Pro Max')"
[[ -n "${PHONE}" ]] || PHONE="$(find_phone 'iPhone [0-9]+ Pro Max')"
[[ -n "${PHONE}" ]] || PHONE="$(find_phone 'iPhone [0-9]+')"
export PHONE
xcrun simctl list devices --json | jq -r --arg phone "${PHONE}" \
  '.devices | to_entries[] | .key as $system | .value[] | select(.udid == $phone)
    | "\(.name) with \($system), \(.udid)"'
start_phone &
boot="$!"
install_ffmpeg >"${WORK}/ffmpeg.log" 2>&1 &
ffmpeg="$!"

step "the build"
build
code="$?"
# On such a machine, the tool that makes the icon crashes now and then. A second build does only
# what is missing.
if [[ "${code}" -ne 0 ]] && ((BUILT - SECONDS > 120)) &&
  ! grep -q '[.]swift:.* error: ' "${WORK}/build.log"; then
  tail -n 20 "${WORK}/build.log" | cut -c 1-400
  step "no error is in the code, so it is built once more"
  build
  code="$?"
fi
step "the build ended with ${code}"
grep -E -A 2 '(error|warning): ' "${WORK}/build.log" | sed "s|${PWD}/||g" | awk '!seen[$0]++' |
  cut -c 1-400 | head -n 90
if [[ "${code}" -ne 0 ]]; then
  tail -n 30 "${WORK}/build.log" | cut -c 1-400
  exit 1
fi
tell_intents
tests=("${PRODUCTS}"/*.xctestrun)

step "the iPhone"
wait "${boot}"
cat "${WORK}/boot.end"
prepare_phone
watch_log &
watchers=("$!")
watch_memory &
watchers+=("$!")

step "the tests"
run_tests

# While the last test waits for five minutes, the films are cut and printed. What costs no time
# goes first, so that it is there whatever happens to the films.
choice=""
if [[ "${ONLY_SLOW}" == false && -f "${OUT}/place.txt" ]] && ((END - SECONDS > CHOICE + 60)); then
  AFTER=60
  film_test testChoiceEnds "${CHOICE}" >"${WORK}/choice.txt" 2>&1 &
  choice="$!"
fi
print_first
wait "${ffmpeg}"
tail -n 3 "${WORK}/ffmpeg.log"
cut_film testSlow 1800000
cut_film testSlowClear 1500000
cut_film testTaps 1100000
cut_film testQuickTaps 450000
cut_film testWithoutApp 450000
tell_system
if [[ -n "${choice}" ]]; then
  step "the end of a choice"
  wait "${choice}"
  cat "${WORK}/choice.txt"
  cut_film testChoiceEnds 250000
  grep -q '=== testChoiceEnds ended with 0 ' "${WORK}/choice.txt" || failed+=" testChoiceEnds"
fi
kill "${watchers[@]}"
print_rest
step "the end; not passed:${failed:- none}"
[[ -z "${failed}" ]]
