#!/usr/bin/env bash
# Build, sign and upload the iOS apps to App Store Connect / TestFlight.
# Apps: ValuesCalc (this repo), SlimClip, SnapBox, DropLedger, BillPulse, QuakeAid,
#       SimKeep, MustDo, EpochSeal, ParcelGate, TapeNFT, GlobeLive, GlobeLiveCN, HerCare,
#       ShotCraft, DocLite, ShiftPay, ClassKeep, BossCast, DayBell, BEMPulse, JinWu, ShuHai.
# Requires: SIGNING_KEY secret (passphrase of scripts/signing_bundle.tar.gz.enc).
# Optional: scripts/APPS.txt (or APPS env) with a comma list to build a subset,
#           BUILD_NUMBER to override the build number.
set -uo pipefail

log()  { printf '%s\n' "$*"; }
die()  { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

SIGNING_KEY="$(printf '%s' "${SIGNING_KEY:-}" | tr -d '[:space:]')"
[ -n "$SIGNING_KEY" ] || die "SIGNING_KEY secret is not set"
export SIGNING_KEY

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="/tmp/apple-signing"
KEYCHAIN_PATH="/tmp/build.keychain-db"
KEYCHAIN_PASS="ci-temp-keychain-pass"
CLONE_BASE="/tmp/other-repos"

# --- Xcode: App Store Connect only accepts builds made with the iOS 26 SDK (Xcode 26+) ---
select_xcode() {
  local candidate
  for candidate in 26.3 26.2 26.1.1 26.1 26.0.1 26.0; do
    if [ -d "/Applications/Xcode_${candidate}.app" ]; then
      log "Selecting /Applications/Xcode_${candidate}.app"
      sudo xcode-select -s "/Applications/Xcode_${candidate}.app/Contents/Developer" && return 0
    fi
  done
  if /Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild -version 2>/dev/null | head -n1 | grep -q 'Xcode 26'; then
    log "Selecting /Applications/Xcode.app (already 26.x)"
    sudo xcode-select -s /Applications/Xcode.app/Contents/Developer && return 0
  fi
  log "WARNING: no Xcode 26 found on this runner"
  return 1
}
select_xcode || true

# Unique, always increasing build number: run 42 attempt 1 -> 421, attempt 2 -> 422
if [ -z "${BUILD_NUMBER:-}" ]; then
  # One-off: ShotCraft ships as build 441 (run 44 was consumed by a housekeeping push).
  _ap="$(tr -d '[:space:]' < "$ROOT_DIR/scripts/APPS.txt" 2>/dev/null || true)"
  case "${APPS:-$_ap}" in
    ShotCraft) BUILD_NUMBER="441" ;;
    DocLite)   BUILD_NUMBER="451" ;;
    ShiftPay)  BUILD_NUMBER="461" ;;
    ClassKeep) BUILD_NUMBER="472" ;;
    BossCast)  BUILD_NUMBER="481" ;;
    DayBell)   BUILD_NUMBER="491" ;;
    BEMPulse)  BUILD_NUMBER="506" ;;
    JinWu)     BUILD_NUMBER="513" ;;
    ShuHai)    BUILD_NUMBER="514" ;;
  esac
fi
if [ -z "${BUILD_NUMBER:-}" ]; then
  BUILD_NUMBER="$(( ${GITHUB_RUN_NUMBER:-1} * 10 + ${GITHUB_RUN_ATTEMPT:-1} ))"
fi

log "== Toolchain in use =="
xcodebuild -version || die "xcodebuild not available"
xcrun --sdk iphoneos --show-sdk-version || true
xcodebuild -version | head -n1 | grep -q 'Xcode 26' || \
  log "WARNING: not on Xcode 26 — App Store Connect will reject the upload (needs the iOS 26 SDK)"
log "BUILD_NUMBER=$BUILD_NUMBER"

cleanup() {
  security delete-keychain "$KEYCHAIN_PATH" >/dev/null 2>&1 || true
  rm -rf "$WORK_DIR" ~/.appstoreconnect/private_keys/AuthKey_*.p8
}
trap cleanup EXIT

rm -rf "$WORK_DIR"; mkdir -p "$WORK_DIR"
openssl enc -d -aes-256-cbc -pbkdf2 -iter 100000 -md sha256 \
  -in "$ROOT_DIR/scripts/signing_bundle.tar.gz.enc" \
  -pass "env:SIGNING_KEY" | tar -xz -C "$WORK_DIR" \
  || die "Could not decrypt signing bundle (check SIGNING_KEY)"

TEAM_ID="$(tr -d '[:space:]' < "$WORK_DIR/team_id.txt")"
KEY_ID="$(tr -d '[:space:]' < "$WORK_DIR/key_id.txt")"
ISSUER_ID="$(tr -d '[:space:]' < "$WORK_DIR/issuer_id.txt")"
P12_PASS="$(cat "$WORK_DIR/p12_pass.txt")"
log "TEAM_ID=$TEAM_ID KEY_ID=$KEY_ID"

# --- temporary keychain with the distribution certificate ---
security create-keychain -p "$KEYCHAIN_PASS" "$KEYCHAIN_PATH"
security set-keychain-settings -lut 21600 "$KEYCHAIN_PATH"
security unlock-keychain -p "$KEYCHAIN_PASS" "$KEYCHAIN_PATH"
security import "$WORK_DIR/dist.p12" -P "$P12_PASS" -A -t cert -f pkcs12 -k "$KEYCHAIN_PATH"
security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$KEYCHAIN_PASS" "$KEYCHAIN_PATH" >/dev/null
security list-keychains -d user -s "$KEYCHAIN_PATH" login.keychain-db

# --- provisioning profiles ---
mkdir -p "$HOME/Library/MobileDevice/Provisioning Profiles"
for prof in "$WORK_DIR"/profiles/*.mobileprovision; do
  uuid=$(security cms -D -i "$prof" | plutil -extract UUID raw -)
  cp "$prof" "$HOME/Library/MobileDevice/Provisioning Profiles/${uuid}.mobileprovision"
  log "Installed profile $(basename "$prof") -> ${uuid}.mobileprovision"
done

# --- App Store Connect API key for altool ---
mkdir -p "$HOME/.appstoreconnect/private_keys"
cp "$WORK_DIR/AuthKey_${KEY_ID}.p8" "$HOME/.appstoreconnect/private_keys/AuthKey_${KEY_ID}.p8"

# --- tooling ---
if ! command -v xcodegen >/dev/null 2>&1; then
  log "Installing xcodegen..."
  brew install xcodegen >/dev/null 2>&1 || die "brew install xcodegen failed"
fi
xcodegen --version

bundle_id_for() {
  case "$1" in
    ValuesCalc) echo "com.qgg.valuescalc" ;;
    SlimClip)   echo "com.qgg.slimclip" ;;
    SnapBox)    echo "com.qgg.snapbox" ;;
    DropLedger) echo "com.qgg.dropledger" ;;
    BillPulse)  echo "com.qgg.billpulse" ;;
    QuakeAid)   echo "com.qgg.quakeaid" ;;
    SimKeep)    echo "com.qgg.simkeep" ;;
    MustDo)     echo "com.qgg.mustdo" ;;
    EpochSeal)  echo "com.qgg.epochseal" ;;
    ParcelGate) echo "com.qgg.parcelgate" ;;
    TapeNFT)    echo "com.qgg.tapenft" ;;
    GlobeLive)  echo "com.qgg.globelive" ;;
    GlobeLiveCN) echo "com.qgg.globelivecn" ;;
    HerCare)    echo "com.qgg.hercare" ;;
    ShotCraft)  echo "com.qgg.shotcraft" ;;
    DocLite)    echo "com.qgg.doclite" ;;
    ShiftPay)   echo "com.qgg.shiftpay" ;;
    ClassKeep)  echo "com.qgg.classkeep" ;;
    BossCast)   echo "com.qgg.bosscast" ;;
    DayBell)    echo "com.qgg.daybell" ;;
    BEMPulse)   echo "com.qgg.bempulse" ;;
    JinWu)      echo "com.qgg.jinwu" ;;
    ShuHai)     echo "com.qgg.shuhai" ;;
  esac
}

# Name of the App Store provisioning profile as it was created in the developer
# portal; Xcode matches PROVISIONING_PROFILE_SPECIFIER against it exactly.
profile_name_for() {
  case "$1" in
    TapeNFT) echo "TapeNFT_AppStore" ;;
    GlobeLive) echo "GlobeLive AppStore" ;;
    GlobeLiveCN) echo "GlobeLiveCN AppStore" ;;
    HerCare)    echo "HerCare AppStore" ;;
    ClassKeep)  echo "ClassKeep AppStore" ;;
    BossCast)   echo "BossCast AppStore" ;;
    DayBell)    echo "DayBell AppStore" ;;
    BEMPulse)   echo "BEMPulse AppStore" ;;
    JinWu)      echo "JinWu AppStore" ;;
    ShuHai)     echo "ShuHai AppStore" ;;
    *)       echo "$1 AppStore" ;;
  esac
}

# Multi-target apps (main app + embedded extension) need one provisioning profile
# per bundle id. The main bundle id maps to profile_name_for; extra bundles are
# listed here as "bundleId=ProfileName,...".
extra_profiles_for() {
  case "$1" in
    BEMPulse) echo "com.qgg.bempulse.widget=BEMPulseWidget AppStore" ;;
    JinWu) echo "com.qgg.jinwu.widget=JinWuWidget AppStore" ;;
  esac
}

# Patch the generated Xcode project so every target carries its own provisioning
# profile. Command-line build settings override ALL targets, so multi-target apps
# cannot use the single global PROVISIONING_PROFILE_SPECIFIER override.
patch_multi_target_profiles() {
  local pbxproj="$1" mapping="$2"
  python3 - "$pbxproj" "$mapping" <<'PY'
import re, sys

path, mapping = sys.argv[1], sys.argv[2]
pairs = [tuple(item.split('=', 1)) for item in mapping.split(',') if '=' in item]
with open(path, 'r', encoding='utf-8') as f:
    text = f.read()

block_re = re.compile(r'buildSettings = \{[^}]*\};')
problems = []


def patch_block(match):
    block = match.group(0)
    for bundle_id, profile in pairs:
        bid_re = re.compile(r'PRODUCT_BUNDLE_IDENTIFIER = "?%s"?;' % re.escape(bundle_id))
        bid_match = bid_re.search(block)
        if not bid_match:
            continue
        line = 'PROVISIONING_PROFILE_SPECIFIER = "%s";' % profile
        if 'PROVISIONING_PROFILE_SPECIFIER = ' in block:
            block = re.sub(r'PROVISIONING_PROFILE_SPECIFIER = [^;]*;', line, block, count=1)
        else:
            block = block.replace(bid_match.group(0), bid_match.group(0) + '\n\t\t\t\t' + line, 1)
    return block


new_text = block_re.sub(patch_block, text)
for bundle_id, profile in pairs:
    bid_re = re.compile(r'PRODUCT_BUNDLE_IDENTIFIER = "?%s"?;' % re.escape(bundle_id))
    want = 'PROVISIONING_PROFILE_SPECIFIER = "%s";' % profile
    found = 0
    for m in block_re.finditer(new_text):
        block = m.group(0)
        if bid_re.search(block):
            found += 1
            if want not in block:
                problems.append('%s missing profile in one build configuration' % bundle_id)
    if found == 0:
        problems.append('no build configuration found for %s' % bundle_id)
    print('patched %s -> %s (%d build configurations)' % (bundle_id, profile, found))

if problems:
    print('ERROR: ' + '; '.join(problems), file=sys.stderr)
    sys.exit(1)
with open(path, 'w', encoding='utf-8') as f:
    f.write(new_text)
PY
}

# Distribution-only entitlement adjustments done in the CI checkout (never committed).
prepare_multi_target_distribution() {
  local name="$1" repo_dir="$2"
  case "$name" in
    BEMPulse)
      # The IOS_APP_STORE profile carries aps-environment=production; the repo keeps
      # "development" for local debug runs, so flip it in the CI checkout only.
      local ent="$repo_dir/BEMPulse/BEMPulse.entitlements"
      if [ -f "$ent" ] && grep -q '<string>development</string>' "$ent"; then
        sed -i '' 's|<string>development</string>|<string>production</string>|' "$ent"
        log "BEMPulse: switched aps-environment to production for App Store signing"
      fi
      ;;
    JinWu)
      # Same as BEMPulse: the IOS_APP_STORE profile carries aps-environment=production.
      local ent="$repo_dir/JinWu/JinWu.entitlements"
      if [ -f "$ent" ] && grep -q '<string>development</string>' "$ent"; then
        sed -i '' 's|<string>development</string>|<string>production</string>|' "$ent"
        log "JinWu: switched aps-environment to production for App Store signing"
      fi
      ;;
  esac
}

# GitHub repository that holds an app's sources. Mostly the app name itself;
# ParcelGate's repo is Qinjiasu/ParcelGat (no trailing "e"), cloned into a
# directory named after the app so the scheme/archive steps stay "ParcelGate".
repo_slug_for() {
  case "$1" in
    ParcelGate) echo "ParcelGat" ;;
    BEMPulse)   echo "bem-pulse" ;;
    JinWu)      echo "jin-wu" ;;
    ShuHai)     echo "shu-hai" ;;
    *)          echo "$1" ;;
  esac
}

repo_for() {
  case "$1" in
    ValuesCalc) echo "$ROOT_DIR" ;;
    *)          echo "$CLONE_BASE/$1" ;;
  esac
}

upload_ipa() {
  local name="$1" ipa="$2" attempt out
  out="/tmp/altool-${name}.log"
  for attempt in 1 2 3; do
    log "Uploading $name (attempt $attempt/3)..."
    xcrun altool --upload-app --type ios -f "$ipa" \
      --apiKey "$KEY_ID" --apiIssuer "$ISSUER_ID" 2>&1 | tee "$out"
    # altool can exit 0 while still reporting a delivery error, so read its output
    if grep -q 'UPLOAD SUCCEEDED' "$out" && ! grep -qE 'Failed to upload archive|ERROR: \[ContentDelivery' "$out"; then
      return 0
    fi
    if grep -qE 'already been used|bundle version must be higher' "$out"; then
      log "UPLOAD REJECTED for $name: this build number already exists in App Store Connect"
      return 1
    fi
    [ "$attempt" -lt 3 ] && sleep $((attempt * 20))
  done
  return 1
}

run_archive() {
  if [ -n "${ARCHIVE_PROFILE_SPECIFIER:-}" ]; then
    xcodebuild archive "$@" PROVISIONING_PROFILE_SPECIFIER="$ARCHIVE_PROFILE_SPECIFIER"
  else
    xcodebuild archive "$@"
  fi
}

build_and_upload() {
  local name="$1" repo_dir bundle_id profile_name extra_profiles
  bundle_id="$(bundle_id_for "$name")"
  profile_name="$(profile_name_for "$name")"
  extra_profiles="$(extra_profiles_for "$name")"
  repo_dir="$(repo_for "$name")"

  log "=========================================="
  log "Building & Uploading: $name ($bundle_id)"
  log "=========================================="
  cd "$repo_dir" || return 1

  xcodegen generate || { log "xcodegen failed for $name"; return 1; }

  if [ -n "$extra_profiles" ]; then
    prepare_multi_target_distribution "$name" "$repo_dir" || return 1
    patch_multi_target_profiles "${name}.xcodeproj/project.pbxproj" "${bundle_id}=${profile_name},${extra_profiles}" \
      || { log "PROFILE PATCH FAILED for $name"; return 1; }
  fi

  log "--- resolved build settings for $name ---"
  xcodebuild -project "${name}.xcodeproj" -scheme "$name" -configuration Release -showBuildSettings 2>/dev/null \
    | grep -E ' (MARKETING_VERSION|CURRENT_PROJECT_VERSION|INFOPLIST_FILE|PRODUCT_BUNDLE_IDENTIFIER) = ' || true

  local archive_path="/tmp/build-${name}.xcarchive"
  local export_dir="/tmp/export-${name}"
  local export_plist="/tmp/ExportOptions-${name}.plist"
  local ver_arg=""
  [ -n "${MARKETING_VERSION_OVERRIDE:-}" ] && ver_arg="MARKETING_VERSION=${MARKETING_VERSION_OVERRIDE}"
  rm -rf "$archive_path" "$export_dir" "$export_plist"

  ARCHIVE_PROFILE_SPECIFIER=""
  [ -z "$extra_profiles" ] && ARCHIVE_PROFILE_SPECIFIER="$profile_name"
  run_archive \
    -project "${name}.xcodeproj" \
    -scheme "$name" \
    -destination "generic/platform=iOS" \
    -configuration Release \
    -archivePath "$archive_path" \
    CODE_SIGN_STYLE=Manual \
    DEVELOPMENT_TEAM="$TEAM_ID" \
    CODE_SIGN_IDENTITY="Apple Distribution" \
    OTHER_CODE_SIGN_FLAGS="--timestamp" \
    CURRENT_PROJECT_VERSION="$BUILD_NUMBER" \
    ${ver_arg:+"$ver_arg"} \
    || { log "ARCHIVE FAILED for $name"; return 1; }

  local extra_prov_entries="" extra_item key profile_val remaining
  remaining="$extra_profiles"
  while [ -n "$remaining" ]; do
    extra_item="${remaining%%,*}"
    if [ "$extra_item" = "$remaining" ]; then remaining=""; else remaining="${remaining#*,}"; fi
    [ -n "$extra_item" ] || continue
    key="${extra_item%%=*}"
    profile_val="${extra_item#*=}"
    extra_prov_entries="${extra_prov_entries}    <key>${key}</key>
    <string>${profile_val}</string>
"
  done

  cat > "$export_plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key>
  <string>app-store-connect</string>
  <key>signingStyle</key>
  <string>manual</string>
  <key>teamID</key>
  <string>${TEAM_ID}</string>
  <key>signingCertificate</key>
  <string>Apple Distribution</string>
  <key>provisioningProfiles</key>
  <dict>
    <key>${bundle_id}</key>
    <string>${profile_name}</string>
${extra_prov_entries}  </dict>
  <key>uploadSymbols</key>
  <true/>
  <key>stripSwiftSymbols</key>
  <true/>
</dict>
</plist>
EOF

  xcodebuild -exportArchive \
    -archivePath "$archive_path" \
    -exportOptionsPlist "$export_plist" \
    -exportPath "$export_dir" \
    || { log "EXPORT FAILED for $name"; return 1; }

  local ipa_path
  ipa_path="$(find "$export_dir" -maxdepth 2 -name '*.ipa' | head -n 1)"
  [ -n "$ipa_path" ] || { log "No .ipa produced for $name"; return 1; }
  log "Exported IPA: $ipa_path"

  log "--- version of the built app ---"
  local unzip_dir="/tmp/unzip-${name}"
  rm -rf "$unzip_dir"; mkdir -p "$unzip_dir"
  ( cd "$unzip_dir" && unzip -q "$ipa_path" )
  plutil -p "$unzip_dir/Payload/${name}.app/Info.plist" 2>/dev/null \
    | grep -E 'CFBundleShortVersionString|CFBundleVersion|CFBundleIdentifier' || true

  # A repo that ships localised resources must end up with them in the bundle,
  # otherwise the app silently falls back to base-language strings only.
  # Check every .strings the repo ships under Resources/<lang>.lproj, whatever it is called:
  # SlimClip has Localizable.strings, the other apps only localise InfoPlist.strings.
  log "--- localisations in the built app ---"
  ( cd "$unzip_dir/Payload/${name}.app" && ls -1d *.lproj 2>/dev/null ) || log "(no .lproj folders in the bundle)"
  local lproj strings_file rel missing=""
  for lproj in "$repo_dir"/Resources/*.lproj; do
    [ -d "$lproj" ] || continue
    for strings_file in "$lproj"/*.strings; do
      [ -f "$strings_file" ] || continue
      rel="$(basename "$lproj")/$(basename "$strings_file")"
      [ -f "$unzip_dir/Payload/${name}.app/$rel" ] || missing="$missing $rel"
    done
  done
  if [ -n "$missing" ]; then
    log "LOCALISATION MISSING for $name: the built app has no$missing"
    rm -rf "$unzip_dir"
    return 1
  fi
  rm -rf "$unzip_dir"

  upload_ipa "$name" "$ipa_path" || { log "UPLOAD FAILED for $name"; return 1; }
  log "Uploaded $name to App Store Connect (build $BUILD_NUMBER)"
  return 0
}

# ---- select apps ----
ALL_APPS=(ValuesCalc SlimClip SnapBox DropLedger BillPulse QuakeAid SimKeep MustDo EpochSeal ParcelGate TapeNFT GlobeLive GlobeLiveCN HerCare ShotCraft DocLite ShiftPay ClassKeep BossCast DayBell BEMPulse JinWu ShuHai)
# A subset can be requested without touching the workflow: put names in scripts/APPS.txt
if [ -z "${APPS:-}" ] && [ -f "$ROOT_DIR/scripts/APPS.txt" ]; then
  APPS="$(tr -d '[:space:]' < "$ROOT_DIR/scripts/APPS.txt")"
fi
if [ -n "${APPS:-}" ] && [ "${APPS}" != "all" ]; then
  IFS=',' read -r -a SELECTED <<< "$APPS"
else
  SELECTED=("${ALL_APPS[@]}")
fi

results=(); failed=()
for app in "${SELECTED[@]}"; do
  app="$(printf '%s' "$app" | tr -d '[:space:]')"
  [ -n "$app" ] || continue

  if [ "$app" != "ValuesCalc" ]; then
    mkdir -p "$CLONE_BASE"
    rm -rf "$CLONE_BASE/$app"
    if [ -f "$WORK_DIR/sources/${app}.tar.gz" ]; then
      # A private repo cannot be cloned anonymously from a runner, so its source
      # snapshot travels inside the encrypted signing bundle (sources/<App>.tar.gz).
      log "Extracting bundled source for $app -> $CLONE_BASE/$app ..."
      mkdir -p "$CLONE_BASE/$app"
      if tar -xzf "$WORK_DIR/sources/${app}.tar.gz" -C "$CLONE_BASE/$app"; then :; else
        results+=("FAIL   $app (source)"); failed+=("$app"); continue
      fi
    else
      slug="$(repo_slug_for "$app")"
      log "Cloning Qinjiasu/$slug -> $CLONE_BASE/$app ..."
      if git clone --depth 1 "https://github.com/Qinjiasu/$slug.git" "$CLONE_BASE/$app"; then :; else
        results+=("FAIL   $app (clone)"); failed+=("$app"); continue
      fi
    fi
  fi

  if ( build_and_upload "$app" ); then
    results+=("PASS   $app")
  else
    results+=("FAIL   $app"); failed+=("$app")
  fi
done

log ""
log "================ SUMMARY (build $BUILD_NUMBER) ================"
for r in "${results[@]}"; do log "$r"; done
log "=============================================================="

if [ ${#failed[@]} -gt 0 ]; then
  log "FAILED apps: ${failed[*]}"
  exit 1
fi
log "ALL ${#results[@]} APPS SIGNED AND UPLOADED TO TESTFLIGHT!"
