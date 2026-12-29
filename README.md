# daily-macros-ios — 衡练 iOS 外壳（Capacitor 9）

把 https://waterlemo.github.io/daily-macros/henglian/ 包成 iOS App。
网站源在 `waterlemo/daily-macros` 的 `docs/`。

- `www/` — 站点文件拷贝（`daily-macros/docs/` 的副本，由 `update-ipa.sh` 刷新）
- `ios/` — Xcode 工程（Xcode 27 / 部署目标 iOS 16 / Swift Package Manager）
- `capacitor.config.json` — appId `com.waterlemo.dailymacros`，appName `衡练`，`server.appStartPath = henglian/index.html`
- `update-ipa.sh` — 拉站点最新代码 → docs→www → cap sync → xcodebuild(无签名) → `build/henglian-unsigned.ipa`（并复制到 `~/Downloads`）
- `ci/build-ipa.yml` — GitHub Actions 云端打包示例（要用就挪到 `.github/workflows/`，token 需要 `workflow` scope）

## 用法

```bash
npm install
./update-ipa.sh     # 需要本机 Xcode；首次: sudo xcodebuild -license accept && sudo xcodebuild -runFirstLaunch
```
把 `build/henglian-unsigned.ipa` 交给续签工具（SideStore / AltStore）签名安装。覆盖安装保留数据（同 bundle id + 同 Apple ID）。

## 备注

- 免费 Apple ID 证书 7 天；换 Apple ID 签名会变成不同的 application-identifier（需先删旧 App → 数据丢）。
- App 数据在 WKWebView localStorage，键 `henglian.mobile.v2`，不与 Safari 共享。
