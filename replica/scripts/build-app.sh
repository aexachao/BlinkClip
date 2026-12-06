#!/bin/bash
set -euo pipefail
replica_root="$(cd "$(dirname "$0")/.." && pwd)"
configuration="${1:-release}"
architecture="${2:-universal}"
if [[ -n "${ARTIFACT_TASK_DIR:-}" ]]; then
  scratch_root="${BLINKCLIP_BUILD_ROOT:-$ARTIFACT_TASK_DIR/build/swiftpm}"
  output_root="${BLINKCLIP_APP_OUTPUT_DIR:-$ARTIFACT_TASK_DIR/out}"
else
  # Preserve the hosted CI layout when storage-guard is not present.
  scratch_root="${BLINKCLIP_BUILD_ROOT:-$replica_root/.build}"
  output_root="${BLINKCLIP_APP_OUTPUT_DIR:-$replica_root/dist}"
fi
build_sdk_version="$(xcrun --sdk macosx --show-sdk-version)"
if (( ${build_sdk_version%%.*} < 26 )); then
  printf '%s\n' "当前 macOS SDK 为 ${build_sdk_version}；要匹配 macOS 26 的原生控件外观，请使用 Xcode 26 或更新版本构建。" >&2
fi
case "$configuration" in release|debug) ;; *) printf '%s\n' '配置必须为 release 或 debug。' >&2; exit 1 ;; esac
case "$architecture" in native|arm64|x86_64|universal) ;; *) printf '%s\n' '架构必须为 native、arm64、x86_64 或 universal。' >&2; exit 1 ;; esac
# Hardened Runtime 下发送 Apple Events（Finder 选区）所需的最小授权；文件头有取舍说明。
base_entitlements="$replica_root/Assets/BlinkClip.entitlements"
version="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["version"])' "$replica_root/../package.json")"
if [[ ! "$version" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)(-dev\.([0-9]+))?$ ]]; then
  printf '%s\n' 'package.json version 必须为 major.minor.patch 或 major.minor.patch-dev.N。' >&2
  exit 1
fi
short_version="${BASH_REMATCH[1]}.${BASH_REMATCH[2]}.${BASH_REMATCH[3]}"
build_version="$short_version"
if [[ -n "${BASH_REMATCH[5]}" ]]; then
  build_version="${BASH_REMATCH[1]}.${BASH_REMATCH[2]}.${BASH_REMATCH[5]}"
fi
build_architecture() {
  swift build --package-path "$replica_root" -c "$configuration" --jobs 2 \
    --scratch-path "$scratch_root/architectures/$1" --arch "$1"
}
architecture_binary_root() {
  swift build --package-path "$replica_root" -c "$configuration" \
    --scratch-path "$scratch_root/architectures/$1" --arch "$1" --show-bin-path
}
# 源码内容指纹兜底：SwiftPM 只按 mtime 判断要不要重编，源文件时间不前进（cp -p、
# git 还原旧时间、共享 scratch）时会静默复用过期 .o，产出「版本号新、代码旧」的包。
# 指纹变了就作废架构缓存（保留 artifacts/checkouts，避免重新下载 Sparkle），
# 让 release 通道不可能拿旧 .o 拼出新版本。
source_digest="$(python3 "$replica_root/scripts/source-fingerprint.py" digest --quiet)"
scratch_digest_file="$scratch_root/.blinkclip-source-digest"
if [[ "${BLINKCLIP_FORCE_CLEAN_BUILD:-0}" != 1 && -f "$scratch_digest_file" \
      && "$(cat "$scratch_digest_file")" == "$source_digest" ]]; then
  printf '源码指纹未变（%s），复用现有构建缓存。\n' "${source_digest:0:12}" >&2
else
  if [[ -d "$scratch_root/architectures" || -f "$scratch_root/build.db" ]]; then
    printf '源码指纹变化（%s%s），清理架构缓存后重建。\n' "${source_digest:0:12}" \
      "$([[ "${BLINKCLIP_FORCE_CLEAN_BUILD:-0}" == 1 ]] && printf '，强制 clean')" >&2
    rm -rf "$scratch_root/architectures"
    rm -f "$scratch_root/build.db" "$scratch_root/build.db-shm" "$scratch_root/build.db-wal"
  fi
fi
mkdir -p "$scratch_root"
printf '%s\n' "$source_digest" > "$scratch_digest_file"
if [[ "$architecture" == native ]]; then
  swift build --package-path "$replica_root" --scratch-path "$scratch_root" -c "$configuration" --jobs 2
  binary_root="$(swift build --package-path "$replica_root" --scratch-path "$scratch_root" -c "$configuration" --show-bin-path)"
elif [[ "$architecture" == universal ]]; then
  build_architecture arm64
  build_architecture x86_64
  binary_root="$(architecture_binary_root arm64)"
  intel_binary_root="$(architecture_binary_root x86_64)"
  diff -rq "$binary_root/BlinkClip_BlinkClipCore.bundle" "$intel_binary_root/BlinkClip_BlinkClipCore.bundle"
else
  build_architecture "$architecture"
  binary_root="$(architecture_binary_root "$architecture")"
fi
install_executable() {
  if [[ "$architecture" == universal ]]; then
    lipo -create "$binary_root/$1" "$intel_binary_root/$1" -output "$2"
    lipo "$2" -verify_arch arm64 x86_64
  else
    cp "$binary_root/$1" "$2"
  fi
  install_name_tool -add_rpath "${3:-@executable_path/../Frameworks}" "$2"
}
mkdir -p "$output_root"
staging="$(mktemp -d "$output_root/.blinkclip-build.XXXXXX")"
# 清理用 EXIT trap 必须保留真实退出码：bash 3.2 下 `set -e` + ${VAR:?} 中止时，
# trap 里读到的 $? 是 0，只有真正走到脚本末尾（build_complete=1）才算成功。
trap 'rc=$?; rm -rf "$staging"; if [[ "$rc" -eq 0 && "${build_complete:-0}" != 1 ]]; then rc=1; fi; exit "$rc"' EXIT
bundle="$staging/BlinkClip.app"
mkdir -p "$bundle/Contents/MacOS" "$bundle/Contents/Resources"
mkdir -p "$bundle/Contents/Frameworks"
# Preserve Sparkle's symlinks, signed helpers, and both architecture slices.
ditto "$binary_root/Sparkle.framework" "$bundle/Contents/Frameworks/Sparkle.framework"
install_executable BlinkClip "$bundle/Contents/MacOS/BlinkClip"
install_executable blinkclip-mcp "$bundle/Contents/MacOS/blinkclip-mcp"
codesign --force --sign - "$bundle/Contents/MacOS/blinkclip-mcp"
cp "$replica_root/Assets/Sparkle-LICENSE.txt" "$bundle/Contents/Resources/Sparkle-LICENSE.txt"
cp "$replica_root/Assets/capcap-LICENSE.txt" "$bundle/Contents/Resources/capcap-LICENSE.txt"
# 本项目自身的许可以及第三方/自有范围说明随包分发（AGPL-3.0 第 4、5 条要求随对象码提供许可证）。
cp "$replica_root/../LICENSE" "$bundle/Contents/Resources/LICENSE.txt"
cp "$replica_root/../NOTICE.md" "$bundle/Contents/Resources/NOTICE.txt"
cmp "$replica_root/../LICENSE" "$bundle/Contents/Resources/LICENSE.txt"
cmp "$replica_root/../NOTICE.md" "$bundle/Contents/Resources/NOTICE.txt"
cp "$replica_root/Assets/BlinkClipAppIcon.icns" "$bundle/Contents/Resources/BlinkClipAppIcon.icns"
# 菜单栏图标：用户提供的 24×24 矢量图转成的 18×18pt PDF（造型逐点转写，不重画）。
# 走矢量而不是 @2x 栅格，AppKit 按当前屏幕倍率矢量化，1×/2× 都拿到原始轮廓。
cp "$replica_root/Assets/BlinkClipMenuBarMark.pdf" "$bundle/Contents/Resources/BlinkClipMenuBarMark.pdf"
# 菜单栏贴纸：内置 GIF 素材（来源与授权记录见 NOTICE.md「菜单栏贴纸素材」）。
# 逐文件白名单在下方 PACKAGED_RESOURCES，且包内集合必须与 Assets 目录一致。
mkdir -p "$bundle/Contents/Resources/MenuBarStickers"
cp "$replica_root"/Assets/MenuBarStickers/*.gif "$bundle/Contents/Resources/MenuBarStickers/"
ditto "$binary_root/BlinkClip_BlinkClipCore.bundle" "$bundle/Contents/Resources/BlinkClip_BlinkClipCore.bundle"
# Fail closed if a stale build reintroduces extracted artwork, ships undeclared
# feedback audio, or drops a language table.
python3 - "$bundle/Contents/Resources/BlinkClip_BlinkClipCore.bundle" <<'OWNED_RESOURCES'
from pathlib import Path
import struct, sys
core = Path(sys.argv[1])
files = [p for p in core.rglob("*") if p.is_file()]
illustrations = {
    "BlinkClipDirectPaste@2x.png": (384, 256),
    "BlinkClipCopyToClipboard@2x.png": (384, 256),
    "BlinkClipPermissions@2x.png": (480, 288),
}
# Per-action feedback audio (copy/cut/share the copy file, paste its own). Both are
# MPEG-1 Layer III with an ID3v2 header; nothing else may ride along in the bundle.
sounds = {"CopySound.mp3", "PasteSound.mp3"}
for p in files:
    owned_image = p.name in illustrations and p.relative_to(core).parts in {(p.name,), ("GeneratedIllustrations", p.name)}
    owned_sound = p.name in sounds and p.relative_to(core).parts == (p.name,)
    assert p.name == "Info.plist" or owned_image or owned_sound or (p.name in {"Localizable.strings", "Localizable.stringsdict"} and p.parent.name.lower() in {"en.lproj", "zh-hans.lproj"}), f"Unexpected Core resource: {p}"
for name, size in illustrations.items():
    matches = [p for p in files if p.name == name]
    assert len(matches) == 1, f"Missing or duplicate owned illustration: {name}"
    header = matches[0].read_bytes()[:24]
    assert header[:8] == b"\x89PNG\r\n\x1a\n" and header[12:16] == b"IHDR" and struct.unpack(">II", header[16:24]) == size, f"Invalid owned illustration: {name}"
for name in sorted(sounds):
    matches = [p for p in files if p.name == name]
    assert len(matches) == 1, f"Missing or duplicate owned sound: {name}"
    audio = matches[0].read_bytes()
    # ID3v2 tag (or a bare MPEG frame sync) plus real payload: a stub or an empty
    # file must fail the build instead of shipping a silent player.
    tagged = audio[:3] == b"ID3"
    framed = len(audio) > 1 and audio[0] == 0xFF and audio[1] & 0xE0 == 0xE0
    assert tagged or framed, f"Invalid owned sound: {name}"
    assert len(audio) >= 4096, f"Truncated owned sound: {name}"
for language in ("en", "zh-hans"):
    for name in ("Localizable.strings", "Localizable.stringsdict"):
        assert (core / (language + ".lproj") / name).is_file(), f"Missing owned resource: {language}/{name}"
OWNED_RESOURCES
ditto "$replica_root/Vendor/capcap/Resources/zh-Hans.lproj" "$bundle/Contents/Resources/zh-Hans.lproj"
ditto "$replica_root/Vendor/capcap/Resources/en.lproj" "$bundle/Contents/Resources/en.lproj"
helper="$bundle/Contents/Library/LoginItems/BlinkClip Helper.app"
mkdir -p "$helper/Contents/MacOS"
install_executable BlinkClipHelper "$helper/Contents/MacOS/BlinkClipHelper" '@executable_path/../../../../../Frameworks'
cat > "$helper/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>com.chrisli.blinkclip.helper</string>
<key>CFBundleName</key><string>BlinkClip Helper</string>
<key>CFBundleExecutable</key><string>BlinkClipHelper</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$short_version</string>
<key>CFBundleVersion</key><string>$build_version</string>
<key>BlinkClipSourceVersion</key><string>$version</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>LSUIElement</key><true/>
<key>NSPrincipalClass</key><string>NSApplication</string>
</dict></plist>
PLIST
plutil -lint "$helper/Contents/Info.plist"
codesign --force --sign - "$helper"
cat > "$bundle/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>com.chrisli.blinkclip</string>
<key>CFBundleName</key><string>BlinkClip</string>
<key>CFBundleDisplayName</key><string>BlinkClip</string>
<key>CFBundleDevelopmentRegion</key><string>en</string>
<key>LSHasLocalizedDisplayName</key><true/>
<key>CFBundleIconFile</key><string>BlinkClipAppIcon</string>
<key>CFBundleExecutable</key><string>BlinkClip</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$short_version</string>
<key>CFBundleVersion</key><string>$build_version</string>
<key>BlinkClipSourceVersion</key><string>$version</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>LSUIElement</key><true/>
<key>NSScreenCaptureUsageDescription</key><string>BlinkClip needs screen access to capture a region or display and save it to your history.</string>
<key>NSAppleEventsUsageDescription</key><string>BlinkClip needs to control Finder to read the files you have selected, so it can pin or capture them.</string>
<key>NSHighResolutionCapable</key><true/>
<key>NSPrincipalClass</key><string>NSApplication</string>
<key>UIDesignRequiresCompatibility</key><false/>
</dict></plist>
PLIST
plutil -lint "$bundle/Contents/Info.plist"
cat > "$bundle/Contents/Resources/zh-Hans.lproj/InfoPlist.strings" <<'STRINGS'
"CFBundleName" = "闪贴";
"CFBundleDisplayName" = "闪贴";
"NSScreenCaptureUsageDescription" = "闪贴需要读取屏幕内容，用于截取您选择的区域或整个屏幕并保存到历史。";
"NSAppleEventsUsageDescription" = "闪贴需要控制 Finder 以读取您选中的文件，用于固定或截图。";
STRINGS
cat > "$bundle/Contents/Resources/en.lproj/InfoPlist.strings" <<'STRINGS'
"CFBundleName" = "BlinkClip";
"CFBundleDisplayName" = "BlinkClip";
"NSScreenCaptureUsageDescription" = "BlinkClip needs screen access to capture a region or display and save it to your history.";
"NSAppleEventsUsageDescription" = "BlinkClip needs to control Finder to read the files you have selected, so it can pin or capture them.";
STRINGS
# zh-Hant 带自己的繁体表（Vendor/capcap/Resources/zh-Hant.lproj），不再从
# zh-Hans 复制 InfoPlist.strings：Localizer 按 AppLanguage.lprojName 直接读主包
# Resources 里的 lproj，缺表就会回落英文，所以繁体表必须真的进包。
ditto "$replica_root/Vendor/capcap/Resources/zh-Hant.lproj" "$bundle/Contents/Resources/zh-Hant.lproj"
cat > "$bundle/Contents/Resources/zh-Hant.lproj/InfoPlist.strings" <<'STRINGS'
"CFBundleName" = "閃貼";
"CFBundleDisplayName" = "閃貼";
"NSScreenCaptureUsageDescription" = "閃貼需要讀取螢幕內容，用於截取您選取的區域或整個螢幕並儲存到歷史。";
"NSAppleEventsUsageDescription" = "閃貼需要控制 Finder 以讀取您選取的檔案，用於固定或截圖。";
STRINGS
# Static App Intents metadata resolves in the main bundle, alongside capture localization.
cat >> "$bundle/Contents/Resources/zh-Hans.lproj/Localizable.strings" <<'STRINGS'

"BlinkClip" = "闪贴";
"Create BlinkClip Item" = "创建闪贴项目";
"Get BlinkClip Item at Index" = "获取指定位置的闪贴项目";
"Get Latest BlinkClip Item" = "获取最新闪贴项目";
"BlinkClip Item Type" = "闪贴项目类型";
"Create BlinkClip" = "创建闪贴分组";
STRINGS
cat >> "$bundle/Contents/Resources/zh-Hant.lproj/Localizable.strings" <<'STRINGS'

"BlinkClip" = "閃貼";
"Create BlinkClip Item" = "建立閃貼項目";
"Get BlinkClip Item at Index" = "取得指定位置的閃貼項目";
"Get Latest BlinkClip Item" = "取得最新閃貼項目";
"BlinkClip Item Type" = "閃貼項目類型";
"Create BlinkClip" = "建立閃貼群組";
STRINGS
# Fail closed: a shipped zh-Hant table must carry exactly the zh-Hans key set,
# otherwise 繁中 falls back to English one key at a time without any build error.
python3 - "$bundle/Contents/Resources" <<'HANT_KEYS'
import re, sys
from pathlib import Path

resources = Path(sys.argv[1])
entry = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=', re.M)

def keys(language):
    text = (resources / f"{language}.lproj" / "Localizable.strings").read_text(encoding="utf-8")
    return set(entry.findall(text))

hans, hant = keys("zh-Hans"), keys("zh-Hant")
missing, extra = sorted(hans - hant), sorted(hant - hans)
assert not missing and not extra, f"zh-Hant/Localizable.strings key set differs: missing={missing[:5]} extra={extra[:5]}"
assert (resources / "zh-Hant.lproj" / "InfoPlist.strings").is_file(), "zh-Hant/InfoPlist.strings is missing"
print(f"zh-Hant localization: {len(hant)} keys, identical to zh-Hans")
HANT_KEYS
# Fail closed on any packaged resource that is not declared here. This runs after the
# last resource copy and before signing, so an undeclared file can never ship and can
# never invalidate the signature either. The Core bundle is guarded file by file by
# OWNED_RESOURCES above, so it is treated as one opaque entry below.
python3 - "$bundle/Contents/Resources" "$replica_root/Assets/MenuBarStickers" <<'PACKAGED_RESOURCES'
from pathlib import Path
import sys
resources = Path(sys.argv[1])
sticker_assets = Path(sys.argv[2])
declared_files = {
    "BlinkClipAppIcon.icns",
    "BlinkClipMenuBarMark.pdf",
    "Sparkle-LICENSE.txt",
    "capcap-LICENSE.txt",
    "LICENSE.txt",
    "NOTICE.txt",
}
declared_directories = {"en.lproj", "zh-Hans.lproj", "zh-Hant.lproj"}
declared_localizations = {"InfoPlist.strings", "Localizable.strings", "Localizable.stringsdict"}
opaque_directories = {"BlinkClip_BlinkClipCore.bundle"}
gif_directories = {"MenuBarStickers"}
for entry in sorted(resources.iterdir()):
    if entry.name in opaque_directories:
        assert entry.is_dir(), f"Unexpected packaged resource: {entry.name}"
    elif entry.name in gif_directories:
        # 贴纸目录：非空、只有 .gif 文件，且文件名集合与 Assets 源目录一致，
        # 避免 Assets 增删后包里留下旧素材或漏掉新素材。
        assert entry.is_dir(), f"Unexpected packaged resource: {entry.name}"
        members = sorted(entry.iterdir())
        assert members, f"Empty packaged resource directory: {entry.name}"
        for member in members:
            assert member.is_file() and member.suffix == ".gif", \
                f"Unexpected packaged resource: {entry.name}/{member.name}"
        expected = {p.name for p in sticker_assets.glob("*.gif")}
        packaged = {p.name for p in members}
        assert packaged == expected, (
            f"MenuBarStickers mismatch: packaged-only={sorted(packaged - expected)}, "
            f"assets-only={sorted(expected - packaged)}")
    elif entry.name in declared_directories:
        assert entry.is_dir(), f"Unexpected packaged resource: {entry.name}"
        for member in sorted(entry.iterdir()):
            assert member.is_file() and member.name in declared_localizations, \
                f"Unexpected packaged resource: {entry.name}/{member.name}"
    else:
        assert entry.is_file() and entry.name in declared_files, f"Unexpected packaged resource: {entry.name}"
for name in sorted(declared_files):
    assert (resources / name).is_file(), f"Missing packaged resource: {name}"
# 菜单栏图标是矢量 PDF：文件损坏或页面尺寸不是 18×18pt 时 AppKit 会画出一张空图标
# （菜单栏上什么都不剩），所以按文件头与 MediaBox 兜底，别让坏图悄悄进包。
mark = (resources / "BlinkClipMenuBarMark.pdf").read_bytes()
assert mark.startswith(b"%PDF-") and b"/MediaBox [0 0 18 18]" in mark, (
    "Invalid menu bar mark PDF: " + str(len(mark)) + " bytes")
for name in sorted(opaque_directories | declared_directories | gif_directories):
    assert (resources / name).is_dir(), f"Missing packaged resource: {name}"
PACKAGED_RESOURCES
plutil -insert SUFeedURL -string 'https://github.com/aexachao/BlinkClip/releases/latest/download/appcast.xml' "$bundle/Contents/Info.plist"
plutil -insert SUPublicEDKey -string "$(tr -d '\r\n' < "$replica_root/Assets/UpdatePublicKey.txt")" "$bundle/Contents/Info.plist"
plutil -insert SURequireSignedFeed -bool YES "$bundle/Contents/Info.plist"
plutil -insert SUVerifyUpdateBeforeExtraction -bool YES "$bundle/Contents/Info.plist"
plutil -insert SUEnableAutomaticChecks -bool NO "$bundle/Contents/Info.plist"
plutil -insert SUAutomaticallyUpdate -bool NO "$bundle/Contents/Info.plist"
plutil -insert SUSendProfileInfo -bool NO "$bundle/Contents/Info.plist"
# Use the selected compiler's back-deployment libraries for all bundled executables.
mkdir -p "$bundle/Contents/Frameworks"
xcrun swift-stdlib-tool --copy --scan-folder "$bundle/Contents" --platform macosx \
  --destination "$bundle/Contents/Frameworks" --sign "${BLINKCLIP_SIGNING_IDENTITY:--}"
if [[ -n "${BLINKCLIP_CLOUDKIT_PROFILE:-}${BLINKCLIP_CLOUDKIT_CONTAINER:-}" ]]; then
  : "${BLINKCLIP_CLOUDKIT_PROFILE:?需要自有描述文件路径}"
  : "${BLINKCLIP_CLOUDKIT_CONTAINER:?需要自有 CloudKit 容器标识}"
  : "${BLINKCLIP_SIGNING_IDENTITY:?需要本机有效 Apple 签名身份}"
  # ad-hoc 签名无法携带描述文件授权的 iCloud 能力，构建出来也连不上 CloudKit；
  # 与其等到运行时才失败，不如在这里直接说明。
  if [[ "$BLINKCLIP_SIGNING_IDENTITY" == - ]]; then
    printf '%s\n' 'CloudKit 构建需要真实 Apple 签名身份（BLINKCLIP_SIGNING_IDENTITY 不能为 -）：ad-hoc 签名带不了描述文件授权的 iCloud 能力。' >&2
    exit 1
  fi
  python3 "$replica_root/scripts/configure-cloudkit-signing.py" \
    --profile "$BLINKCLIP_CLOUDKIT_PROFILE" --bundle "$bundle" --container "$BLINKCLIP_CLOUDKIT_CONTAINER" \
    --identity "$BLINKCLIP_SIGNING_IDENTITY" \
    --environment "${BLINKCLIP_CLOUDKIT_ENVIRONMENT:-Development}" --output "$staging/cloudkit-entitlements.plist"
  # 合并基础授权与 CloudKit 授权再签名：CloudKit 键来自描述文件，必须逐字保留，
  # 因此冲突时描述文件优先，基础键（apple-events）作为底层叠加，两边键集不同不会互相覆盖。
  python3 - "$base_entitlements" "$staging/cloudkit-entitlements.plist" "$staging/signed-entitlements.plist" <<'MERGE_ENTITLEMENTS'
import plistlib, sys
from pathlib import Path
base_path, cloudkit_path, output_path = (Path(argument) for argument in sys.argv[1:4])
base = plistlib.loads(base_path.read_bytes())
cloudkit = plistlib.loads(cloudkit_path.read_bytes())
overlap = sorted(set(base) & set(cloudkit))
# 同一个键出现两套取值时不做猜测：先让人确认，避免静默丢掉 Apple Events 或 CloudKit 授权。
if overlap:
    raise SystemExit("基础与 CloudKit 授权存在重复键，需人工确认：" + ", ".join(overlap))
merged = {**base, **cloudkit}
for key in ("com.apple.security.automation.apple-events", "com.apple.developer.icloud-services"):
    if key not in merged:
        raise SystemExit("合并后的授权缺少 " + key)
if "com.apple.security.app-sandbox" in merged:
    raise SystemExit("合并后的授权不应包含 App Sandbox")
output_path.write_bytes(plistlib.dumps(merged))
MERGE_ENTITLEMENTS
  python3 "$replica_root/scripts/sign-app.py" "$bundle" --identity "$BLINKCLIP_SIGNING_IDENTITY" \
    --entitlements "$staging/signed-entitlements.plist"
else
  if [[ -n "${BLINKCLIP_SIGNING_IDENTITY:-}" && "$BLINKCLIP_SIGNING_IDENTITY" != - ]]; then
    case "$BLINKCLIP_SIGNING_IDENTITY" in
      *"Developer ID Application"*) ;;
      *) printf '%s\n' "提示：${BLINKCLIP_SIGNING_IDENTITY} 不是 Developer ID Application 身份。系统权限（辅助功能、跨应用发送事件、屏幕录制）按代码签名要求判定，换证书或重建后可能又要授权一次；正式分发请使用 Developer ID Application 身份。详见 docs/APP_UPDATES.md。" >&2 ;;
    esac
    python3 "$replica_root/scripts/sign-app.py" "$bundle" --identity "$BLINKCLIP_SIGNING_IDENTITY" \
      --entitlements "$base_entitlements"
  else
    # ad-hoc 构建不开 Hardened Runtime，Finder 自动化不需要授权即可用；
    # Info.plist 的用途说明仍然生效，因此本地构建照旧成功、照旧能弹 TCC 提示。
    # ad-hoc 的 designated requirement 是 cdhash，每次重建都会变，TCC 里的旧授权永远对不上。
    printf '%s\n' "提示：未提供 BLINKCLIP_SIGNING_IDENTITY，本次为 ad-hoc 签名。ad-hoc 的代码要求绑定 cdhash，重建后系统权限需重新授权；如需授权可跨更新保留，请设置稳定且固定的 Developer ID Application 身份。详见 docs/APP_UPDATES.md。" >&2
    codesign --force --sign - "$bundle"
  fi
fi
codesign --verify --deep --strict "$bundle"
if [[ -e "$output_root/BlinkClip.app" ]]; then
  backup="$output_root/backups/$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$backup"
  mv "$output_root/BlinkClip.app" "$backup/BlinkClip.app"
fi
mv "$bundle" "$output_root/BlinkClip.app"
# 落地即封存指纹：清单记录源码内容指纹、git 提交与各可执行文件 sha256，并断言
# 可执行文件比所有源码新。发布脚本据此在打包前复核，代价只有几十毫秒。
python3 "$replica_root/scripts/source-fingerprint.py" seal \
  --app "$output_root/BlinkClip.app" \
  --configuration "$configuration" --architecture "$architecture"
printf '%s\n' "$output_root/BlinkClip.app"
build_complete=1
