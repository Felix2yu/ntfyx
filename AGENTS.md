# AGENTS.md（ntfyx）

跨仓库契约以 `Felix2yu/.github` 为准，尤其是 `docs/repo-baseline.md`、`docs/makefile.md`、
`docs/dependabot.md`。本仓为上游 fork 客户端，除 apprise 外的 fork 仓也按该契约治理。

## 项目概览

ntfyx 是原生 macOS 推送客户端（Swift 6.4 / SwiftUI，需要 macOS 27 + Apple 芯片）：
订阅 ntfy 主题、展示富通知（SF Symbols 图标 / 图片 / 交互按钮）、自动执行脚本，
支持多服务器、Keychain 存凭据与 `serve` 后台菜单栏形态。Swift Package 管理依赖与构建，
无 Go 后端、无 Docker 镜像。

## 目录

- `Package.swift` / `Package.resolved`：Swift Package 声明与依赖锁定
- `Sources/NtfyxCore`：核心逻辑（连接、配置热重载、通知渲染与脚本触发）
- `Sources/ntfyx`、`Sources/ntfyxctl`：主应用与命令行工具
- `Tests/ntfyxCoreTests`：单元测试
- `Resources/`、`examples/`：图标资源与示例配置
- `tools/l10n_catalog.py`：本地化文案目录同步与校验；`tools/render-icon.swift` 图标渲染
- `.github/workflows/build.yml` / `release.yml`：自建 xcode-27 runner 的构建与发布
- `ARCHITECTURE.md`、`docs/`：架构与使用文档

## 命令

```bash
make build   # swift build
make dev     # swift run（等价 make run）
make test    # swift test
make lint    # swift build（编译期类型检查）
make fmt     # swift-format 格式化（未安装时跳过）
make clean   # swift package clean

python3 tools/l10n_catalog.py sync    # 新增文案后同步 key 表
python3 tools/l10n_catalog.py check   # 校验缺失翻译与占位符
```

本仓无 Dockerfile，`docker` 目标按 `NO_DOCKER` 登记豁免，发布走 GitHub Release。

## 约定与自查

- 依赖更新由 `.github/dependabot.yml` 管理（swift + github-actions，labels: dependencies）。
- `.editorconfig` / `.gitattributes` 与 `.github/templates/` 同步（`sync-format-baseline.py`）。
- `.gitignore` 覆盖完整基线块（AI/编辑器目录、系统垃圾、本地密钥）。
- 本地化改动：`l10n_catalog.py check` 与 `swift test` 的 `LocalizationTests` 都要过。
- 改动后自查：`swift build` → `swift test` → `l10n_catalog.py check`（涉及文案）。

## 不要做

- 不要把真实推送令牌、密钥或本机配置提交进仓库。
- 不要绕过 Keychain 改为明文存储凭据。
- 不要破坏 `serve` 后台形态与配置热重载的既有行为。
- 不要重写上游来源文件（本仓保留上游 LICENSE 与提交历史）。
