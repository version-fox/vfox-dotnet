# 更新日志

[中文](changes.md) | [English](../changes.md)

记录每个版本中用户可感知的变化。拉取请求列表见 GitHub 的发布页面。

## Unreleased

- 存在 `nethost.h` 时，`vfox include-path dotnet` 和 `vfox lib-path dotnet` 现在会打印 SDK 的原生托管目录。仅运行时安装不报告目录（[#50](https://github.com/version-fox/vfox-dotnet/issues/50)）。
- `vfox link --detect dotnet` 现在会找到 Fedora 和 AlmaLinux 上由 `dnf` 安装到 `/usr/lib64/dotnet` 的 SDK。
- `vfox link --detect dotnet` 现在会在 Windows 的 `%LocalAppData%\mise\installs\dotnet` 下查找 SDK。vfox 会链接到以完整版本号命名的 mise 目录（如 `10.0.100`），切换 mise 的默认 SDK 后，已链接的版本保持不变。
- Windows 现在会选择 ZIP 包，避免 vfox 1.1.1 解压 .NET 11 的 tar.gz 包时遗漏 SDK 文件。如果已安装的 SDK 缺少文件，请先更新插件，再用相同的发行版本号依次运行 `vfox uninstall dotnet@<version>` 和 `vfox install dotnet@<version>`。
- `vfox search dotnet` 将所有稳定版本及其变体列在预览版本之前，使默认安装与 `latest` 保持一致。显式指定版本时仍可安装预览版。
- `vfox install` 现在能找到微软在 2.0 通道中列出的五个仅包含 SDK 的 2.1 版本（`2.1.100`、`2.1.102`、`2.1.103`、`2.1.104` 和 `2.1.201`）。

## 0.3.7 (2026-11-19)

- `vfox link --detect dotnet` 现在会找到 `dotnet-install.ps1` 默认安装的 SDK，位于 Windows 的 `%LocalAppData%\Microsoft\dotnet`。
- `vfox link --detect dotnet` 现在会找到 Homebrew 的 `dotnet` 和 `dotnet@<主版本>` formula 安装的 SDK，位于 Homebrew 前缀下 `opt` 目录中的 `libexec`。以前它搜索的是前缀下的 `share/dotnet`，而这些 formula 从不使用那里。
- `vfox link --detect` 显示的 `~/.dotnet` 来源在 Windows 上也标为 `dotnet-install.sh`。`~/.local/share/dotnet` 标为用户数据目录，因为两个安装脚本默认都不安装到那里。

## 0.3.6 (2026-11-19)

- 单独的主版本号（如 `dotnet@2`）现在会安装该主版本所有通道中最新的正式版。以前只查找微软发布索引中该主版本的第一个通道，因此 `dotnet@2` 安装的是 2.1.30，而更新的正式版 2.2.8 没有被选中。完整的通道（如 `dotnet@2.1`）仍然只选择该通道。
- .NET Core 2.0 的 ASP.NET Core Runtime 现在可以在 Linux 上列出并安装，例如 `dotnet@2.0.9-aspnetcore`。以前它会报 `not available for linux-x64`，因为微软把它发布为 `dotnet-hosting` 压缩包。2.0.6、2.0.7 和 2.0.9 会列出该包。2.0.3、2.0.5 和 2.0.8 的压缩包在微软的发布元数据中没有校验和，因此不会列出；其他 2.0 发行版在 Linux 上没有 ASP.NET Core Runtime。

## 0.3.5 (2026-11-18)

- 未知版本（如 `dotnet@8.0.999`）不再报告安装成功。以前 vfox 会记录一个没有版本号的安装，`vfox list dotnet` 显示 `no available version`。现在安装会失败，并给出包含版本号和平台的错误，例如 `dotnet version 8.0.999 is not available for linux-x64`。`latest` 在该平台没有任何发行版时，会失败并提示 `no dotnet release is available for linux-x64`。

## 0.3.4 (2026-11-18)

- 部分版本号（如 `dotnet@11.0`、`dotnet@11`）和 `latest` 现在选择最新的正式版。以前，排在正式版前面的预览版会被安装，`latest` 还会选中只有预览版的较新通道中的预览版。还没有正式版的通道仍会安装其最新的预览版；精确版本号的行为不变。

## 0.3.3 (2026-11-18)

- 修复 .NET 10 及更高版本的 `-runtime`：其 runtime 组件把 apphost 包排在运行时之前，因此
  `vfox install dotnet@<版本>-runtime` 会安装 apphost 包，且没有 `dotnet` 可执行文件。现在按文件名
  选择运行时压缩包，所有提供运行时的发布版本都会正确安装运行时。
- 修复列出版本或安装某个变体时出现的 `attempt to index local 'component'` 错误。发布元数据把部分组件
  写成 `null`，例如 1.0、1.1 和 2.0 通道的 ASP.NET Core Runtime。mise 把这个 `null` 读成无法索引的值，
  导致整个列表失败。现在会跳过为 `null` 的组件。
- 获取发布元数据失败时，列表现在会报错并给出 URL 和 HTTP 状态，不再悄悄漏掉该通道。以前最新通道
  获取失败时，`latest` 可能解析到更旧的 .NET，`vfox search` 也会返回不完整的列表而不报错。

## 0.3.2 (2026-11-17)

- 将最低支持的 vfox 版本提升至 1.1.0，与 SDK 检测钩子、CI 和 E2E 测试已使用的版本一致。
  使用旧版 vfox 的安装现在会收到升级提示。
- 刷新文档：修正发布工作流的历史与 E2E 超时说明、修复失效链接，并补全检测 SDK 的路径列表。

## 0.3.1 (2026-11-17)

- 通过版本后缀安装更小的发行版：`-runtime` 对应 .NET Runtime，`-aspnetcore` 对应
  ASP.NET Core Runtime；不带后缀时仍然安装完整 SDK。部分版本号（`8`、`8.0`）和 `latest`
  现在会解析为最新发布版本，并按版本组件边界匹配，因此 `8.0.3` 不会再选中 `8.0.34`。
- 中英文双语文档：两种语言的 README，以及版本、开发、E2E 测试和本更新日志的指南。
- 拉取请求和推送到 `main` 时自动运行检查：Lua 格式化（stylua）与诊断（lua-language-server）、
  工作流检查（actionlint）、许可证头检查（SkyWalking Eyes）、离线钩子测试（`vfox plugin test`），
  以及 Ubuntu 容器和 Windows 运行器上的端到端测试。
- 所有源码、构建和工作流文件都加上 Apache-2.0 许可证头，并通过 `.gitattributes` 统一使用 LF 换行。
- 新增 `opencode.jsonc`，显式放行推送以及创建、评论拉取请求。
- `vfox link --detect dotnet` 可以直接纳入机器上已有的 .NET SDK，无需再下载一份：包括系统目录、
  `~/.dotnet`、Homebrew、Scoop、asdf、mise、CI 运行器工具缓存以及 `DOTNET_ROOT`/`DOTNET_HOME`。
  找到的 SDK 以它携带的最新运行时命名。参见 [detect.md](detect.md)。
- 发布切换到共享的 `@v1` 可复用工作流：维护者通过 **Actions → Plugin → Run workflow** 发起发布，
  拉取请求只运行检查。

## 0.3.0 (2025-09-29)

- 版本信息改为从微软官方发布元数据读取，不再依赖其他来源；重写了版本检测与输出格式。
- 发布改用共享的 `plugin-manifest-action`，取代原先自写的 Lua manifest 任务；当时仍由版本标签和
  以 `Release v` 开头的拉取请求标题触发。

## 0.2.0 (2025-03-06)

- SDK 信息改用官方 .NET 发布接口，并增加了可用的版本通道。

## 0.1.1 (2024-04-01)

- CI 更新。

## 0.1.0 (2024-03-28)

- 插件首个版本，同时发布了 manifest。
