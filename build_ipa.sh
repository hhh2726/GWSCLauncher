#!/usr/bin/env bash
set -euo pipefail

command -v xcodegen >/dev/null || { echo "请先安装 XcodeGen：brew install xcodegen"; exit 1; }

xcodegen generate

xcodebuild \
  -project GWSCLauncher.xcodeproj \
  -scheme GWSCLauncher \
  -sdk iphoneos \
  -configuration Release \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

rm -rf Payload GWSCLauncher-unsigned.ipa
mkdir -p Payload
cp -R build/Build/Products/Release-iphoneos/GWSCLauncher.app Payload/
zip -qry GWSCLauncher-unsigned.ipa Payload

echo "已生成 GWSCLauncher-unsigned.ipa"
echo "这是未签名包，请用 AltStore / SideStore / Sideloadly 等工具用你的 Apple ID 重签后安装。"
