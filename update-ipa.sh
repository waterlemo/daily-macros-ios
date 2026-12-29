#!/bin/bash
# 一键重打 ipa（改了站点/网页之后用）
#   ./update-ipa.sh
# 步骤: 拉站点最新代码 → docs/ 复制进 www/ → cap sync → xcodebuild(无签名) → 打包 ipa → 复制到 ~/Downloads
set -euo pipefail
cd "$(dirname "$0")"

SITE="$HOME/dev/daily-macros"

# 1) 拉站点最新代码（失败不致命，用本地已有的 docs/ 继续）
if [ -d "$SITE/.git" ]; then
  https_proxy="${https_proxy:-http://127.0.0.1:7890}" http_proxy="${http_proxy:-http://127.0.0.1:7890}" \
    git -C "$SITE" -c http.version=HTTP/1.1 pull --ff-only 2>/dev/null || echo "⚠️ git pull 失败，用本地 docs/ 继续"
fi

# 2) 站点文件 → www
rm -rf www && mkdir www && cp -R "$SITE/docs/." www/

# 3) 同步进 ios 工程
npx cap sync ios >/dev/null

# 4) 编译（无签名）
cd ios/App
xcodebuild -project App.xcodeproj -scheme App -configuration Release -sdk iphoneos \
  -destination 'generic/platform=iOS' -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" CODE_SIGN_ENTITLEMENTS="" \
  build 2>&1 | tail -2

# 5) 打包 ipa
cd ../..
rm -rf Payload build && mkdir -p Payload build
cp -R ios/App/build/Build/Products/Release-iphoneos/App.app Payload/
zip -qry build/henglian-unsigned.ipa Payload
cp build/henglian-unsigned.ipa "$HOME/Downloads/henglian-unsigned.ipa"
echo "✅ 完成: $(pwd)/build/henglian-unsigned.ipa"
ls -la build/henglian-unsigned.ipa
