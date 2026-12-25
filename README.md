# WeChat for macOS Version Archive

自动收集微信官网发布的 macOS 版本安装包并归档至 GitHub Releases。

- 通过 GitHub Actions 每日定时检测微信官网新版本，提取版本号与构建号，计算 MD5 / SHA256 校验值后自动发布至 [Releases](../../releases)。
- 仅抓取微信官网提供的 macOS 安装包（DMG），**不包含** Mac App Store 版本。
- 微信各版本官方更新日志可参见[微信官方 Changelog](https://weixin.qq.com/cgi-bin/readtemplate?lang=zh_CN&t=weixin_faq_list&head=true)。

### Release 说明

- **发布产物**：`WeChatMac-<tag>.dmg` 与对应的校验信息文件 `WeChatMac-<tag>.dmg.sha256`。
- **版本号规则**：优先读取 `Info.plist` 中的 `WeChatBundleVersion`；若不可用则回退为 `<CFBundleShortVersionString>+build.<CFBundleVersion>`。
- **手动触发**：可在 GitHub Actions 页面手动运行 `Wechat Dest Version` 工作流，并可勾选 `force_release` 忽略去重检查强制发布。

---

## 本地开发（Development）

### 使用 Nix（推荐）

本仓库已配置 Nix Flake（`flake.nix`）与 `direnv`（`.envrc`），开箱即用。

1. **进入开发环境**

   ```bash
   # 方式一：手动进入 devShell
   nix develop

   # 方式二：配合 direnv 自动加载（首次执行一次）
   direnv allow
   ```

   `devShell` 内置以下工具：`python3`、`7zz`、`wget`、`gh`、`ruff`、`nixfmt`、`treefmt`、`actionlint`、`shellcheck`。

2. **代码格式化与检查**

   格式化工具由 `treefmt`（配置见 `treefmt.toml`）统一调度，包含 Python（`ruff format`）与 Nix（`nixfmt`）：

   ```bash
   # 格式化整个仓库
   nix fmt
   # 或在 devShell 中直接运行
   treefmt

   # 运行 flake 检查（含格式校验）
   nix flake check
   ```

3. **Git `pre-commit` Hook**

   进入 `devShell`（或通过 `direnv` 加载环境）时，`git-hooks.nix` 会自动注册本地 `pre-commit` hook：
   - 每次 `git commit` 前会对暂存文件执行 `treefmt --fail-on-change --no-cache`。
   - 如果自动格式化产生了文件改动，本次提交会被中断；确认修改后重新执行 `git add` 即可再次提交。

### 不使用 Nix 手动运行

需确保本地已安装 `python3`、`wget` 与 `gh`（Linux 下另需 `7zz` 或 `7z`，macOS 直接使用系统内置的 `hdiutil`），并已通过 `gh auth login` 登录或设置 `GH_TOKEN` 环境变量：

```bash
# 正常检测并在有新版本时发布
python3 ./scripts/destVersionForMac.py

# 忽略去重检查，强制发布
FORCE_RELEASE=true python3 ./scripts/destVersionForMac.py
```

---

## 更新日志

- **2026.12.25**：将 CI 运行环境从 macOS 迁移至 Ubuntu，改用 `7zz` 直接提取 DMG 中的 `Info.plist`；在 Release 标题、Release Notes 和 `.sha256` 文件中补充构建号（`BuildVersion`）；补全本地 MD5 计算并修复 SHA256 去重逻辑，同时启用基于 `DownloadFrom`、`ContentLength` 和 `LastModified` 的下载前预检。
- **2026.02.12**：使用 Python 重写脚本，移除冗余文件与代码。修复 `4.0.5` 版本后精确版本号获取规则失效的问题；若后续再次无法获取精确版本号，将自动回退为大版本 + 构建号格式（如 `4.0.0+build.12345`）。
- **2024.10.01**：通过转换 DMG 为 IMG 后解压提取精确的微信版本号（例如 `3.8.9.xx`）；在此之前无法获取后两位小版本号，曾通过日期后缀区分同一大版本下的小版本，下载早期版本时请注意自行判断。

---

## 相关项目

- [微信 Windows 64 位 3.0 版本存档](https://github.com/tom-snow/wechat-windows-versions)
- [微信 Windows 32 位 3.0 版本存档](https://github.com/tom-snow/wechat-windows-versions-x86)
- [微信 Mac 3.0 & 4.0 版本存档](https://github.com/zsbai/wechat-versions)（本仓库）

---

*如有问题或涉及侵权，请直接提交 Issue 告知。*
