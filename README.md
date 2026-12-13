# MudLog — iOS 未签名 IPA 云端构建

本目录是一个 **Capacitor 壳工程**：把已经做好的「钻井液试验记录」网页版（`www/index.html`）
包装成 iOS App，并通过 **GitHub Actions 的免费 macOS 构建机**自动编译、打成 **未签名 `.ipa`** 供下载。

> ⚠️ 关键前提：编译 iOS 必须用 macOS + Xcode。本工程靠 GitHub 的云端 macos runner 完成这一步，
> 你**不需要自己有 Mac**。

---

## 一、把工程推到 GitHub（3 步）

1. 在 GitHub 新建一个**空仓库**（不要勾选 README/gitignore 初始化），记下地址，例如
   `https://github.com/<你的用户名>/mudlog-ios.git`。

2. 在本目录（`MudLog-ios`）打开终端，执行：
   ```bash
   git init
   git add .
   git commit -m "init mudlog ios build"
   git branch -M main
   git remote add origin https://github.com/<你的用户名>/mudlog-ios.git
   git push -u origin main
   ```

3. 推送成功后，打开仓库页面 → **Actions** 标签 → 左侧 **Build unsigned IPA** →
   会自动跑一次（没跑就点 **Run workflow**）。

---

## 二、下载 IPA

构建成功后（约 5–8 分钟）：
- 点进这次运行 → 页面底部 **Artifacts** → 下载 **`MudLog-unsigned-ipa`**；
- 解压得到 **`MudLog-unsigned.ipa`**，这就是你要的安装包。

---

## 三、怎么装到 iPhone（重要）

**未签名 IPA 在普通 iPhone 上不能直接安装**（这是苹果限制，不是包坏了）。三种方式：

1. **Sideloadly / AltStore（推荐，Windows 就能做）**
   - Windows 装 **Sideloadly**，数据线连 iPhone；
   - 用**免费 Apple ID** 登录，拖入 `MudLog-unsigned.ipa`，它会自动重签并安装；
   - 免费账号签名 **7 天有效**，到期重装即可。
2. **TrollStore**：支持的 iOS 版本 + 特定设备可免签直接装。
3. **付费 Apple Developer（$99/年）+ 已注册设备**：可正式签名，长期使用。

---

## 四、流水线做了什么

`.github/workflows/ios.yml` 在 `macos-14` 上：
1. `npm install` 装 Capacitor；
2. `npx cap add ios` 生成 Xcode 工程；
3. `npx cap sync ios` 同步 `www` 网页资源；
4. `xcodebuild ... CODE_SIGNING_ALLOWED=NO` 编译 Release；
5. 把 `App.app` 装进 `Payload/` 打成 `.ipa`；
6. 作为 artifact 上传。

---

## 五、说明与限制

- App 的界面/功能 = `www/index.html`（即验证过的网页版），数据存在 WKWebView 的 localStorage；
- 这是**未签名**包，仅用于获取安装包文件 / 自行重签，不具备分发签名；
- 若要上架 App Store，需要 Apple Developer 账号 + 正式签名 + 审核，另走流程；
- `appName` 目前是 `MudLog`，如需中文名可在生成的 `ios/App/App/Info.plist` 里设 `CFBundleDisplayName`。
