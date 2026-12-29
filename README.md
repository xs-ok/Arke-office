<p align="center"><img src="crates/app/assets/brand/arke.svg" width="96" alt="Arke-office 标志"></p>

<h1 align="center">Arke-office</h1>

<p align="center"><b>基于 Arke 的 Windows 文件管理器修改版</b><br>
面向中文办公场景和 Listary 工作流定制。</p>

<p align="center"><a href="https://github.com/xs-ok/Arke-office"><b>GitHub 仓库</b></a> · <a href="#本项目修改">本项目修改</a> · <a href="#构建">构建</a> · <a href="#许可证与上游">许可证与上游</a></p>

> 本项目是非官方修改版，基于 Koimsurai 的 Arke 0.15.2 修改，修改日期为 2026-12-29。它不是 Arke 官方项目，也不代表上游作者的认可或支持。

## 本项目修改

### Listary 集成与可配置热键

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

### 中文界面优先

- 本版本的人工维护重点是简体中文界面文案；新增设置项和项目说明以简体中文为准。
- 其他语言资源沿用上游现有内容，或在缺少条目时保留英文占位，后续不保证逐项维护。

## 上游功能

除上述定制内容外，Arke 的文件管理主体功能仍然保留，包括多标签与工作区、批量文件操作、文件搜索、预览、图片视图、暂存架和可自定义的右键菜单等。上游项目及其完整文档见 [Koimsurai/Arke](https://github.com/Koimsurai/Arke)。

## 当前版本与获取

- 当前代码基于 Arke 0.15.2。
- 本仓库目前没有发布 GitHub Releases，不能把上游 Arke 的下载链接当作本项目构建。
- 需要使用时，请从当前仓库源码构建，或使用维护者单独提供的安装版和便携版。

## 构建

需要 Windows 10 1809 或更高版本的 x64 系统、Rust 1.100.0 工具链以及 MSVC 构建工具。

```powershell
cargo build --release -p arke-app --bin arke
```

生成的可执行文件位于 `target\release\arke.exe`。

运行测试：

```powershell
cargo test --workspace --locked
```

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
