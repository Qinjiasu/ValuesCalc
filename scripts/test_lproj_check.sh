#!/usr/bin/env bash
# Test harness: pull the localisation-check block out of release_all.sh and run
# it against fake repo/bundle layouts. Proves the check still catches a missing
# Localizable.strings and now accepts InfoPlist.strings-only repos (BillPulse).
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

SRC=scripts/release_all.sh
BLOCK=/tmp/lproj_block.sh
awk '/A repo that ships localised resources/{f=1} f{print} f&&/^  rm -rf "\$unzip_dir"$/{c++; if(c==1 && done!=1){exit}}' "$SRC" > "$BLOCK"
echo "--- extracted block ($(wc -l < "$BLOCK") lines) ---"
head -3 "$BLOCK"; echo "..."; tail -2 "$BLOCK"

run_case() {  # $1 label, $2 expectation(pass|fail), $3 repo layout, $4 bundle layout
  local label="$1" expect="$2" repolay="$3" bundlelay="$4"
  local base=/tmp/lpt_case; rm -rf "$base"; mkdir -p "$base/repo/Resources" "$base/unzip/Payload/BillPulse.app"
  # build fake repo lprojs
  IFS=';' read -r -a items <<< "$repolay"
  for it in "${items[@]}"; do [ -n "$it" ] || continue; mkdir -p "$base/repo/Resources/$(dirname "$it")"; : > "$base/repo/Resources/$it"; done
  IFS=';' read -r -a items <<< "$bundlelay"
  for it in "${items[@]}"; do [ -n "$it" ] || continue; mkdir -p "$base/unzip/Payload/BillPulse.app/$(dirname "$it")"; : > "$base/unzip/Payload/BillPulse.app/$it"; done

  (
    check_lproj() {
      name=BillPulse
      repo_dir="$base/repo"
      unzip_dir="$base/unzip"
      log() { printf '    %s\n' "$*"; }
      # shellcheck disable=SC1090
      source "$BLOCK"
    }
    check_lproj
  ) >/tmp/lpt_out 2>&1
  local rc=$?
  local got=pass; [ $rc -ne 0 ] && got=fail
  if [ "$got" = "$expect" ]; then echo "PASS  [$label] -> $got"; else echo "FAIL  [$label] -> $got (wanted $expect)"; sed 's/^/      /' /tmp/lpt_out; fi
}

run_case "BillPulse: zh+en InfoPlist.strings present" pass \
  "zh-Hans.lproj/InfoPlist.strings;en.lproj/InfoPlist.strings" \
  "zh-Hans.lproj/InfoPlist.strings;en.lproj/InfoPlist.strings"
run_case "BillPulse: zh InfoPlist.strings lost" fail \
  "zh-Hans.lproj/InfoPlist.strings;en.lproj/InfoPlist.strings" \
  "en.lproj/InfoPlist.strings"
run_case "SlimClip: Localizable.strings lost" fail \
  "zh-Hans.lproj/Localizable.strings;zh-Hans.lproj/InfoPlist.strings" \
  "zh-Hans.lproj/InfoPlist.strings"
run_case "SlimClip: all present" pass \
  "zh-Hans.lproj/Localizable.strings;zh-Hans.lproj/InfoPlist.strings" \
  "zh-Hans.lproj/Localizable.strings;zh-Hans.lproj/InfoPlist.strings"
run_case "SnapBox: no lproj in repo at all" pass "" ""
