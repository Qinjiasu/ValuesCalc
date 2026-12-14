#!/usr/bin/env bash
set -euo pipefail

SIGNING_KEY="$(printf '%s' "${SIGNING_KEY:-}" | tr -d '[:space:]')"
if [ -z "$SIGNING_KEY" ]; then
  echo "ERROR: SIGNING_KEY secret is not set"
  exit 1
fi
export SIGNING_KEY

ROOT_DIR="$(pwd)"
WORK_DIR="/tmp/apple-signing"
KEYCHAIN_PATH="/tmp/build.keychain-db"
KEYCHAIN_PASS="ci-temp-keychain-pass"

cleanup() {
  security delete-keychain "$KEYCHAIN_PATH" >/dev/null 2>&1 || true
  rm -rf "$WORK_DIR" ~/.appstoreconnect/private_keys/AuthKey_*.p8
}
trap cleanup EXIT

rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR"
openssl enc -d -aes-256-cbc -pbkdf2 -iter 100000 -md sha256 \
  -in "$ROOT_DIR/scripts/signing_bundle.tar.gz.enc" \
  -pass "env:SIGNING_KEY" | tar -xz -C "$WORK_DIR"

TEAM_ID="$(cat "$WORK_DIR/team_id.txt" | tr -d '[:space:]')"
KEY_ID="$(cat "$WORK_DIR/key_id.txt" | tr -d '[:space:]')"
ISSUER_ID="$(cat "$WORK_DIR/issuer_id.txt" | tr -d '[:space:]')"
P12_PASS="$(cat "$WORK_DIR/p12_pass.txt")"

# Setup temporary keychain
security create-keychain -p "$KEYCHAIN_PASS" "$KEYCHAIN_PATH"
security set-keychain-settings -lut 21600 "$KEYCHAIN_PATH"
security unlock-keychain -p "$KEYCHAIN_PASS" "$KEYCHAIN_PATH"
security import "$WORK_DIR/dist.p12" -P "$P12_PASS" -A -t cert -f pkcs12 -k "$KEYCHAIN_PATH"
security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$KEYCHAIN_PASS" "$KEYCHAIN_PATH"
security list-keychains -d user -s "$KEYCHAIN_PATH" login.keychain-db

# Install provisioning profiles by UUID
mkdir -p "$HOME/Library/MobileDevice/Provisioning Profiles"
for prof in "$WORK_DIR"/profiles/*.mobileprovision; do
  uuid=$(security cms -D -i "$prof" | plutil -extract UUID raw -)
  cp "$prof" "$HOME/Library/MobileDevice/Provisioning Profiles/${uuid}.mobileprovision"
  echo "Installed profile $prof -> ${uuid}.mobileprovision"
done

# Install App Store Connect API key for altool
mkdir -p "$HOME/.appstoreconnect/private_keys"
cp "$WORK_DIR/AuthKey_${KEY_ID}.p8" "$HOME/.appstoreconnect/private_keys/AuthKey_${KEY_ID}.p8"

# Ensure xcodegen is installed
if ! command -v xcodegen >/dev/null 2>&1; then
  brew install xcodegen
fi

build_and_upload() {
  local name="$1"
  local repo_dir="$2"
  local bundle_id="$3"
  local profile_name="$4"

  echo "=========================================="
  echo "Building & Uploading: $name ($bundle_id)"
  echo "=========================================="

  cd "$repo_dir"
  xcodegen generate

  local archive_path="/tmp/build-${name}.xcarchive"
  local export_dir="/tmp/export-${name}"
  local export_plist="/tmp/ExportOptions-${name}.plist"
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
    PROVISIONING_PROFILE_SPECIFIER="$profile_name"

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
</dict>
</plist>
EOF

  xcodebuild -exportArchive \
    -archivePath "$archive_path" \
    -exportOptionsPlist "$export_plist" \
    -exportPath "$export_dir"

  local ipa_path
  ipa_path="$(find "$export_dir" -name '*.ipa' | head -n 1)"
  if [ -z "$ipa_path" ]; then
    echo "ERROR: No .ipa produced for $name"
    exit 1
  fi
  echo "Exported IPA: $ipa_path"

  xcrun altool --upload-app \
    --type ios \
    -f "$ipa_path" \
    --apiKey "$KEY_ID" \
    --apiIssuer "$ISSUER_ID"

  echo "Uploaded $name to App Store Connect!"
}

# 1. ValuesCalc (current repo)
build_and_upload "ValuesCalc" "$ROOT_DIR" "com.qgg.valuescalc" "ValuesCalc AppStore"

# 2-4. Clone and build SlimClip, SnapBox, DropLedger
CLONE_BASE="/tmp/other-repos"
rm -rf "$CLONE_BASE"
mkdir -p "$CLONE_BASE"

git clone --depth 1 https://github.com/Qinjiasu/SlimClip.git "$CLONE_BASE/SlimClip"
build_and_upload "SlimClip" "$CLONE_BASE/SlimClip" "com.qgg.slimclip" "SlimClip AppStore"

git clone --depth 1 https://github.com/Qinjiasu/SnapBox.git "$CLONE_BASE/SnapBox"
build_and_upload "SnapBox" "$CLONE_BASE/SnapBox" "com.qgg.snapbox" "SnapBox AppStore"

git clone --depth 1 https://github.com/Qinjiasu/DropLedger.git "$CLONE_BASE/DropLedger"
build_and_upload "DropLedger" "$CLONE_BASE/DropLedger" "com.qgg.dropledger" "DropLedger AppStore"

echo "ALL 4 APPS SIGNED AND UPLOADED TO TESTFLIGHT!"
