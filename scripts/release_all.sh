#!/usr/bin/env bash
# Build, sign and upload the iOS apps to App Store Connect / TestFlight.
# Apps: ValuesCalc (this repo), SlimClip, SnapBox, DropLedger, BillPulse, QuakeAid,
#       SimKeep, MustDo, EpochSeal, ParcelGate, TapeNFT, GlobeLive, GlobeLiveCN, HerCare,
#       ShotCraft, DocLite, ShiftPay, ClassKeep, BossCast.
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
    *)       echo "$1 AppStore" ;;
  esac
}

# GitHub repository that holds an app's sources. Mostly the app name itself;
# ParcelGate's repo is Qinjiasu/ParcelGat (no trailing "e"), cloned into a
# directory named after the app so the scheme/archive steps stay "ParcelGate".
repo_slug_for() {
  case "$1" in
    ParcelGate) echo "ParcelGat" ;;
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

build_and_upload() {
  local name="$1" repo_dir bundle_id profile_name
  bundle_id="$(bundle_id_for "$name")"
  profile_name="$(profile_name_for "$name")"
  repo_dir="$(repo_for "$name")"

  log "=========================================="
  log "Building & Uploading: $name ($bundle_id)"
  log "=========================================="
  cd "$repo_dir" || return 1

  xcodegen generate || { log "xcodegen failed for $name"; return 1; }

  log "--- resolved build settings for $name ---"
  xcodebuild -project "${name}.xcodeproj" -scheme "$name" -configuration Release -showBuildSettings 2>/dev/null \
    | grep -E ' (MARKETING_VERSION|CURRENT_PROJECT_VERSION|INFOPLIST_FILE|PRODUCT_BUNDLE_IDENTIFIER) = ' || true

  local archive_path="/tmp/build-${name}.xcarchive"
  local export_dir="/tmp/export-${name}"
  local export_plist="/tmp/ExportOptions-${name}.plist"
  local ver_arg=""
  [ -n "${MARKETING_VERSION_OVERRIDE:-}" ] && ver_arg="MARKETING_VERSION=${MARKETING_VERSION_OVERRIDE}"
  rm -rf "$archive_path" "$export_dir" "$export_plist"

  xcodebuild archive \
    -project "${name}.xcodeproj" \
    -scheme "$name" \
    -destination "generic/platform=iOS" \
    -configuration Release \
    -archivePath "$archive_path" \
    CODE_SIGN_STYLE=Manual \
    DEVELOPMENT_TEAM="$TEAM_ID" \
    CODE_SIGN_IDENTITY="Apple Distribution" \
    PROVISIONING_PROFILE_SPECIFIER="$profile_name" \
    OTHER_CODE_SIGN_FLAGS="--timestamp" \
    CURRENT_PROJECT_VERSION="$BUILD_NUMBER" \
    ${ver_arg:+"$ver_arg"} \
    || { log "ARCHIVE FAILED for $name"; return 1; }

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
  </dict>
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
ALL_APPS=(ValuesCalc SlimClip SnapBox DropLedger BillPulse QuakeAid SimKeep MustDo EpochSeal ParcelGate TapeNFT GlobeLive GlobeLiveCN HerCare ShotCraft DocLite ShiftPay ClassKeep BossCast)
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
    slug="$(repo_slug_for "$app")"
    log "Cloning Qinjiasu/$slug -> $CLONE_BASE/$app ..."
    if git clone --depth 1 "https://github.com/Qinjiasu/$slug.git" "$CLONE_BASE/$app"; then :; else
      # BossCast: the repo was first created as Qinjiasu/-BossCast (leading hyphen) and may be renamed later.
      if [ "$app" = "BossCast" ] && git clone --depth 1 "https://github.com/Qinjiasu/-BossCast.git" "$CLONE_BASE/$app"; then
        log "Cloned fallback Qinjiasu/-BossCast"
      else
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
