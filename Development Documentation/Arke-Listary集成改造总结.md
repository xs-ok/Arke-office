# Arke定制改造开发经验总结

更新日期：2026-12-30

文件名沿用最早的`Arke-Listary集成改造总结.md`。内容保留Listary空白双击及可配置弹出菜单热键、状态图标方案B、同名文件默认处理方式的实现笔记；后续独立“新建文件夹”、关于页/中文README、黄色图标、nextest测试、中文多级路径搜索、系统图标文件夹缩略图、高DPI安装器修复和打包修复见[开发记录与踩坑总结.md](开发记录与踩坑总结.md)、[中文多级路径搜索修复总结.md](中文多级路径搜索修复总结.md)。当前操作入口和最新包见[使用说明.md](使用说明.md)。

仓库：`D:\GitCode\Arke-office`

上游基线：`00edfa5389300ec144a1b2aa86dfda242087c554`，版本`0.15.2`。

本次打包基线：`b2f255d3`（`放宽文件监听测试在全量并发下的重试`）；正式发布标签：`v0.15.2`。

本目录从`95486784`提交起纳入Git版本库；此前它被`.gitignore`忽略，开发文档的增删改不会出现在`git status`中。

## 一、仓库里有哪些定制改动

| 修改集 | 当前状态 | 主要内容 |
| --- | --- | --- |
| Listary与状态图标 | 已提交`14e6b6a7` | 文件列表和主页空白双击呼出Listary；状态图标方案B的“显示云同步状态”开关 |
| 开发目录忽略规则 | 已提交`11fe6d4f`，后续在`f3cc340a`扩展，本次移除了`/Development Documentation`规则 | `.gitignore`增加本机忽略规则，不是功能必需；本次将开发文档、脚本、补丁、素材和旧包入库 |
| 同名文件默认处理方式 | 已提交`a1e87160` | “设置→文件操作→复制和移动→同名文件默认处理方式”，冲突弹窗按设置预选 |
| Listary弹出菜单关联热键 | 已提交`4ce221b4` | 设置页条件显示的热键配置框，可录入并显示当前快捷键；发送逻辑读取设置 |
| 空白处独立“新建文件夹” | 已提交`c19f90f9` | 空白处右键一级菜单新增可自定义的“新建文件夹”，保留“新建”子菜单 |
| 关于页与中文README | 已提交`c69308f5` | 关于页改为Arke-office项目说明；README只保留中文并突出项目修改 |
| 更新日志恢复 | 已提交`fc2f132f` | 恢复`build.rs`需要的`CHANGELOG.md`、`CHANGELOG.zh-CN.md`、`CHANGELOG.zh-TW.md` |
| 黄色品牌图标 | 已提交`47728e50` | 两份SVG改为Win11黄色主题，重新生成ICO、PNG、安装器向导图和Linux图标 |
| 测试与打包修复 | 已提交`a4b4d010` | 适配独立“新建文件夹”的旧测试、单份README检查、CJK排序测试、Windows PDF尺寸 |
| 中文多级路径搜索 | 已提交`95486784` | `path_match.rs`统一拆分和目录链匹配；整机索引与子目录搜索均支持`/`、`\`、跨层目录、末段整棵子树匹配、精确/相似/拼音 |
| 开发文档入库 | 已提交`95486784` | 移除`Development Documentation`忽略规则，纳入文档、脚本、补丁、图标素材、快照和旧安装包 |

当前最新提交以`git log -1`为准。后续新增提交、当前构建、最新桌面交付包、nextest完整测试流程和全部踩坑见[开发记录与踩坑总结.md](开发记录与踩坑总结.md)与[使用说明.md](使用说明.md)。本文件第二节的补丁和源码快照以及第四至七节的实现笔记保留早期迁移基线的历史范围，不包含`c19f90f9`之后新增的功能和修复。

## 二、目录资料与验证

### 补丁

| 文件 | 范围 | 文件数 | SHA-256 |
| --- | --- | --- | --- |
| [Arke-Listary集成改造.patch](Arke-Listary集成改造.patch) | `git diff 00edfa53 14e6b6a7`，Listary与状态图标 | 15 | `EDAE00A70A47DC4073A4230F4AA59166FE3E1BEBEE746648B4154C7482B1B7AD` |
| [同名文件默认处理方式.patch](同名文件默认处理方式.patch) | `git diff 11fe6d4f a1e87160`，同名冲突默认处理提交 | 10 | `C22B5EAC6ECB9E335EFA1C939069900962FBDA7698969ACF8F705B9CFE33138B` |
| [Listary热键配置.patch](Listary热键配置.patch) | `git diff HEAD`，当前未提交的Listary关联热键功能 | 11 | `6358C69C760D9C00D2FFC382D5B434AD1182770F692813ED954C0925B5703A75` |
| [Arke定制完整改动.patch](Arke定制完整改动.patch) | `git diff 00edfa53`，从上游基线到当前工作区，含`.gitignore` | 23 | `A73D7D1885F96922F7F51358E59D1A10A9F7627D3EEC4497FED2A89B89A54510` |

验证结果：

- `Arke-Listary集成改造.patch`与`git diff 00edfa53 14e6b6a7`逐字节一致。
- 在临时工作树检出的`00edfa53`上应用完整补丁，23个文件全部还原，逐个SHA-256与快照清单一致，`git status --porcelain`显示23个变化。
- 在同一基线上依次应用`Arke-Listary集成改造.patch`、`同名文件默认处理方式.patch`和`Listary热键配置.patch`，22个源码文件全部还原，逐个哈希一致。`.gitignore`是本地忽略规则，不在三步功能补丁内，功能迁移可以不带它。
- 在当前`HEAD`（`a1e87160`）上单独应用`Listary热键配置.patch`，11个文件全部还原，逐个哈希与快照一致；该补丁和完整补丁都通过`git apply --check --reverse --whitespace=error-all`的反向匹配检查。
- 应用补丁后，新增的`listary.rs`和`tests/listary_hotkey.rs`会以未跟踪文件出现，普通`git diff --name-only`不会列出它们；统计完整改动量要用`git status --porcelain`或逐个比对快照哈希。

### 源码快照

[自00edfa53以来修改文件](自00edfa53以来修改文件/)保存相对`00edfa53`改变的全部23个文件，包含：

- 已提交的Listary与状态图标代码、同名冲突默认处理代码；
- 已提交的`.gitignore`本地忽略规则；
- 当前未提交的Listary弹出菜单关联热键配置。

目录保留仓库相对路径，完整文件内容与当前工作区一致，不是diff。同目录中的[文件清单](自00edfa53以来修改文件/文件清单.txt)记录了基线、HEAD、快照时间、每个文件的状态、大小和SHA-256。

原`未提交代码`目录已经被这个基线快照替代；它不再是“当前未提交”的快照，因为其中的Listary改动现在已经提交到`14e6b6a7`。

### 历史文件

- `Arke-0.15.2-Listary-Portable.exe`、`Arke-0.15.2-Listary-Setup.exe`是2026-12-29凌晨的旧构建快照，不含同名文件默认处理方式和可配置热键，也不是当前安装版。保留它们只为追溯旧产物；迁移源码时以补丁和`自00edfa53以来修改文件`为准。
- [使用说明.md](使用说明.md)记录当前定制版的功能、配置和常用入口。

## 三、应用到主线时怎么做

### 情况一：主线仍是`00edfa53`，想要一次性得到完整定制版

```powershell
git apply --check --whitespace=error-all 'D:\GitCode\Arke-office\Development Documentation\Arke定制完整改动.patch'
git apply --whitespace=error-all 'D:\GitCode\Arke-office\Development Documentation\Arke定制完整改动.patch'
```

完整补丁包含`.gitignore`的本地规则；如果不需要忽略`Development Documentation`，可以应用后只还原`.gitignore`，不影响任何功能。该忽略规则已在`95486784`提交移除，这里描述的是历史补丁中的状态。

### 情况二：想按功能理解或分步移植

```powershell
git apply --whitespace=error-all 'D:\GitCode\Arke-office\Development Documentation\Arke-Listary集成改造.patch'
git apply --whitespace=error-all 'D:\GitCode\Arke-office\Development Documentation\同名文件默认处理方式.patch'
git apply --whitespace=error-all 'D:\GitCode\Arke-office\Development Documentation\Listary热键配置.patch'
```

第一步得到Listary与状态图标，第二步得到同名文件默认处理方式，第三步得到可配置的Listary关联热键。第二步补丁的提交基点是`11fe6d4f`，第三步补丁的提交基点是`a1e87160`，因此按此顺序在同一个工作区上应用；第三步补丁中的部分上下文依赖前两步。如果主线没有这三步对应的历史，需要先处理`Choice`、`settings.rs`等文件差异。

### 情况三：补丁因主线变化不能直接应用

以`自00edfa53以来修改文件`为参照，逐文件对照实现。优先保留上游的新结构，不要把旧文件整份覆盖到新版主线。重点检查的符号：

- `DoubleClickEmpty`、`double_click_empty`、`double_click_up`；
- `listary::show_menu(hotkey: &str)`、`listary_hotkey`、`LISTARY_MENU_HOTKEY`（旧的固定常量，当前实现已删除）、`platform::hotkey::press`；
- `HomePage`、`home-scroll`、`capture_any_mouse_down`、`on_page_mouse_down`；
- `DisplayPrefs`、`CloudMarks::Unread`、`states_of`、`status_marks`；
- `Choice`、`conflict_default`、`conflict_dialog`里的初始选择；
- 设置页`files.rs`、`registry.rs`与`settings_panel.rs`、`settings/read.rs`字段清单、`settings.yml`文案；
- `listary_hotkey_focus`、`listary_hotkey_recording`、`intercept_keystrokes`、`commands::assignable`与`commands::chord_of`。

如果上游新增了`Settings`字段，`settings/read.rs`的`settings!`宏会因字段清单不全直接编译失败，这是有意设计的编译期保护。

迁移完成后：

1. 用Rust 1.100.0构建`cargo build --release -p arke-app --bin arke`。
2. 运行新增测试和全语言检查。
3. 确认文件列表/主页空白双击、状态图标、同名冲突弹窗和Listary热键设置四个入口。
4. 重新导出补丁和源码快照，更新本总结。

## 四、Listary与状态图标实现笔记

这部分对应提交`14e6b6a7`，完整差异看[Arke-Listary集成改造.patch](Arke-Listary集成改造.patch)。

### 1. 依赖结论

- Listary使用6.3.5.94，安装在`C:\Program Files\Listary`。
- Listary设置位于`%APPDATA%\Listary\UserProfile\Settings\Preferences.json`，其中`Hotkey.ShowPopupMenu = 845`对应`Ctrl+Alt+M`。
- Listary 7不再加载第三方`FileAppPlugin`，Quick Switch和Arke插件相关能力仍需Listary 6。
- 插件目录为`C:\Program Files\Listary\FileAppPlugins\Arke`。该插件只把Arke当前文件夹提供给Listary，不提供“弹出菜单”接口，所以需要Arke自己发送热键。
- 提交`14e6b6a7`当时的Arke热键硬编码为`ctrl-alt-m`，修改Listary热键时要同步改`crates/app/src/listary.rs`。当前工作区已改为设置项`listary_hotkey`，默认值仍为`ctrl-alt-m`，但运行时读取用户配置；实现见第六节。

### 2. 设置模型和旧值迁移

- `settings.rs`新增：

```rust
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub(crate) enum DoubleClickEmpty {
    #[default]
    None,
    Up,
    Listary,
}
```

- `double_click_up: bool`替换为`double_click_empty: DoubleClickEmpty`，默认`None`。
- `settings/read.rs`读取前用`keys.remove("double_click_up")`迁移旧值：只有没有新键且旧值为`true`才变成`Up`；旧键不进入`other`，后续保存时自然移除。
- `settings!`宏中把`double_click_empty`加进`lenient`列表，使未知字符串回退到默认值。
- 迁移测试：`settings::tests::the_empty_space_click_reads_the_old_switch_and_the_choices`。

### 3. 公共Listary模块与Windows热键

文件：`crates/app/src/listary.rs`

提交`14e6b6a7`当时的实现如下；当前工作区已改为`show_menu(hotkey: &str)`，见第六节。

```rust
use crate::platform::hotkey::{Chord, press};

const LISTARY_MENU_HOTKEY: &str = "ctrl-alt-m";

pub(crate) fn show_menu() {
    let Some(chord) = Chord::parse(LISTARY_MENU_HOTKEY) else {
        log::warn!("Listary menu hotkey {LISTARY_MENU_HOTKEY} is not a key chord");
        return;
    };
    if !press(&chord) {
        log::warn!("could not send Listary menu hotkey {LISTARY_MENU_HOTKEY}");
    }
}
```

- `lib.rs`增加`mod listary;`。
- `crates/platform/src/windows/hotkey.rs`新增`press(chord: &Chord) -> bool`，通过`SendInput`按修饰键、目标键、再逆序释放，并核对Windows接受的输入数量。
- `crates/app/src/platform/hotkey.rs`做平台导出，非Windows为返回`false`的桩。

### 4. 文件列表和主页的空白双击

- 文件列表的`explorer/view/list.rs`继续用原有的`this.press.twice_on_empty(is_double_click(e.click_count))`；命中后按设置执行`None`、`Up`或`Listary`。初始提交的`Listary`分支调用`crate::listary::show_menu()`；当前工作区已改为读取`listary_hotkey`并传入`show_menu(&hotkey)`，主页也做同样读取。
- 主页的`home.rs`新增`empty_click: Option<Instant>`和`item_press_at: Option<Instant>`两个状态。
- 推荐的结构是“交互元素在捕获阶段标记，根节点在冒泡阶段判断”，**不要阻止冒泡**：
  - `on_item_mouse_down`捕获到左键时记录`item_press_at`并清除`empty_click`；
  - 根节点`home-scroll`订阅`on_page_mouse_down`；
  - 根节点发现最近100 ms内按在交互元素上就直接返回；
  - 只有双击计数符合且上次空白按下在1秒内，才按设置决定是否调用`show_menu()`；
  - 主页的`Up`和`None`不执行动作。
- 需要在捕获阶段标记的位置包括分组标题、最近文件行、所有卡片，以及“所有部分都隐藏”时的设置按钮。
- 根节点仍有`track_focus`。不能用`stop_propagation()`拦截卡片，否则会破坏页面自动聚焦和工作区的父级监听。
- 验证要点：Listary弹窗属于`Listary.exe`的独立无标题顶层窗口，不在Arke窗口截图里。应检查前台窗口所属进程，或读取该弹窗的UI Automation树。不要只看Arke截图判断是否弹出。

### 5. 状态图标方案B

- `Settings`新增`show_cloud_status: bool`，默认`true`，保留上游默认行为；`settings/read.rs`的`plain`列表加入该字段。
- `explorer.rs`的`DisplayPrefs`新增并同步`show_cloud_status`。
- `explorer/view/decor.rs`：
  - `marks()`和`hit_icons()`在关闭时用`CloudMarks::Unread`，不生成Arke自己的云徽标；
  - `states_of()`只在开关开启时统计云状态，锁图标仍要统计，避免宽度计算错误；
  - `status_marks`语义不变，继续控制Git/Subversion状态和其他程序的Shell叠加图标。
- 设置界面在“设置→浏览→显示”，行ID为`show-cloud-status`，图标`Icon::Cloud`，文案键为`settings.show_cloud_status`，17种语言都补齐。
- 结果：`E:\文件\编程资料\AI Code`只保留坚果云的Shell叠加勾；`D:\GitCode`的Git状态仍显示。
- 当前用户设置：`status_marks = true`、`show_cloud_status = false`。

## 五、同名文件默认处理方式实现笔记

这部分已提交为`a1e87160`，对应[同名文件默认处理方式.patch](同名文件默认处理方式.patch)。

### 1. 数据模型

文件：`crates/app/src/explorer/conflicts.rs`

- 直接复用冲突弹窗已有的三选一枚举，给它增加`Default`和`serde`：

```rust
#[derive(
    Clone, Copy, Debug, Default, PartialEq, Eq, Hash, serde::Serialize, serde::Deserialize,
)]
#[serde(rename_all = "snake_case")]
pub(crate) enum Choice {
    #[default]
    KeepBoth,
    Replace,
    Skip,
}
```

- 之前`explorer.rs`里的`pub(crate) use conflicts::Choice;`带`#[cfg(test)]`，只供测试使用；设置模块和设置页需要在正式构建里访问它，所以必须去掉`#[cfg(test)]`。这是本轮唯一的可见性修正。

### 2. 设置字段

文件：`crates/app/src/settings.rs`、`settings/read.rs`

- `Settings`新增：

```rust
/// What each name conflict starts chosen as in the conflict dialog. A conflict that can't
/// allow the choice (Replace for a file against a folder) starts as Keep both.
pub(crate) conflict_default: crate::explorer::Choice,
```

- 默认值是`Choice::KeepBoth`，保留原来的默认行为。
- `conflict_default`放进`settings/read.rs`的`lenient`列表，而不是`plain`。枚举设置遇到后续版本的新值时回退到默认，不把未知值当成错误。
- 设置解析测试：`settings::tests::the_conflict_default_reads_the_three_choices`，覆盖`replace`、`skip`和未知值回退。

### 3. 冲突弹窗初始选择

文件：`crates/app/src/explorer/conflict_dialog.rs`

- 每次真正打开一个冲突弹窗前读取设置，按每个冲突的实际能力生成初始选择：

```rust
let preferred = crate::settings::SettingsStore::global(cx)
    .read(cx)
    .settings
    .conflict_default;
let choices = ask
    .scan
    .conflicts
    .iter()
    .map(|conflict| {
        if conflict.allows(preferred) {
            preferred
        } else {
            Choice::KeepBoth
        }
    })
    .collect();
```

- 对文件对文件的冲突，`Replace`可用；文件遇到文件夹、链接或同一操作内的其他项目时，`conflict.allows(Replace)`为假，该项自动初始化为“保留两者”。
- 这只改变首次打开时的选择，不取消弹窗，也不自动继续。键盘默认仍在“继续”，用户按Enter会应用当前预选项；仍可按左右键、1/2/3、Ctrl+1/2/3或顶部“全部”按钮修改。
- 不要在这里把所有项直接写成设置值却不检查`allows()`；否则不可替换的项目会显示无效选择。

### 4. 设置界面

- `workspace/settings_panel/files.rs`新增：
  - `conflict_default_options()`：返回`[KeepBoth, Replace, Skip]`，文案复用已有的`conflict.keep_both`、`conflict.replace`、`conflict.skip`；
  - `conflict_default()`：用`card(...)`加`choice("conflict-default", ...)`绘制下拉，图标用`Icon::Warning`。
- `workspace/settings_panel/registry.rs`在`(P::FileOps, G::Copy, 35)`插入行，位于“队列同盘”和“验证复制”之间，搜索词包含`conflict`、`same name`、`name conflict`、`overwrite`、`replace`、`skip`。
- 页面归属：设置→文件操作→复制和移动→同名文件默认处理方式。
- `locales/settings.yml`新增`settings.conflict_default`，17种语言补齐；中文为“同名文件默认处理方式”。
- `tests/settings_search.rs`的页面5搜索表加入`settings.conflict_default`。

### 5. 测试

新增并通过：

```text
settings::tests::the_conflict_default_reads_the_three_choices
tests::conflicts::the_conflict_default_replace_is_preselected_where_it_is_offered
tests::conflicts::the_conflict_default_skip_is_preselected_for_every_conflict
tests::source_checks::ui_text_comes_from_locales
tests::conflicts::each_rows_choice_reaches_the_engine
```

- Replace测试用混合冲突验证：文件对文件预选Replace，文件对文件夹回退KeepBoth；随后按Enter，副本引擎收到Replace结果。
- Skip测试验证所有冲突都能预选Skip，然后用Esc退出，操作不执行。
- 未使用真实UI手工点开新设置页面；设置行通过编译、搜索表和对话框自动化测试覆盖。需要真实界面验证时，打开安装版“设置→文件操作”查看。

## 六、Listary弹出菜单关联热键实现笔记

这部分是当前未提交改动，对应[Listary热键配置.patch](Listary热键配置.patch)。目标：仅当“双击空白处”选择“Listary菜单”时，才在下方显示“Listary弹出菜单关联热键”配置框；配置框显示当前快捷键并可录制新值；真正发送时读取该配置，不再使用固定常量；选择其他行为时隐藏配置框。

### 1. 设置模型和默认值

- `settings.rs`的`Settings`新增：

```rust
/// Listary's popup-menu hotkey, sent when empty space is double-clicked with
/// [`DoubleClickEmpty::Listary`]. Stored in the shortcut spelling (`ctrl-alt-m`).
pub(crate) listary_hotkey: String,
```

- `Settings::default()`给`listary_hotkey`赋值为`"ctrl-alt-m"`。这是升级兼容的默认值，不是运行时发送常量；设置文件已有其他值时读取并使用其他值。
- `settings/read.rs`的`settings!`宏`plain`列表加入`listary_hotkey`，让字符串设置随其他设置读取、保存和导入。
- `listary_hotkey`不是枚举，未知或损坏的字符串由发送前解析失败并记录警告，界面录制的值则保证是有效可发送组合键。
- 解析与保存回读测试：`settings::tests::the_listary_hotkey_defaults_and_round_trips`。

### 2. 发送逻辑读取设置

文件：`crates/app/src/listary.rs`

```rust
pub(crate) fn show_menu(hotkey: &str) {
    let Some(chord) = Chord::parse(hotkey) else {
        log::warn!("Listary menu hotkey {hotkey} is not a key chord");
        return;
    };
    if !press(&chord) {
        log::warn!("could not send Listary menu hotkey {hotkey}");
    }
}
```

- 删除固定常量`LISTARY_MENU_HOTKEY`；函数参数由设置值提供。
- 两处入口读取当前设置后调用：
  - 文件列表`explorer/view/list.rs`：读取`double_click_empty`和`listary_hotkey`，命中Listary时传`&hotkey`；
  - 主页`home.rs`：命中Listary时传当前读到的`listary_hotkey`。
- 原有Windows实现仍通过`platform::hotkey::press`发送；非Windows仍为返回`false`的桩。

### 3. 设置页的条件子行

文件：`workspace/settings_panel/registry.rs`

- 在“浏览→点击”组、顺序50的`double-click-empty`之后插入顺序55的`listary-hotkey`子行：

```rust
Row::new(
    (P::Browsing, G::Clicking, 55),
    "listary-hotkey",
    "settings.listary_hotkey",
    files::listary_hotkey,
)
.sub()
.when(|p| p.s.double_click_empty == DoubleClickEmpty::Listary)
.words(&["listary", "hotkey", "shortcut", "key"])
.holds(private!(listary_hotkey, |s| s.listary_hotkey.clone().into())),
```

- `.sub()`让它折进上一行的卡片；`.when(...)`控制只在Listary菜单被选中时绘制。
- `.holds(private!(...))`让该设置参与“已修改”标记、单行还原和重置菜单，同时不把字符串放进问题报告。
- 关键点：隐藏子行不会影响后面的普通行；`draw_row`在`.when`不成立时直接返回`None`。

### 4. 配置框与快捷键录制

文件：`workspace/settings_panel/files.rs`、`workspace/settings_panel.rs`

- `files::listary_hotkey`绘制配置框：
  - 录制中显示`t!("shortcuts.press")`（“请按下按键（Esc 取消）”）；
  - 平时用`crate::commands::display(&p.s.listary_hotkey, cx)`显示当前组合键，例如`Ctrl+Alt+M`；显示使用当前键盘布局；
  - `field_frame`提供输入框外观，宽高与命令输入框相近；焦点和录制态使用强调边框。
- 自定义框使用`stateful div`加`.key_stop()`、`.track_focus(...)`、`.a11y_row_button(...)`，支持鼠标点击、Tab到达以及Enter或Space开始录制。
- `SettingsPanel`保存：
  - `listary_hotkey_focus: FocusHandle`；
  - `listary_hotkey_recording: Option<Subscription>`。
- 开始录制时用`cx.intercept_keystrokes`先于窗口快捷键接住键盘，返回的订阅保存在`Option<Subscription>`中；录制结束、失焦、点击框外或切换设置类别时把订阅丢掉，即恢复快捷键正常分发。`Option`本身既是录制状态，也是取消机制。
- 按键处理：
  - 无修饰的Esc取消，配置框恢复显示原快捷键；
  - 用`commands::assignable(key)`过滤裸字母等不适合作为快捷键的按键；
  - 用`commands::chord_of(key)`得到规范存储形式（如`ctrl-alt-n`）；
  - 用`Chord::parse(&chord)`确认平台能解析和发送；
  - 保存通过`rows::set(cx, |s| s.listary_hotkey = chord)`立即应用并触发自动保存。
- 录制复用普通命令快捷键的可发送规则（Ctrl/Alt/Win组合、功能键、Delete、Backspace、Tab等）；这里不和Arke命令做冲突检查，因为它是发给Listary的外部热键。
- 设置标题在`locales/settings.yml`新增`settings.listary_hotkey`，17种语言全部补齐；简体中文固定为“Listary弹出菜单关联热键”。
- 旧的固定键`ctrl-alt-m`只作为默认值保留；如果Listary 6中修改了“显示弹出菜单”热键，应在本配置框录入相同组合键。

### 5. 测试与验证

本轮通过：

```text
settings::tests::the_listary_hotkey_defaults_and_round_trips
tests::listary_hotkey::the_listary_hotkey_is_shown_recorded_and_hidden
tests::source_checks::ui_text_comes_from_locales
workspace::settings_panel::registry::tests::rows_are_declared_in_the_order_drawn
tests::conflicts::the_conflict_default_replace_is_preselected_where_it_is_offered
tests::conflicts::the_conflict_default_skip_is_preselected_for_every_conflict
tests::conflicts::each_rows_choice_reaches_the_engine
```

- 界面测试通过AccessKit读取和点击控件，不依赖仅调试构建可用的`debug_bounds`，因此可以在`cargo test --release`下运行。
- `the_listary_hotkey_is_shown_recorded_and_hidden`验证：选择Listary时配置框出现并显示`Ctrl+Alt+M`；无障碍点击后进入等待；裸`u`被忽略且不改变值；Esc取消；Enter重新开始；录制`ctrl-alt-n`后设置变为`ctrl-alt-n`并显示`Ctrl+Alt+N`；选择“返回上一级”或“不操作”时配置框消失；再次选择Listary时显示已保存的新值。
- 自动化没有实际触发Listary 6弹窗；真实使用时发送仍依赖Windows的`SendInput`和Listary当前热键设置。验证方式与旧Listary功能相同：检查`Listary.exe`的无标题顶层窗口或UI Automation，不要只看Arke窗口。

## 七、用户级配置（不属于源码改动）

这些是Arke现有功能配置，不需要写进补丁，但本机已经启用：

- 双击空白处呼出Listary：`double_click_empty = "listary"`。
- Listary弹出菜单关联热键：设置文件尚未写入`listary_hotkey`，因此按默认`ctrl-alt-m`生效；首次在设置页录制后写入。
- 方案B：`status_marks = true`、`show_cloud_status = false`。
- 同名文件默认处理方式：`conflict_default = "replace"`。
- 外部快速预览：通过QuickLook命名管道。

QuickLook 4.5.0配置：

```text
快速预览用的预览程序：
pipe:\\.\pipe\QuickLook.App.Pipe.{sid} QuickLook.App.PipeMessages.Toggle|{file} || "C:\Users\10286\AppData\Local\Programs\QuickLook\QuickLook.exe" {file}

选择改变时发送的消息：
QuickLook.App.PipeMessages.Switch|{file}
```

- `{sid}`和`{file}`是Arke占位符。
- `Switch`必须带完整的`QuickLook.App.PipeMessages.`前缀，截图里的占位文案`Switch|{file}`只是示例，直接使用不会被QuickLook识别。
- QuickLook的管道读取循环要求客户端写完一行再断开。排查时如果只连接管道不写完整消息就关闭，QuickLook 4.5.0的监听任务可能异常退出；随后Arke的管道消息会失败并反复启动备用QuickLook进程。本次已重启QuickLook恢复，并实测`Toggle`打开、`Switch`切换、`Close`关闭都有效。
- `external_preview`和`external_preview_switch`当前值为空时，Space使用Arke自带预览；填上以上配置后，本地文件交给QuickLook，远程位置和压缩包等仍由Arke自己预览。

当前用户设置文件：`C:\Users\10286\AppData\Roaming\Arke\settings.json`。

最新设置导出：`E:\文档\自定义 Office 模板\软件配置、数据备份\Arke 设置 2026-12-29.json`，导出时间12:36:14。当时包含全部自定义设置；之后Arke又写入了`menu_pin_owners`、`menu_pin_types`、`menu_pin_seen`等菜单固定状态，而且新增的`listary_hotkey`当时尚未实现，所以这份导出不是完整的最新备份。Listary、状态图标、冲突默认值和QuickLook配置都在其中；导入或替换前建议用新版本重新导出。

## 八、构建与验证环境

> 2026-12-29晚间更新：完整测试已改用`cargo-nextest`（`cargo nextest run --locked --workspace --profile ci`），当前完整测试5695项全部通过。下面的最小工具链、旧`cargo test`命令、旧构建时间和哈希是早期排查记录；当前流程和环境以[开发记录与踩坑总结.md](开发记录与踩坑总结.md)为准。

### 工具链

- Rust要求1.100.0，项目`rust-toolchain.toml`固定`channel = "1.100.0"`并声明了`rustfmt`、`clippy`、`rust-src`、`rust-analyzer`。
- 当前用户工具链路径：`%USERPROFILE%\.rustup\toolchains\1.100.0-x86_64-pc-windows-msvc`。
- 本次因目标目录被清空，重新安装过最小工具链：

```powershell
$env:RUSTUP_DIST_SERVER = 'https://rsproxy.cn'
$env:RUSTUP_UPDATE_ROOT = 'https://rsproxy.cn/rustup'
rustup toolchain install 1.100.0-x86_64-pc-windows-msvc --profile minimal --no-self-update
```

- `--profile minimal`没有`rustfmt`、`clippy`、`rust-src`、`rust-analyzer`；本次未运行格式化。需要时用`rustup component add rustfmt clippy rust-src rust-analyzer --toolchain 1.100.0-x86_64-pc-windows-msvc`补齐，不要在最小工具链下直接依赖项目默认组件。
- 仓库`.cargo/config.toml`在Windows MSVC下启用`+crt-static`，产物不依赖VC++运行库。
- crates使用rsproxy镜像。构建和测试时直接调用工具链的`cargo.exe`/`rustc.exe`，避免PATH中的rustup代理因为缺少组件而联网重解析工具链。

### 构建命令

```powershell
$tc = "$env:USERPROFILE\.rustup\toolchains\1.100.0-x86_64-pc-windows-msvc"
$env:Path = "$tc\bin;" + $env:Path
$env:RUSTC = "$tc\bin\rustc.exe"
$env:RUSTDOC = "$tc\bin\rustdoc.exe"
$env:CARGO_SOURCE_CRATES_IO_REPLACE_WITH = 'rsproxy'
$env:CARGO_SOURCE_RSPROXY_REGISTRY = 'sparse+https://rsproxy.cn/index/'
$env:CARGO_HTTP_MULTIPLEXING = 'false'
$env:CARGO_TERM_COLOR = 'never'
Set-Location 'D:\GitCode\Arke-office'
& "$tc\bin\cargo.exe" build --release -p arke-app --bin arke
```

- 2026-12-29从空`target`恢复构建时，应用本体release编译约16分钟，测试目标首次编译约26分43秒。本轮加入热键配置后，测试目标的增量编译报告为27分59秒，随后release构建为16分29秒。
- 最终exe大小67,573,760字节，SHA-256`D8247A7E6D985F183FEF7D26E51877115A0C796C8AA8653CA69EDD4DE92DBE7C`，版本输出`arke 0.15.2 (a1e87160)`。

### 测试命令

```powershell
& "$tc\bin\cargo.exe" test --release -p arke-app --lib listary_hotkey -- --nocapture
& "$tc\bin\cargo.exe" test --release -p arke-app --lib conflict_default -- --nocapture
& "$tc\bin\cargo.exe" test --release -p arke-app --lib ui_text_comes_from_locales -- --nocapture
& "$tc\bin\cargo.exe" test --release -p arke-app --lib rows_are_declared_in_the_order_drawn -- --nocapture
& "$tc\bin\cargo.exe" test --release -p arke-app --lib each_rows_choice_reaches_the_engine -- --nocapture
```

- `listary_hotkey`筛选运行2个用例，全部通过，见第六节。
- `conflict_default`筛选运行了3个用例，全部通过，见第五节。
- `ui_text_comes_from_locales`和`rows_are_declared_in_the_order_drawn`各1个用例通过；`each_rows_choice_reaches_the_engine`1个用例通过。
- 用`cargo test --release`运行依赖`debug_bounds`的界面测试可能因release裁掉调试选择器而失败，不代表逻辑失败。新增的热键界面测试完全通过AccessKit定位和操作控件，不依赖`debug_bounds`，在release下通过；新增的冲突对话框测试也不依赖它。
- 运行整个`tests::conflicts`模块会有部分用例依赖`debug_bounds`，release下可能失败；上游通常用debug构建或nextest。只选无调试依赖的测试。

### 安装目录替换经验

```powershell
# 1. 正常退出已安装的Arke
Start-Process -FilePath "$env:LOCALAPPDATA\Programs\Arke\arke.exe" -ArgumentList '--quit' -Wait -WindowStyle Hidden
# 2. 等待所有arke进程退出
# 3. 备份旧安装文件
# 4. 复制target\release\arke.exe到安装目录
# 5. 启动安装目录中的arke.exe
```

- `keep_running = true`时关闭窗口不等于退出，替换前必须等`arke`主进程和辅助进程全部结束，否则文件被占用。
- 当前环境没有可用的`F:`盘，旧文档中的`F:\下载`路径已过时。替换前的旧安装版备份保存到了`E:\文件\编程资料\AI Code\Arke旧版备份`。
- 当前已安装版SHA-256为`5C8991023C55522B79BC4F2A35427E5ED58CE71A083D9366DD4308198ADA9BD7`，它是上一轮构建，本次没有替换安装目录；最终构建`D8247A7E...`通过桌面上的新安装包交付。

### 安装包编译与发布

本轮开始时Inno Setup未安装，重新下载并便携安装：

```powershell
$file = Join-Path $env:TEMP 'innosetup-6.7.4.exe'
Invoke-WebRequest `
  -Uri 'https://github.com/jrsoftware/issrc/releases/download/is-6_7_4/innosetup-6.7.4.exe' `
  -OutFile $file -UseBasicParsing
# 官方安装器SHA-256：A549929319F9120716677C685535CA4671E4B937B5FDC87E2585F32D8EB30E8C
$dir = Join-Path $env:LOCALAPPDATA 'Programs\InnoSetup-6.7.4'
Start-Process $file -Wait -ArgumentList @(
  '/PORTABLE=1','/CURRENTUSER','/VERYSILENT','/SUPPRESSMSGBOXES',
  '/NORESTART','/NOICONS','/SP-',('/DIR=' + $dir)
)
```

- 从官方仓库`Files/Languages/Unofficial/`补齐`ChineseSimplified.isl`、`ChineseTraditional.isl`和`Vietnamese.isl`，其余14种语言文件已随安装器安装。
- 编译时设置`$env:ARKE_REQUIRE_ALL_LANGUAGES='1'`，确保没有语言文件被静默跳过。
- 本次安装包编译命令：

```powershell
$iscc = Join-Path $env:LOCALAPPDATA 'Programs\InnoSetup-6.7.4\ISCC.exe'
$env:ARKE_REQUIRE_ALL_LANGUAGES = '1'
& $iscc '/DAppVersion=0.15.2' '/DArch=x64' `
  '/DSourceExe=D:\GitCode\Arke-office\target\release\arke.exe' `
  ('/O' + (Join-Path $env:TEMP 'arke-inno-final')) `
  'D:\GitCode\Arke-office\installer\arke.iss'
```

- 编译约18秒，产物21,827,994字节；仅有繁体中文语言文件中部分消息名不被Inno Setup 6.7.4识别的警告，缺失消息会回退到英文，不影响成功编译。不要把这些警告误判为安装包失败。
- 便携版是最终`target\release\arke.exe`的副本；安装版由同一个最终exe编译而来。两个桌面文件的大小和哈希见开头“本次生成的桌面交付包”。

## 九、常见坑

> 2026-12-29晚间又验证并解决了一组测试、打包和图标问题：普通`cargo test`全量并发假失败、nextest安装网络问题、删除`CHANGELOG`导致`build.rs`失败、单份中文README的xtask检查、独立“新建文件夹”后的旧测试、CJK排序依赖系统语言、Windows PDF在140%缩放下的尺寸、旧安装版/无驻留测试版导致的托盘和任务栏图标问题，以及`git clean`误删本地文件等。完整现象和解决过程见[开发记录与踩坑总结.md](开发记录与踩坑总结.md)第三节。

- 主页空白双击采用捕获登记加根节点冒泡，不要用`stop_propagation()`破坏`track_focus`；否则卡片点击的自动聚焦和父级监听会受影响。
- Listary弹窗是独立顶层窗口，无标题，不在Arke窗口截图里；验证要看前台窗口所属进程或UI Automation树。
- 录制Listary热键不能只在控件上监听`on_key_down`；窗口快捷键会先匹配。应像普通命令快捷键页一样用`cx.intercept_keystrokes`，并把返回的`Subscription`存进`Option`；丢掉订阅才是真正停止拦截。
- 录制期间必须处理失焦、鼠标点框外和切换设置类别，否则键盘会一直被拦截。当前实现同时注册了`on_blur`、`on_mouse_down_out`，并在`show_category`里清空订阅。
- `cargo test --release`没有`debug_assertions`，`debug_bounds`选择器会被裁掉。新增界面测试应通过AccessKit（`screen::connect`、`Screen::read`、`press_as`或`simulate_a11y_action`）操作控件；本次热键界面测试因此能在release下通过。
- `Choice`原本只在`#[cfg(test)]`下导出供测试使用。把它作为`Settings`正式字段后，导出必须无条件可见，否则release编译报`unresolved import`。
- 新增`Settings`字段必须同时加进`settings/read.rs`的`plain`或`lenient`列表；遗漏会造成编译错误。枚举类用`lenient`，未知值回退默认。
- `Choice`的显示顺序是`Choice::ALL = [KeepBoth, Replace, Skip]`；设置页选项、冲突弹窗的行选择都用这个顺序，避免序号键和ARIA顺序错位。
- 用`VisualTestContext`写测试时，设置存储更新要包在`cx.update(|_, cx| SettingsStore::global(cx).update(...))`里；直接把`VisualTestContext`传给`SettingsStore::global(&mut App)`会在测试编译期报类型不匹配。
- 校验补丁时，`git apply`新增的文件在临时工作树中是未跟踪状态，`git diff --name-only`不会列出它；要统计全部改动应使用`git status --porcelain`，或像本次一样逐个比对文件哈希。
- PowerShell对原生命令的stderr在`$ErrorActionPreference='Stop'`下可能当作终止错误；Git进度正常写到stderr时，用`Continue`并检查`$LASTEXITCODE`，避免误判补丁失败。
- 记录“当前HEAD”和“未提交文件”前要重新运行`git log`与`git status`。本次开发期间同名冲突改动从工作区提交成了`a1e87160`，如果沿用旧文档里的`11fe6d4f`和“10个未提交文件”，补丁基线和说明都会过时。
- 用QuickLook管道调试时，连接后必须写入完整消息（如`QuickLook.App.PipeMessages.Toggle|<文件>`），不要只连接再关闭；否则可能使QuickLook 4.5.0的管道监听退出。恢复方式是完全退出QuickLook后以`/autorun`重新启动。
- 环境变更后先检查Rust工具链和`target`是否存在；直接用`USERPROFILE`拼工具链路径前要确认当前账户下的实际安装位置。

## 十、路径与命令速查

- 源码：`D:\GitCode\Arke-office`
- 本次打包基线：`b2f255d3`；正式发布标签：`v0.15.2`；当前提交以`git log -1`为准
- 上游基线：`00edfa5389300ec144a1b2aa86dfda242087c554`
- 当前构建：`D:\GitCode\Arke-office\target\release\arke.exe`
- 当前构建SHA-256：`704E2B75BB22EBCCE599820EC56326CBBA6200C5C3F128AE9A683F1300D7B6E8`
- 当前安装版：`%LOCALAPPDATA%\Programs\Arke\arke.exe`（打包脚本未自动替换；编写时仍为`90343c44`构建，SHA-256为`EF653C87...`，最新安装包见下）
- 桌面便携版：`C:\Users\10286\Desktop\Arke-office-0.15.2-Portable.exe`
- 桌面安装版：`C:\Users\10286\Desktop\Arke-office-0.15.2-Setup.exe`
- GitHub Release：`https://github.com/xs-ok/Arke-office/releases/tag/v0.15.2`
- 完整测试：`cargo nextest run --locked --workspace --profile ci`
- `cargo-nextest.exe`：`C:\Users\10286\.cargo\bin\cargo-nextest.exe`
- 本轮踩坑与解决方案：[开发记录与踩坑总结.md](开发记录与踩坑总结.md)
- 当前设置：`%APPDATA%\Arke\settings.json`
- 最新设置导出：`E:\文档\自定义 Office 模板\软件配置、数据备份\Arke 设置 2026-12-29.json`
- 旧安装版备份：`E:\文件\编程资料\AI Code\Arke旧版备份\arke-0.15.2-installed-before-conflict-default-20261229-123459.exe`
- 开发经验目录：`D:\GitCode\Arke-office\Development Documentation`
- Listary 6：`C:\Program Files\Listary\Listary.exe`
- Listary设置：`%APPDATA%\Listary\UserProfile\Settings\Preferences.json`
- Listary插件：`C:\Program Files\Listary\FileAppPlugins\Arke`
- Listary日志：`%APPDATA%\Listary\UserProfile\Cache\XS-G\ListaryLog.txt`
- QuickLook：`%LOCALAPPDATA%\Programs\QuickLook\QuickLook.exe`
- 退出Arke：`%LOCALAPPDATA%\Programs\Arke\arke.exe --quit`
- 双击空白设置位置：设置→浏览→双击空白处
- 状态标记设置位置：设置→浏览→显示→显示状态标记、显示云同步状态
- 同名冲突默认处理位置：设置→文件操作→复制和移动→同名文件默认处理方式
- Listary关联热键位置：设置→浏览→双击空白处选择Listary菜单后，在下方“Listary弹出菜单关联热键”配置框点击或按Enter后录制

## 十一、后续可选增强

- 给“同名文件默认处理方式”下拉再补一个真正操作的UI自动化测试；当前核心行为由冲突弹窗测试覆盖，设置行通过搜索表覆盖。
- 如果希望进一步减少手动操作，可在保留当前“预选但需继续”的行为之外，讨论是否增加“自动按默认项直接执行”的独立开关；目前没有实现自动执行。
- 可以进一步从Listary配置自动读取“显示弹出菜单”热键，减少两侧设置不一致；当前由用户在Arke设置页手动录入。
- 主页空白双击目前由真实鼠标验证，可补充不触发真实热键的状态机单元测试。
- 对定制成品做代码签名，并在干净的Windows虚拟机里重复验证安装、升级和卸载。
