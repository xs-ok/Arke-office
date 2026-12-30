<p align="center"><img src="crates/app/assets/brand/arke.svg" width="96" alt="Arke-office 标志"></p>

<h1 align="center">Arke-office</h1>

<p align="center"><b>基于 Arke 的 Windows 文件管理器修改版</b><br>
面向中文办公场景和 Listary 工作流定制。</p>

<p align="center"><a href="https://github.com/xs-ok/Arke-office"><b>GitHub 仓库</b></a> · <a href="#当前版本与获取"><b>下载</b></a> · <a href="#本项目修改">本项目修改</a> · <a href="#构建">构建</a> · <a href="#许可证与上游">许可证与上游</a></p>

> 本项目是非官方修改版，基于 Koimsurai 的 Arke 0.15.2 修改，修改日期为 2026-12-30。它不是 Arke 官方项目，也不代表上游作者的认可或支持。

## Arke 与 Listary 配合使用

Arke 负责文件浏览、标签页、分栏和文件操作，Listary 负责快速搜索、启动文件，以及在 Windows 标准“打开”和“另存为”对话框中快速切换目录。两者配合有两条链路：

1. **在 Arke 中呼出 Listary 菜单**：在文件列表或主页的空白处双击时，Arke 向 Listary 6 发送“显示弹出菜单”热键。弹出菜单本身由 Listary 提供。
2. **在打开/另存为对话框中快速切换到 Arke 文件夹**：Listary 的 Arke 插件读取 Arke 当前打开的文件夹，并显示在 Quick Switch 列表中。点击该文件夹，或按 `Ctrl+G`，即可跳到 Arke 正在浏览的位置。双栏或多窗格时使用活动分栏的路径；主页、搜索结果和设置页面没有可提供的文件夹路径。

插件只负责让 Listary 识别 Arke 的文件夹和窗口，不提供“显示弹出菜单”的接口；因此需要同时安装插件，并让 Arke 与 Listary 使用相同的弹出菜单热键。

### 需要的软件和下载地址

| 组件 | 推荐版本 | 下载地址 | 说明 |
| --- | --- | --- | --- |
| Listary | 6.3.5.94 稳定版 | [官方下载页](https://www.listary.com/download) · [下载 6.3.5.94 稳定版](https://www.listary.com/download-completion?version=stable) · [中文官网下载页](https://www.listary.net/download) | 官方页面当前“Download for Windows”为 v6.3.5.94。**不要选择 Listary V7 Beta**，Listary 7 不再加载第三方 `FileAppPlugin`。 |
| Arke 插件 | wopermix 的 Arke Release，当前为 v0.1.1 | [插件仓库](https://github.com/wopermix/Listary.FileAppPlugin.Arke) · [最新 Release](https://github.com/wopermix/Listary.FileAppPlugin.Arke/releases/latest) · [单文件安装器 0.1.1](https://github.com/wopermix/Listary.FileAppPlugin.Arke/releases/download/v0.1.1/Arke-Listary-Setup-0.1.1.exe) · [手动安装 ZIP](https://github.com/wopermix/Listary.FileAppPlugin.Arke/releases/download/v0.1.1/Arke-Listary-Plugin-0.1.0.zip) | 插件由 wopermix 独立维护，非 Arke 或 Listary 官方组件。ZIP 内清单版本仍为 0.1.0，属于 v0.1.1 Release 的资产。 |

还需要 .NET Framework 4.8（Windows 10 1903及更新的系统自带）和 Windows 10/11 x64。本项目不随安装包分发 Listary 或插件，请从以上官方或插件仓库链接单独下载。

### 安装和启用插件

1. 安装并启动 Listary 6.3.5.94 稳定版。安装插件前，从系统托盘菜单完全退出 Listary。
2. 推荐运行单文件安装器 `Arke-Listary-Setup-0.1.1.exe`：它会处理插件文件并将 Listary 重新启动。Listary 位于 `C:\Program Files\Listary` 时，安装器可能需要管理员权限。
3. 也可以手动安装：下载手动安装 ZIP，解压后确认其中的 `Arke` 文件夹包含 `ListaryPluginManifest.json` 和插件 DLL，然后将整个 `Arke` 文件夹放到 Listary 安装目录的 `FileAppPlugins` 下。默认路径为 `C:\Program Files\Listary\FileAppPlugins\Arke\ListaryPluginManifest.json`。
4. 启动 Listary，打开“选项 → 集成”，勾选“Arke”。随后完全退出并重新启动 Listary，插件才会重新绑定。

如果“选项 → 集成”中没有 Arke：检查清单文件是否位于 `FileAppPlugins\Arke\ListaryPluginManifest.json`、是否勾选并重启了 Listary，以及安装的确实是 Listary 6 而不是 Listary 7。手动复制文件后如果插件仍未加载，可检查文件是否被 Windows 标记为“来自其他计算机”并解除阻止。

### 配置热键

1. 在 Arke 打开“设置 → 浏览”，将“双击空白处”设为“Listary菜单”。
2. 在同一行下方“Listary弹出菜单关联热键”配置框中录制热键；默认是 `Ctrl+Alt+M`。
3. 在 Listary 的“选项 → 热键 → 显示弹出菜单”中设置同一个热键。

两侧热键必须一致；在 Listary 中修改后，也要在 Arke 的配置框中重新录制。只有“双击空白处”选择“Listary菜单”时，Arke 才显示该热键配置框；改为其他行为时配置框隐藏，但已保存的热键仍保留。

### 配合使用方式

- **在 Arke 中呼出 Listary**：双击文件列表或主页的空白处，Listary 6 弹出搜索/启动菜单。卡片、最近文件、分组标题等交互元素不会被误判为空白。
- **从其他程序切换到 Arke 当前文件夹**：在任意使用 Windows 标准打开/另存为对话框的程序中，打开 Listary 的 Quick Switch 列表，找到标记为“文件夹名 (Arke)”的条目，点击即可切换，或按 `Ctrl+G` 跳转。保存对话框和打开对话框都支持。
- **切换前先让 Arke 打开目标文件夹**：插件读取 Arke 当前浏览的位置。双栏或多窗格时应先激活目标分栏；Arke 停留在主页、搜索结果或设置页时，Listary 无法提供一个可跳转的文件夹路径。

### 常见问题

- **弹出菜单能打开，但没有 Arke 文件夹条目**：检查插件是否已安装并启用、Listary 是否完全重启过，以及 Arke 是否正在浏览实际文件夹。
- **Quick Switch 里有其他程序但没有 Arke**：确认“选项 → 集成”中 Arke 已勾选；Listary 7 不支持该第三方插件，请改用 Listary 6 稳定版。
- **空白处双击没有弹出 Listary**：确认 Listary 6 正在运行，Arke 的“双击空白处”为“Listary菜单”，并且两侧热键一致。
- **插件问题反馈**：插件是 wopermix 的独立 MIT 项目，相关问题请反馈到[插件仓库](https://github.com/wopermix/Listary.FileAppPlugin.Arke/issues)，不要当作 Arke 或 Listary 官方问题。

## 本项目修改

### 系统图标与文件夹缩略图

- 在“设置 → 外观 → 文件图标”选择“系统图标”后，图标视图会为普通本地文件夹显示 Windows 带内容的文件夹图标。
- 该效果遵循现有缩略图门控：开启“显示缩略图”且图标为中等及以上时生效；列表视图不额外读取文件夹。
- 空文件夹或 Windows 读取失败时回退为普通系统文件夹图标；文件夹缩略图按修改时间缓存，新增或删除文件后会重新读取。
- 网络位置、云端占位文件夹、带自定义 `desktop.ini` 图标的文件夹、符号链接和快捷方式不会发起该请求。

### 中文多级路径搜索与搜索体验

- 搜索框中的 `/` 和 `\` 等价，中文输入法下无需切换即可输入路径分隔符。
- 多级路径查询中，最后一段之前的所有片段只匹配目录名，支持跨层查找，但后一个目录必须位于前一个匹配目录的子树内；最后一段同时匹配目录名和文件名，并检查最后匹配目录的整个子树。
- 仅目录名命中时只显示目录，不会自动带出其中名称不匹配的文件；目录及其子树中名称也命中的文件会一起显示。
- 直接包含优先、相似结果按需展开、`'` 精确匹配和中文全拼/首字母/简繁拼音规则保持不变，过滤器行为不变。
- 输入关键词后使用 `Ctrl+K`、`Ctrl+Shift+F`、`Alt+S` 切换搜索范围，或用 `Ctrl+F` 从其他范围切回当前文件夹时，不再全选已有查询；光标保持原位，便于继续追加关键词。快捷键没有改变范围时仍会全选，方便替换查询。

### Listary 集成与可配置热键

- 完整的 Listary 配合方案、插件安装步骤和下载链接见上文“Arke 与 Listary 配合使用”。
- 文件列表和主页的空白处双击可呼出 Listary 6 菜单；卡片、最近文件、分组标题等交互元素不会被误判为空白区域。
- 只有把“双击空白处”设置为“Listary菜单”时，设置页才会显示“Listary弹出菜单关联热键”配置框；选择其他行为时隐藏。
- 关联热键可以直接录制和显示，默认值为 `Ctrl+Alt+M`，发送时读取当前设置，不再使用固定热键。
- 需要 Listary 6 正在运行，并配合 Arke-Listary 插件使用；Listary 7 不再加载该插件。

### 状态图标方案

- 新增“显示云同步状态”开关。关闭后只隐藏 Arke 自己绘制的云同步状态徽标。
- 坚果云的 Shell 叠加图标、Git/Subversion 状态以及“显示状态标记”开关不受影响，避免误隐藏其他程序的状态标记。

### 同名文件默认处理方式

- 新增“设置 → 文件操作 → 复制和移动 → 同名文件默认处理方式”，可选“两者都保留”“替换”或“跳过”。
- 冲突弹窗中每个可处理的条目会按设置预选；不能替换的情况（例如文件遇到同名文件夹）自动使用“两者都保留”。
- 弹窗仍然保留，需要用户确认后继续，不会自动执行覆盖、跳过或其他文件操作。

### 空白处右键的独立“新建文件夹”

- 在文件列表空白处右键时，一级菜单新增独立的“新建文件夹”项，可以直接创建文件夹，不必进入“新建”子菜单。
- 该项目与“新建”子菜单分开管理，可在“设置 → 右键菜单 → 自定义菜单顺序”中拖动或隐藏。
- 隐藏一级“新建文件夹”不会改变“新建”子菜单；其中仍保留“文件夹(F) Ctrl+Shift+N”、快捷方式和其他文件类型的入口。

### 安装器高 DPI 适配

- 修复高 DPI 显示缩放下，安装程序任务列表和完成页运行列表复选框被裁切的问题。

### 中文界面优先

- 本版本的人工维护重点是简体中文界面文案；新增设置项和项目说明以简体中文为准。
- 其他语言资源沿用上游现有内容，或在缺少条目时保留英文占位，后续不保证逐项维护。

## 上游功能

除上述定制内容外，Arke 的文件管理主体功能仍然保留，包括多标签与工作区、批量文件操作、文件搜索、预览、图片视图、暂存架和可自定义的右键菜单等。上游项目及其完整文档见 [Koimsurai/Arke](https://github.com/Koimsurai/Arke)。

## 当前版本与获取

- 当前代码基于 Arke 0.15.2。
- 最新发布：[Arke-office 0.15.2](https://github.com/xs-ok/Arke-office/releases/tag/v0.15.2)。Release 说明列出了本项目相对上游的主要修改。
- 安装版：[Arke-office-0.15.2-Setup.exe](https://github.com/xs-ok/Arke-office/releases/download/v0.15.2/Arke-office-0.15.2-Setup.exe)
- 便携版：[Arke-office-0.15.2-Portable.exe](https://github.com/xs-ok/Arke-office/releases/download/v0.15.2/Arke-office-0.15.2-Portable.exe)
- SHA-256 校验文件：[SHA256SUMS-0.15.2.txt](https://github.com/xs-ok/Arke-office/releases/download/v0.15.2/SHA256SUMS-0.15.2.txt)
- 安装版 SHA-256：`A8E3D1FF0AA4927F55CF507C0A8479CB4D499A9314ED71F7E10921223B7C8372`
- 便携版 SHA-256：`704E2B75BB22EBCCE599820EC56326CBBA6200C5C3F128AE9A683F1300D7B6E8`

## 构建

需要 Windows 10 1809 或更高版本的 x64 系统、Rust 1.100.0 工具链以及 MSVC 构建工具。

```powershell
cargo build --release -p arke-app --bin arke
```

生成的可执行文件位于 `target\release\arke.exe`。

完整测试使用与项目CI一致的 `cargo-nextest`，每个测试在独立进程中运行：

```powershell
cargo nextest run --locked --workspace --profile ci
```

如果本机尚未安装 `cargo-nextest`，可先执行 `cargo install cargo-nextest --locked`。单独调试某一个测试时仍可使用 `cargo test -p arke-app --lib <测试名>`；不要用普通的 `cargo test --workspace` 代替完整测试，部分界面测试共享进程级全局状态，会产生并发假失败。

## 许可证与上游

本项目基于 [Koimsurai/Arke](https://github.com/Koimsurai/Arke) 修改，按照 AGPL-3.0-only 许可证提供。原始版权归原作者所有：

```text
Copyright (C) 2026 Koimsurai
```

- 本项目源代码：https://github.com/xs-ok/Arke-office
- 上游项目：https://github.com/Koimsurai/Arke
- 许可证全文：[LICENSE](LICENSE)
- 原作者声明与附加条款：[NOTICE](NOTICE)
- 名称与标志使用说明：[TRADEMARK.md](TRADEMARK.md)
- 第三方组件声明：[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) · [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md)

本项目的修改由本项目维护者负责；Arke 的名称、标志和原始代码仍然属于原作者。对外发布修改版时，请同时遵守 [NOTICE](NOTICE) 和 [TRADEMARK.md](TRADEMARK.md)。
