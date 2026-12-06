#!/bin/bash
# 把 BLINKCLIP_SIGNING_CERT_B64（含私钥的 p12，base64）导入 runner 专用钥匙串，
# 供 build-app.sh 的 Developer ID 签名与 CloudKit 描述文件授权使用。
# 密钥只进 runner 上的临时钥匙串，job 结束即随 runner 销毁。
set -euo pipefail

: "${BLINKCLIP_SIGNING_CERT_B64:?需要 BLINKCLIP_SIGNING_CERT_B64（p12 的 base64）}"
: "${BLINKCLIP_SIGNING_CERT_PASSWORD:?需要 BLINKCLIP_SIGNING_CERT_PASSWORD}"

keychain="$RUNNER_TEMP/signing.keychain-db"
password="$(uuidgen)"

printf '%s' "$BLINKCLIP_SIGNING_CERT_B64" | base64 --decode > "$RUNNER_TEMP/signing-cert.p12"
unset BLINKCLIP_SIGNING_CERT_B64  # 落盘后立即从环境移除，避免后续步骤回显

security create-keychain -p "$password" "$keychain"
security set-keychain-settings -lut 21600 "$keychain"
security unlock-keychain -p "$password" "$keychain"
security import "$RUNNER_TEMP/signing-cert.p12" \
  -k "$keychain" -P "$BLINKCLIP_SIGNING_CERT_PASSWORD" -T /usr/bin/codesign
security set-key-partition-list -S apple-tool:,apple: -k "$password" \
  -T /usr/bin/codesign "$keychain" >/dev/null 2>&1
security list-keychains -d user -s "$keychain" "$(security list-keychains -d user | tr -d '"')"

rm -f "$RUNNER_TEMP/signing-cert.p12"
security find-identity -v -p codesigning 2>/dev/null | grep -q "Developer ID Application" \
  || { echo "ERROR: Developer ID identity not found after import" >&2; exit 1; }
echo "Developer ID identity ready in $keychain"
