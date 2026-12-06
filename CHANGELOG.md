# 更新日志

## 1.1.0 · 2026-12-06（GitHub Releases）

**菜单栏贴纸**：37 个内置 GIF 动画小标任选，与菜单栏网速**同屏共存**；设置里用**首帧缩略图九宫格**直接看图选，不用对文件名猜效果。

### 菜单栏贴纸

- **新增「菜单栏贴纸」设置（工具箱分区）。** 内置 37 个 GIF 素材（约 4.6 MB），点开是**首帧缩略图九宫格**直接看图挑选；文件名走悬停提示，默认项显示的就是菜单栏那张真实小标（按浅色 / 深色外观描色）。
- **所有贴纸统一视觉大小。** 逐素材按**跨帧并集裁掉透明边距**，再**按高度归一**：所有贴纸在菜单栏上同高 18pt，宽度按内容比例自适应（上限 48pt）——细长的火焰、横条的跑猫都拉到同样的高度，横条素材横向展开而不是被压扁。素材本身画布尺寸（50–700px）不再影响显示大小。
- **与菜单栏网速同屏共存。** 网速开启时贴纸以 18×18 方槽嵌入两行读数左侧的合成图（固定 68pt 几何不变），彩色 GIF 帧不再套模板着色，两行读数按菜单栏外观自动选黑 / 白字；网速关闭时贴纸独占状态项，宽度自适应。
- **播放器按素材自身帧率逐帧推进。** AppKit 不会自动播放 `NSStatusBarButton.image` 里的 GIF，因此用 ImageIO 逐帧解码、每帧一个按帧延迟串联的定时器；帧延迟缺失按 10fps 兜底。
- **素材来源与授权记录在 `NOTICE.md`「菜单栏贴纸素材」** 与品牌替换清单 B7，含 3 个不带透明通道素材（`cat-rainbow` / `cat-typing-4` / `worm`）的原样保留说明。

## 1.0.46 · 2026-11-26（GitHub Releases）

菜单栏图标的**三个闭合角更圆润**（圆角 1.33pt → 2.40pt），并给构建产物加上**体积治理**：新增 `scripts/prune-artifacts.sh`，发版后自动清理旧产物。

### 界面

- **菜单栏图标三个角更圆。** 实心圆角卡左上 / 左下 / 右下三个闭合角的半径从 **1.33pt 加到 2.40pt**（源 SVG 24 单位制下半径 2 → 3.6，随包 `BlinkClipMenuBarMark.pdf` 重新生成），四个角里**右上角的四角星缺口与两条挖空横条逐字节不变**。18pt 状态栏下圆角从约 1.35pt 增到约 2.41pt（1.80 倍），卡片从「方角贴边的票据」变成更柔和的便签形；模板图仍是单色矢量，浅 / 深 / 高亮菜单栏自适应行为不变。

### 工程

- **构建产物体积治理：新增 `scripts/prune-artifacts.sh`。** 默认 **dry-run**（只列将删的目录与可释放空间，不动文件），`--apply` 才真删；只处理名字匹配 `<task>-<pid>-<YYYYMMDD>-<HHMMSS>` 的**直接子目录**，`secrets/`、`bin/`、`shared/`、符号链接、普通文件与隐藏项一律跳过并打印原因；拒绝在 `/`、`$HOME`、`$HOME/dev-artifacts` 这类过宽的根上运行。保留策略为「最近 N 天」与「最新 K 个」的**并集**（默认 7 天 / 5 个）。
- **发版后自动清理旧产物。** `replica/scripts/build-notarized.sh` 末尾接入 `prune-artifacts.sh --apply --keep-days 3 --quiet`，回收上一次及更早的任务目录；清理失败**不影响发布退出码**（产物那时已签名、公证、staple 完成），只打印提示。本次（1.0.46 之前）清理释放约 **4.3 GB**：251 个任务目录 1.69 GiB + `replica/.build` 2.4 GiB + `/private/tmp` 旧产物根 231 MiB。
- **磁盘预算改成单仓库口径。** `docs/DISK.md` 的预算从「`~/dev-artifacts` 总量 ≤ 8 GiB」改为**本仓库** `~/dev-artifacts/BlinkClip` **≤ 3 GiB**、单任务目录 **≤ 1 GiB**：`~/dev-artifacts` 是多个本地项目共用的，其它仓库的产物不在本项目的清理与预算范围内。

## 1.0.45 · 2026-11-26（GitHub Releases）

菜单栏图标换成**用户提供的矢量标**：实心圆角卡 + 右上角挖空大四角星 + 两条挖空横条，以矢量 PDF 随包分发并作为模板图自动适配浅色 / 深色 / 高亮菜单栏。

### 界面

- **改用矢量标，不再用代码绘制。** 图标从 `NSBezierPath` 逐笔绘制改为加载随包资源 `Contents/Resources/BlinkClipMenuBarMark.pdf`（源文件 `replica/Assets/BlinkClipMenuBarMark.pdf`），造型为**实心圆角卡** + **右上角挖空大四角星** + **两条挖空横条**。PDF 是矢量，任意缩放下边缘都保持锐利，2× / 3× 屏上不再依赖位图分辨率。

- **模板图自动适配浅 / 深 / 高亮。** 载入后置 `isTemplate = true`，浅色菜单栏由 AppKit 着黑、深色着白、高亮时反色，不自行解析 `effectiveAppearance`；`accessibilityDescription` 仍与菜单栏项同名。

- **网速两行合成图里图标朝向正确。** 开启「在菜单栏显示网速」后的 62×22pt 两行合成图是 flipped 上下文，图标绘制显式走 `respectFlipped: true`，不会出现上下颠倒；`test-network-speed.sh` 保留朝向断言守住这一点。

- **App 图标未改。** 本次只换菜单栏图标，`Assets/BlinkClipIcon.png` 与 `AppIcon.icns` 与 1.0.44 相同，图标实体仍是 824×824。

## 1.0.44 · 2026-11-25（GitHub Releases）

菜单栏图标与 App 图标**重新同构成同一张「描边卡」**：取景框不动，中间那张便签改成 **1.2pt 空心描边**（原为实心填充），卡内横条改成**实心 5.2×0.9pt 胶囊**（原是从实心卡上挖出的负空间槽），右下角仍沿 3.2pt 斜切开口但**不画折片**，并**去掉四角星**——18pt 下星的对角线只有 3.0pt，1× 仅剩卡片角上 2–3px 的凸起，认不出来。同时修掉开启网速时两行合成图把图标**上下颠倒**的缺陷（`respectFlipped`）。

### 界面

- **造型：取景框 + 空心卡 + 实心条 + 右下斜切。** 18×18pt 模板图三部分：**取景框** 14.4pt 外框（1.8…16.2）、1.4pt 线宽、1.7pt 外圆角、3.6pt 圆头臂长（与上一版逐值相同）；**卡片** 8.0×7.9pt @ (4.75, 5.3)、圆角 1.4pt、**1.2pt 空心描边**，右下角沿 3.2pt 腿长斜切；**卡内横条**为**实心** 5.2×0.9pt 胶囊 @ (6.15, 7.42)（距卡顶 2.12pt）。卡片中心 (8.75, 9.25) 与取景框中心只差 0.25pt 左下，替换后状态栏不跳位。

- **横条从负空间槽改成实心。** 负空间槽要有实心卡当载体才能挖空；卡片改成描边后卡内没有墨，0.9pt 的槽会变成一条孤立细线（2× 下只剩 1.8px、1× 下几乎消失）。改成实心后 2× 占 1.8px，是本图标最细的笔画；卡片描边 1.2pt 占 2× 2.4px、取景框 1.4pt 占 2× 2.8px。

- **18pt 下去掉四角星。** 星对角线 3.0pt 在 2× 只有 6px，四个尖实测覆盖 0.32–0.70（下尖、左尖连半个像素都占不满），1× 只剩卡片角上 2–3px 的凸起；单色下星与卡同色，必须靠 0.6pt 负空间环分开，而上一轮把星放大到 3.6pt 后星环在卡片上边缘被裁掉、星的左瓣与卡顶并成一条，2× 下读成「卡片角上一根尖刺」而不是四角星。描边卡把卡片变成线框、轮廓本身就是识别点，不再需要用星补细节。上一轮为对比保留的四个变体分支、`MenuBarVariant` 枚举与 `menuBarImage(variant:)` 开关一并删除，只留一份绘制代码（与上一版 `outlinedCard` 4× 蒙版逐像素一致）。

- **保留右下斜切、不画折片。** 卡片是空心线框，斜切角是唯一还能表达「便签 / 折页」的几何；3.2pt 切角腿在 2× 下沿法线 1.12pt（2.25px），与 2.4px 的描边同量级，1× 下表现为右下角一个可读的缺角。不画折片填充，因为 18pt 下折片会与卡片描边糊成一坨。

- **修掉网速合成图里的朝向缺陷。** 开启「在菜单栏显示网速」后图标会被画进 62×22pt 的两行合成图（`NetworkSpeedStatusItem.twoLinesImage`）；该合成图自身是 flipped 上下文，图标走默认 `draw(in:)` 会被**上下颠倒**（真机实测横条跑到卡片下半、右下斜切跑到右上角），改用 `respectFlipped: true` 后保持正向；`test-network-speed.sh` 新增「横条在卡片上半」的像素断言守住这一点。

- **模板图自动适配浅 / 深 / 高亮。** 全部 `NSColor.black` 绘制 + `isTemplate = true`：浅色菜单栏由 AppKit 着黑、深色着白、高亮时反色，不自行解析 `effectiveAppearance`；`accessibilityDescription = name`。真机浅色菜单栏实测墨色与系统 SF Symbol 同为 #252525 一档，与离屏 2× 蒙版逐行一致（墨量 99.9%），深色 99.0%。

- **App 图标未改。** 本次只重画菜单栏图标，`Assets/BlinkClipIcon.png` 与 `AppIcon.icns` 与 1.0.43 相同，图标实体仍是 824×824。

## 1.0.43 · 2026-11-20（GitHub Releases）

菜单栏网速读数的小数位改为 **macOS 风格自适应**：B 档不带小数（`4B`、`512B`、`0B`），`KB / MB / GB` 在数值 **小于 100 时保留一位**（`32.4K`、`1.4M`）、**大于等于 100 时取整**（`812K`、`340M`、`999G`）；`bps` 模式同一条规则。读数不再固定占用 6 个字符，状态项宽度随之按新的最宽串从 74pt 收到 **68pt**（文字区 38pt）。

### 界面

- **小数位跟着数值大小走。** B 档（`< 1024 B`）一律 0 位小数，所以空闲是 `0B`、小流量是 `4B` / `512B`；进入 `KB / MB / GB` 后，数值 `< 100` 保留一位小数（`1.4K`、`32.4K`、`9.8M`），`≥ 100` 直接取整（`812K`、`340M`、`999G`）。`bps` 模式（1000 进制、先 ×8）用同一条规则，单位对应 `bps / kbps / Mbps / Gbps`。

- **tooltip 与设置页读数用完整写法。** 菜单栏仍是去空格、去 `/s` 的紧凑串，而 tooltip、设置页实时预览与 VoiceOver 描述统一用带斜杠的完整读法 `下载 812 KB/s · 上传 32.4 KB/s`，小数位规则与菜单栏一致。

- **进位与降级不变。** 仍是 `B / KB / MB / GB` 四档、B/s 走 1024 进制；显示值到 999.x 就进下一档（0 位小数时即 `≥ 999.5`，`999.6 KB/s` → `1.0 MB/s`，不会出现 `1000KB/s`），末档 GB 无处可进时仍降级为 `>999G`（tooltip `>999 GB/s`）。`99.96M` 这种「一位小数会进位成 100.0」的读数额外按整数显示（`100M`），不会出现 `100.0M`。

- **状态项宽度 74 → 68pt。** 最宽正常读数从 6 个字符（`999.9M`）缩到 5 个（`99.9M`），文字区 **44 → 38pt**、图宽 68 → 62pt，状态项长度跟着收到 **68pt**；降级串 `>999G` 现在是最宽的一种，38pt 文字区仍容得下。关闭开关后仍回 24pt 并停掉定时器，真机窗口 84pt 恒定不变。

## 1.0.42 · 2026-11-20（GitHub Releases）

菜单栏网速状态项的**图标与两行文字间距由 2pt 放宽到 6pt**，多出 4pt 让 `↑` / `↓` 箭头与右侧读数之间不再贴在一起；`18pt 图标 + 6pt 间距 + 44pt 文字区 = 68pt` 图宽，状态项随之从 70pt 变为 **74pt**（关闭仍是 24pt）。

### 界面

- **只改间距，其余不动。** 文字区仍是 44pt、仍为上下两行（上 `↑` 上传、下 `↓` 下载）、仍左对齐；`B / KB / MB / GB` 四档进位与末档降级串 `>999G` 均未改动，关闭开关后状态项仍回 24pt 并停掉定时器。纯函数格式口径与上一版一致，`blinkclip-core-tests` 的 `network-speed-*` 用例不变。

## 1.0.41 · 2026-11-20（GitHub Releases）

菜单栏网速**简化为唯一一种呈现**：上下两行、固定 70pt、左对齐。上一版引入的「排版」（单行 / 上下两行）与「宽度」（固定 / 随内容）两个选项一并删除——不再需要选，只有一种画法。

### 界面

- **只剩上下两行。** 第一行上行 `↑` 上传、第二行下行 `↓` 下载。`NSButton` 的标题只能单行，所以「18pt 模板图标 + 两行 9pt 等宽数字」画进**同一张** `NSImage` 交给 `button.image`（`imageOnly`），由 AppKit 按菜单栏外观着色；两行之间零额外行距，整图高 22pt。单行排版已删除。

- **固定宽度 70pt。** 状态项长度写死为 **70pt** = 图宽 64pt（**18pt 图标** + 2pt 间距 + **44pt 文字区**）+ 菜单栏左右各 3pt 内边距；关闭开关仍回 **24pt**（`squareLength`），并停掉定时器（0 采样）。44pt 由实测最宽正常读数 `↑999.9M`（41.41pt）加 2.59pt 余量定出。

- **左对齐，不再补位、不再补字距。** 两行都从同一个 `x` 起画，文字用数字原本的宽度；`U+2007 FIGURE SPACE` 左侧补位与小数点 `.kern` 补偿都已移除，所以数字**右侧**会随位数变化，而两行的左边缘（箭头）始终对齐。「随内容」宽度选项随之删除。

- **单位四档：B / KB / MB / GB。** 1024 进位、一位小数（`4.2B`、`812.3K`、`32.4M`、`1.4G`；选 `bps` 时为 `bps/kbps/Mbps/Gbps`，1000 进位）。显示值达到 999.9 就进下一档（`999.96 KB` → `1.0 MB`）；末档 GB 无处可进（≥ 1024 GB）时显示降级串 **`>999G`**，tooltip 为 **`>999 GB/s`**。

- **设置 →「工具箱」只剩两项。** 「在菜单栏显示网速」开关与「显示单位」（`B/s` / `bps`）；「排版」与「宽度」两个设置项及其偏好键、四条三语键已删除（三语键 65 → 61 条）。开关下方仍有一行实时读数预览。

## 1.0.40 · 2026-11-20（GitHub Releases）

菜单栏网速默认改为**固定宽度**：单行 **124pt**、上下两行 **72pt**、关闭仍为 **24pt**。读数变化时状态项长度与字符位都不再变动，因此**不会再牵动整条菜单栏重排**；设置 →「工具箱」新增「宽度」分段控件（固定（默认）/ 随内容）。

### 界面

- **固定宽度只改「状态项多宽、数字怎么落格」，不改采样与格式化。** 状态项长度写死（`FixedWidth.singleLineLength` 124pt / `twoLinesLength` 72pt），关闭时仍回到 `squareLength` 24pt。两行模式另把**图宽**写死 66pt（= 状态项 72pt − 左右各 3pt 内边距），图内文字格 46pt（= 66 − 18pt 图标 − 2pt 间距），读数变化时图宽不变。

- **数字落进 4 位等宽字符格、右对齐。** 一段 = 箭头 1 + 数字 4 + 后缀 1 = **6 个字符位**，单行两段加一个分隔空格共 **13 位**；短位数用 `U+2007 FIGURE SPACE` 从左侧补位（在等宽数字字体里正好一个数字宽，所以右对齐只需补字符，不必另算绘制坐标）。读数从 `1.2M` 变到 `32.4M` 时字符位不变。

- **小数点补字距。** 等宽数字里 `.` 比数字窄（9.5pt 下数字 6.128pt、点 2.964pt），只按字符位补 4 格会让 `99.9` 比 `812` 窄约 3.16pt、数字列照样抖。给数字串里每个 `.` 补 `数字宽 − 点宽` 的 kern 后，`1.2` / `32.4` / `99.9` / `812` / `999` / `>999` 画的数字格宽度一致（实测差 **0.000pt**）。

- **超预算降级，绝不撑破固定宽度。** 数字位超过 4 位时整段换成 `>999` 并保留后缀（`↓>999T`）；紧凑格式化只输出三位有效数字，现实里只有最高一档才会撞到这条规则。

- **固定模式下单位后缀压到 1 位。** `B/s` → `B`、`bps` → `b`（单位本身仍由设置页的 `B/s | bps` 决定），否则最宽串会多出两个字符位；**完整读数（含 `B/s` / `bps`）仍在 tooltip** 里。

- **124pt 由实测最宽串决定。** 最宽串 `↓ 999M ↑ 812M` 实测 83.86pt，加菜单栏固定开销 38pt（文字左右各 9pt + 图标 18pt + 图标间距 2pt）≈ 121.9pt，取 124pt 留余量；只够「典型」串的宽度会在高速读数处被裁。

- **设置 →「工具箱」网速分区新增「宽度」分段控件**（固定（默认）/ 随内容，偏好键 `blinkclip.networkSpeed.width`），排在「排版」行下方、同一张卡。两者**正交**：`单行/上下两行 × 固定/随内容` 四种组合都生效；「随内容」回到旧的自适应宽度。选项名三语（固定 / 固定 / Fixed、随内容 / 隨內容 / Fit Content），副标题说明「固定宽度不会让整条菜单栏重排」。

- **无障碍描述始终用未补位的紧凑文字**（`↓1.2M ↑7.0K`），VoiceOver 不会念出 figure space。

### 测试

- **`test-network-speed.sh` 覆盖宽度策略**：固定/随内容 × 单行/两行四组合各自落定（固定 124pt / 72pt、随内容为变宽）、多帧宽度恒定（0 变化）、补位后恒为 13 个字符位、figure space 确实存在、后缀不再含 `B/s` / `bps`、降级文本 `↓>999T`、数字格像素恒定、短位数右对齐、最宽串加 38pt 固定开销仍落在状态项内、关闭回 24pt，并断言真实状态项不被截断。

- **`test-settings-localization.sh` / `test-settings-architecture.sh` 覆盖新「宽度」行**：三语文案齐备、控件标识符与设置页结构对齐。

## 1.0.39 · 2026-11-19（GitHub Releases）

菜单栏网速新增**排版**选项：可以在「单行」（`↓1.2M ↑7.0K`）与「上下两行」（`↓` 在上、`↑` 在下）之间切换，切换即时生效；设置 →「工具箱」的网速分区新增「排版」分段控件，默认单行。

### 界面

- **两种排版共用同一颗状态栏按钮。** 单行继续用 `attributedTitle` 排在 18×18 模板图标右侧（`imageLeading`）；上下两行把图标与两行 9pt 等宽数字画进**同一张**模板 `NSImage`（`imageOnly`），交给 AppKit 按菜单栏外观着色——浅色黑、深色白，按下/高亮时再按高亮底色重新着色。因此两行模式不需要自己监听 `effectiveAppearance` 或高亮状态，也不会出现「深色菜单栏上深色字」。

- **两行更窄。** 两行模式宽度约 **63–75pt**，单行约 **107pt**；两行文字之间零额外行距，整图高 22pt，压在菜单栏可用高度内，不会裁切。

- **设置 →「工具箱」网速分区新增「排版」分段控件**（偏好键 `blinkclip.networkSpeed.layout`，默认单行），位于单位行下方；选项名三语（单行 / Single line / 單行、上下两行 / Two lines / 上下兩行）。状态栏订阅同一份快照，改排版下一帧就按新排版重画，不重启、不重建状态项；关闭开关仍把宽度收回 24pt 方图标。

- **两行文字与单行共用同一份格式化逻辑**（从单行紧凑文字切分），不会出现「单行改了、两行没跟上」；无障碍描述仍写单行文字（`↓1.2M ↑7.0K`），image-only 按钮的 VoiceOver 语义与单行一致。

### 测试

- **`test-network-speed.sh` 覆盖两种排版**：断言文字切分（`↓1.4M` / `↑32.4K`）、两行比单行窄、两行宽度落在契约带内、切换排版即时生效、关闭回 24pt，并离屏渲染两行图取像素证据（两段墨迹、行距等于一行行高、模板图、无障碍描述）。

- **`test-settings-localization.sh` / `test-settings-architecture.sh` 覆盖新「排版」行**：三语文案齐备、控件标识符与设置页结构对齐。

## 1.0.38 · 2026-11-19（GitHub Releases）

新增**菜单栏实时网速**与「工具箱」设置页：菜单栏在现有图标右侧显示当下下载与上传速度（`↓1.4M ↑32.4K`），鼠标悬停给出完整读数（`下载 1.4 MB/s · 上传 32.4 KB/s`）；开关在设置的新分区里，默认关闭，关闭后定时器停止。

### 界面

- **网速画在同一颗状态栏按钮里，图标不动。** 保留原有 18×18 模板图标，文字用 `attributedTitle` 以 `imageLeading` 排在图标右侧，因此图标位置、点击行为与无障碍标签都保持原样；打开时状态栏项切到 `variableLength` 自适应宽度，关闭时清空文字并把宽度收回 `squareLength`。文字用 9.5pt 等宽数字与动态语义色，跟随深浅色菜单栏。

- **紧凑与完整两种写法。** 菜单栏用三位有效数字的紧凑写法（`1.4M`、`32.4K`）；tooltip 用完整单位（`1.4 MB/s`、`32.4 KB/s`）。读数未知时显示 `—` 而不是错误的 0。

- **设置侧栏新增「工具箱」分区**（`rawValue = 6`，图标 `wrench.and.screwdriver`），含「在菜单栏显示网速」开关（**默认关闭**）、单位分段控件与当前读数预览；三条文案按既有三语表走（中 / 繁 / 英）。关闭开关时采样定时器真的停止，不再每秒调用采集函数。

### 采样与单位

- **口径来自 `sysctl NET_RT_IFLIST2` 的 `if_msghdr2` 累计字节**，每 1 秒采样一次。首次采样只建立基线不报速率；累计值回绕或机器唤醒时同样重置基线，避免用睡眠前的增量算出一个巨大的瞬时速率。

- **活动 utun 优先，避免 VPN 双计。** 有活动 VPN 隧道时只统计隧道，否则统计全部物理接口。判定「活动」要求接口 up + running、是 `utun`、并且拿到了非链路本地地址——常驻的 `utun0…`（只有 `fe80::`）不接管统计，否则普通上网会被算成 0。loopback 与没有链路层的 `gif0` / `stf0` 一律排除。

- **单位默认 `B/s`**（1024 进制，完整写法一位小数）；可在设置里切成 `bps`（×8、1000 进制），切换即影响菜单栏、tooltip 与设置页预览，不需要重启。

### 测试

- **新增 `test-network-speed.sh`**：编译真实 `NetworkSpeedMonitor` / `NetworkSpeedStatusItem`，用注入的假 provider 驱动采样，断言首次基线不出读数、回绕与唤醒各自重置基线、活动隧道优先而常驻 utun 不接管、开关关闭后 provider 不再被调用；并离屏渲染状态栏按钮量宽度。

- **`test-settings-architecture.sh` / `test-settings-localization.sh` 覆盖新分区**：断言「工具箱」分区存在且 `rawValue = 6`、三条文案三语齐备、控件标识符与设置页结构对齐。

- **全量测试 56 项 0 失败**：本版新增功能，按测试策略跑了 `--full`，`swift run --package-path replica blinkclip-core-tests` 与原生测试面均无失败。

## 1.0.37 · 2026-11-18（GitHub Releases）

修复面板右键/⌃单击的**目标不明确**问题：右键会先把光标下的卡片设为选中再弹出菜单，多选时保留整个集合；根因是右键命中判定用 `visibleRect`，因缺少裁剪视图而膨胀到整行，同一行每张卡都认领该事件——改为按卡片自身 `bounds` 与布局命中判定。

### 界面

- **右键/⌃单击先把光标下那张卡设为独占选中，再弹菜单。** 卡片右键时先确定目标卡：若点在多选集合内的成员上就保留整个集合，否则只选中被点的那一张，然后弹出卡片菜单。菜单里的「拷贝」「粘贴」等操作因此作用在用户真正点中的那条记录上，不再取决于哪张卡的监视器最后执行。

- **根因：`visibleRect` 在缺少裁剪视图时膨胀到整行。** 卡片背景挂在 `NSHostingView` 里，SwiftUI 宿主层级没有裁剪视图，`visibleRect` 返回的是整条卡片行在卡片坐标系里的投影（实测 1680×272，远大于卡片 240×240），于是同一行每张卡的监视器都命中同一个点，同一行每张卡都认领该事件。修复后命中判定只认卡片自己的 `bounds`（一张卡最多命中一次），原生集合的 `rightMouseDown` 再用 `index(at:)` 布局命中补一次同样的选中，两条路径共用一个幂等的选中入口。

### 测试

- **`test-ui-interaction.sh` 新增右键目标断言**：右键一张未选中的卡片后它成为唯一选中、菜单「拷贝」写入的正是该卡内容；右键多选集合内的成员保留整个集合、拷贝按显示顺序拼接；⌃ 单击同样先选中。带负向对照——把判定改回 `visibleRect` 时会在 `claims == 1` 处失败。

- **`test-affected.py` 新增 `ui-card-context-selection` 规则**：这两个 UI 文件的改动只选中 `ui-interaction` 与 `copy-restore`，不再落到 17 项的泛化编译面。

- **`docs/TESTING.md` 记入现行测试策略**：日常按影响面跑受影响测试，`--full` 只在改核心模块、新增/删除功能，以及发版前跑。

## 1.0.36 · 2026-11-18（GitHub Releases）

统一所有粘贴路径的置顶行为：**双击、⌘+数字快捷粘贴、右键「粘贴」、Stack 粘贴**都把被粘贴项移到首位，四条路径行为一致；粘贴不再产生重复的历史条目。CloudKit、签名与更新通道均无变更。

### 界面

- **所有粘贴路径统一把被粘贴项移到首位。** 双击卡片、⌘+数字快捷粘贴、右键菜单「粘贴」、Stack 粘贴以及回车 / ⌘V 粘贴都汇入同一个粘贴入口（`ReplicaUIController.paste`），在该入口的成功分支上统一调用 `movePastedItemsToFront`。分组条目走持久化的 `pinboardOrder` 重排（与拖拽重排同一入口，重开面板仍在首位）；历史列表按恢复时间戳倒序，写回即刷新该条排序位置，因此不需额外重排。排序是显式的，不再依赖剪贴板自捕获的副作用。

- **粘贴不产生重复历史条目。** 覆写剪贴板时写入 `com.chrisli.blinkclip.generated` 生成标记，自身的剪贴板监听识别该标记后跳过，粘贴回填不会被自捕获成一条新的历史记录。

### 测试

- **新增 `test-quick-paste.sh`**：编译真实 `ReplicaUIController` / `ClipboardStore` / `ClipboardMonitor`，用私有具名剪贴板与独立数据目录跑三条面板粘贴路径（双击 / ⌘1–9 / 右键「粘贴」），断言粘贴不新增历史条目、粘贴后该条在历史与分组列表均位于首位、数字键路径的置顶来自共享粘贴成功分支。

- **门禁全过**：`test-quick-paste.sh`、`test-ui-interaction.sh`、`test-copy-restore.sh`、`test-panel-menu.sh` 均 `"passed":true`；`python3 -m unittest discover -s scripts/tests` → 29 tests OK；`swift run --package-path replica blinkclip-core-tests` → `test_count` 29、`failure_count` 0。

## 1.0.35 · 2026-11-18（GitHub Releases）

面板卡片交互调整：**单击只选中**（面板不再自动收起，右键菜单可以正常使用）；**双击粘贴到当前应用并收起面板，同时把该条移动到首位**。数字键 1–9 快捷粘贴、⌘/⇧ 多选、拖拽排序行为不变；CloudKit、签名与更新通道均无变更。

### 界面

- **单击 = 只选中该条，面板保持打开。** 裸单击（无 ⌘/⇧/⌃/⌥）只改选区，不复制、不弹 Copied、不收起；「按下时已选中 → 0.45s 后收拢」的那次延迟收拢也由单击落定。多选里单击其中一张只把选区收拢到这一张，不复制整组。

- **双击 = 粘贴到当前应用 + 收起面板 + 该条移到首位。** 第二下按下（`clickCount == 2`）选中该条后走既有粘贴入口，粘贴成功沿用原来的 hide 路径收起面板，收起前把该条挪到所在分组第一位——分组条目用 `pinboardOrder` 持久化（与拖拽重排同一个 `reorderItems` 入口，重开面板仍然在首位）；历史列表没有手工顺序字段，按恢复时间戳倒序，粘贴过的条目本来就落在首位，因此不改历史排序，搜索与回收站视图也不重排。

- **右键与 ⌃ 单击菜单在面板打开时正常弹出。** 单击不再挂 `NSEvent.doubleClickInterval` 的「待决复制」，右键无需撤销它，卡片菜单（含「拷贝」）在面板可见时照常弹出且面板不收起。

- **数字键 1–9、⌘/⇧ 多选、拖拽排序不变。** 数字键快捷粘贴不经过新的置顶逻辑；⌘/⇧ 选区语义与 3pt 拖拽阈值与 1.0.34 一致，拖拽仍走同一套重排入口。

### 测试

- **`test-ui-interaction.sh` 新增单击 / 双击 / 右键断言（卡片矩阵）**：裸单击只选中且越过 `doubleClickInterval` 仍不复制、不收起、不弹 Copied；多选里单击只收拢选区；双击只粘贴一次、不叠复制并收起面板，分组列表双击后经 `pinboardOrder` 落在组首（按 store 实际顺序断言），历史列表双击后落在首位（按恢复时间戳语义断言）；⌘/⇧ 单击只改选区；>3pt 拖动起原生拖拽会话且不复制；右键在面板打开时弹出卡片菜单且面板保持可见。`{"status":"passed","passed":true}`。

- **`test-copy-restore.sh` / `test-panel-scroll.sh` / `test-panel-menu.sh` 全过**：复制/恢复三组夹具（小文本归档、75 MB 归档、开云日志）`"passed":true`；滚动条在「显示 → 滚到 x=640 → 再显示」后回到 x=0，同会话内滚动位置保留；面板菜单 235 checks passed。

- **`blinkclip-core-tests` 29 / 0**（`test_count` 29、`failure_count` 0）；`python3 -m unittest discover -s scripts/tests` → 29 tests OK。

## 1.0.34 · 2026-11-18（GitHub Releases）

修复面板卡片在内容很长时标题条被顶出卡片的问题；官网改版：首屏改为居中单列与整幅产品图，页面从 9 屏精简到 6 屏、文案减半。CloudKit、签名与更新通道均无变更。

### 界面

- **卡片标题条固定高度，正文区固定为剩余空间。** 标题条不再被正文挤高或顶出卡片；正文带按剩余高度裁切，超长内容在自己那块区域内截断，卡片外框高度与圆角在任何长度下都不变。

- **超长文本按实测行高二分截断，以省略号收尾。** 截断点按当前字体与行高的**实测行高**二分搜索，落在最后一整行之后补 `…`，不再出现半行被切断或省略号压在字上的情形；中英混排与繁中同样按实测行高走一套逻辑。

- **字符数脚注不再压在正文上。** 脚注与正文各自占位，正文裁切不会侵入脚注行，脚注也不会被正文最后一行覆盖。

### 官网

- **首屏改为居中单列 + 整幅产品图。** 首屏从左右分栏改为居中单列，产品图为整幅展示，配图统一 14px 圆角与描边投影。

- **整页从 9.2 屏精简到 6.2 屏，文案 2546 字 → 1398 字。** 段落清单收为六段，删去重复表述；中英双语与三档视口（1440×900 / 1024×768 / 390×844）截图证据随提交更新。

### 测试

- **`test-ui-interaction.sh` 新增卡片溢出断言**：6 类内容（2000 字符 shell 单行、无空格长 token、40 行多行文本、长 URL、图片、标题带空白）在面板高度 332 / 420 两档共 12 组，逐组断言标题条区间 `[0, headerHeight]` 与正文区不相交、正文留在卡片内、超长文本最多 `maxLineCount` 行且以 `…` 收尾；`{"status":"passed","passed":true}`。

- **`test-panel-scroll.sh` / `test-copy-restore.sh` 全过**：滚动条在「显示 → 滚到 x=640 → 再显示」后回到 x=0，同会话内滚动位置保留；复制/恢复三组夹具（小文本、75 MB 归档、开云日志）均 `"passed":true`。

- **`blinkclip-core-tests` 29 / 0 / 0**（`test_count` 29、`failure_count` 0）；`python3 -m unittest discover -s scripts/tests` 16 tests OK。

- **官网校验**：`check-website.py` → 44 条链接、88 个翻译键、5 张审阅图全部通过；`test-website-i18n.cjs` → 24 checks、88 键 `"passed":true`。

## 1.0.33 · 2026-11-17（GitHub Releases）

新增**官方网站** <https://aexachao.github.io/BlinkClip/>：设置页侧栏的「帮助与指南」与「关于闪贴」的链接行不再指向仓库 README，改指官网；关于页链接行由三条变**四条**——**官方网站 → 更新日志 → AGPL-3.0 许可证 → 源代码**，顺序即此，三语（简中 / 繁中 / 英文）文案齐备，繁中不再回落英文。CloudKit、签名与更新通道均无变更。

### 界面

- **关于页链接行：三条 → 四条，顺序固定。** 新增 `aboutWebsiteURL = https://aexachao.github.io/BlinkClip/`，排第一；更新日志仍指 `releases`，许可证仍指 `blob/main/LICENSE`，末位「源代码」指仓库根（原「GitHub 项目」改名，Core 资源键 `updates.link-project` → `updates.link-source`，值「源代码 / Source Code」）。四条同一行、同一 midY，`website.maxX < releases.minX < license.minX < project.minX`，页脚仍与页面底部内缩对齐；AX 树新增 `about-website-link`。

- **设置页侧栏「帮助与指南」改指官网。** 目标由仓库 README 锚点换成与关于页「官方网站」完全相同的 URL——帮助入口只有一处去向，不再从设置页直接跳仓库文档。

- **三语齐备，繁中不回落英文。** 四条链接文案收进 `SettingsCopy` 三语表，繁中定点断言 4 条；本地化键 **91 → 95**（设置 52 → 56，即 56 设置 + 34 截图 + 5 toast）。

### 官网

- **官网已上线：<https://aexachao.github.io/BlinkClip/>（GitHub Pages）。** 支持**中英双语切换**，包含功能、快捷键、权限说明、隐私、FAQ 与下载；站点代码在仓库 `website/`。

### 测试

- **`test-settings-localization.sh`：95 键**，三语每语言 134 checks 全过 + Production wiring 7 + Copy-table structure 9 + Copy call sites 86 三语三元组；繁中设置 56 词条中 12 条简体写法全部缺席、截图 33/34 与简中不同、0 条简体残留。

- **`test-settings-architecture.sh`：714（en）/ 715（zh-Hans）/ 787（zh-Hant）断言 + 63 条源码契约。** 比 1.0.31 的 713 / 714 / 786 各多 **1** 条，来源是 About 页面 AX 树新增的 `about-website-link`（逐语言一项）；页脚断言同时由「三链接同排」改为「四链接同排 + 官网第一 + 源代码最后」。

- **`test-app-updates.sh --offline --render`**：`passed: true`（版本比较、appcast 解析、限流重试、并发检查、关于页与关于页布局全过），10 张关于页渲染；`--offline` 显式跳过线上探针并打印 skipped。

- **回归**：`python3 -m unittest discover -s scripts/tests` → 16 tests OK；`blinkclip-core-tests` **29 / 0 / 0**。

## 1.0.32 · 2026-11-17（GitHub Releases）

截图编辑器下方的浮动工具栏按 **macOS 标准工具栏尺寸**收紧：图标 **18pt → 16pt**、按钮行高 **40pt → 36pt**、工具条 **52pt → 46pt**，圆角与下拉菜单行高同步调整，按钮命中区仍是 **36×36pt**。只改几何：工具集合、顺序、图标字形、快捷键与全部行为一律不变；CloudKit、签名与更新通道均无变更。

### 界面

- **编辑器浮动工具栏：16pt 图标 / 36pt 行高 / 46pt 条高。** 几何只有一处来源 `ToolbarChrome`：`symbolPointSize` 18 → **16**（weight 仍是 `.medium`）、`rowHeight` 40 → **36**、`surfacePadding` 6 → 5、`surfaceCornerRadius` 8 → 7、`highlightCornerRadius` 6 → 5；条高 = 行高 + 上下各 5pt 的 `crossPadding`（6 → 5），即 36 + 10 = **46pt**（改前 40 + 12 = 52pt）。分组按钮按比例 56 → **52pt**（36pt 工具区 + 16pt 下拉箭头区），按钮间距 6pt 与两端 15pt 不变。**按钮命中区仍是完整的 36×36pt**（≥32pt 可点性下限）。改前 18pt 图标压在 40pt 行里行高偏松、整条 52pt 比系统工具栏厚。

- **工具条与下拉菜单共用同一批常量，不是各走一套。** `ToolbarGroupMenuRow` 的图标取自 `symbolPointSize`，行高 / 内边距取自 `rowHeight` / `surfacePadding`，面板高度 = `surfacePadding × 2 + rowHeight × 行数`，三行面板 132 → **118pt**（5×2 + 36×3）。出现「工具条 36 / 下拉 40」即判失败。图标观感按实测口径：2x 离屏渲染量单个字形墨迹高度（alpha ≥ 25% 的纵向范围），18pt 时 27–42px（常见 33–38px），16pt 后 24–38px（常见 29–34px），每个字形都按 16/18 等比缩小（±2px 内）。

### 测试

- **`test-toolbar-upload-removal.sh`：414 checks / 34 renders**（315 → 414）。新增条高 46pt、命中区 ≥32pt、逐字形墨迹高度（18pt vs 16pt 等比缩小）断言；`rowHeight` 36、半径 7 / 5 的期望值同步更新。

- **`test-editor-chrome-parity.sh`**：编辑器 live 选框与框选覆盖层仍是同一套 chrome——强调色像素集合逐位相等、1pt 实线、横条 20×4pt、L 角标 12×2pt、22×22pt 命中区全过。

- **回归**：`test-ui-interaction.sh` 通过；`python3 -m unittest discover -s scripts/tests` 通过；`blinkclip-core-tests` **29 / 0 / 0**。

## 1.0.31 · 2026-11-17（GitHub Releases）

两处用户反馈的收尾：框选的十字辅助线**可以关掉**了——设置 →「截图」→「框选覆盖层」→「显示十字辅助线」，**默认开**，关掉只让那两条贯穿全屏的横竖辅线消失，框选本身的其它一切（选框、尺寸标签、暗化、放大镜、窗口高亮、系统十字光标）都不动；退出二次确认弹窗的「退出」按钮从「浅底红字」改成**强调色实心 + 白字**，白字对比度浅色 **5.18:1**、深色 **4.97:1**，结构、文案、按钮顺序与尺寸一律不变。CloudKit、签名与更新通道均无变更。

### 截图

- **新增开关：设置 →「截图」→「框选覆盖层」→「显示十字辅助线」（三语，默认开）。** 键 `blinkclip.screenshot.showCrosshairGuides`，读写集中在 `BlinkClipScreenshotSettings`；**缺键 = 开**（`bool(forKey:)` 对缺键返回 false，会把默认值读反，所以先 `object(forKey:)` 判存在），外部用 `defaults write … -string NO` 写坏的非布尔值也按「没存过」处理，不把随手写坏的字符串解释成关。覆盖层只有一个读点（`SelectionView.crosshairGuidesEnabled`，初值取同一个偏好），`updateCrosshairLayers` 的 `guard` 多一个条件——**关闭后只是不画这两条贯穿辅线**：选框本体（蓝 1pt 实线 + 横条/L 角标）、尺寸标签、暗化、窗口 hover 高亮、放大镜与系统十字光标全部照旧，指针移动也不会把线带回来，重新打开立即恢复。

- **设置页截图分区两张卡变三张，仍一屏装得下。** 新组「框选覆盖层」带一条单行开关行，行留白用 `SettingsRowMetrics.singleLine`，与「通用」页单行开关同一套；三语文案进 `ScreenshotSettingsCopy`（**89 键 → 91 键** = 52 设置 + **34 截图** + 5 toast），截图页实测 en **532pt** / zh **506pt** ≤ 548pt 视口，不用滚动。

### 界面

- **退出二次确认弹窗：「退出」= 强调色实心 + 纯白文字。** 1.0.30 那个 `.warning` 的 destructive 按钮被 AppKit 画成「浅色底 + 红字」，实测文字与背景浅色 **3.55:1**、深色 **1.23:1**，既不像系统按钮也读不清。现在清掉 `hasDestructiveAction`、给 `bezelColor` 上强调色、`attributedTitle` 上白字——圆角/内边距/尺寸仍由 AppKit 用同一套 rounded bezel 画，和「取消」只差颜色，字号沿用按钮原有字体。**顺序有讲究**：`hasDestructiveAction` 必须在 `bezelColor` 之前清掉，否则按钮 cell 被重新配置，浅色外观会退回白底黑字。系统强调色本身（浅色 `#007AFF`）与白字只有 **4.02:1**、AppKit 渲染的渐变按钮约 4.4:1，都低于 4.5:1，所以填充色按「白字 ≥4.5:1」（目标 4.8:1）从强调色逐步压深，色相仍是用户选的强调色；压深后实测 **5.18:1（浅）/ 4.97:1（深）**，两种外观都达标。弹窗结构、标题、说明文案、按钮顺序与尺寸不变，Return / Esc 仍落在「取消」上。

### 测试

- **`test-settings-architecture.sh`：713 断言（en）/ 714（zh-Hans）/ 786（zh-Hant）全过 + 63 条源码契约。** 截图分区卡片数 2 → 3 写进 `cardCentringCoverage`（`(.screenshot, 3)`），逐卡/逐行对齐把新卡与新开关行一起点名；行恢复/冲突/回滚 182 条独立断言与真实截图槽通知复核通过。

- **`test-settings-localization.sh`：91 键（52 + 34 + 5）三语同键集。** 每语言 130 条检查全过；繁中截图 34 键里 **33/34** 与简中不同、0 条残留简体写法；`Copy-table structure` 9 条、`Copy call sites` 86 条三语三元组通过。

- **`test-capture-chrome-exclusion.sh`：357 checks + SEL 9 + REV 24。** `CaptureChromeExclusionHarness` 实测「关 → 两条辅线不可见且 chrome/hover/两个 band 全在、指针移动也不回来、开 → 复现」，并核对偏好读写；240 帧 120Hz 扫掠 `sweepMismatches=0`、`sweepDraws=0`、拖拽期 `dragDraws=0` 等既有不变量不变。

- **`test-panel-menu.sh`：235 checks。** 源码门改盯「两个按钮都不是 destructive」+「`bezelColor = accessibleAccentFill`」+「白字」，`PanelShortcutMenuHarness` 逐项校验非 destructive、标题不变、取消不染色、填充为蓝且对比度 ≥4.5（浅/深两种外观各算一次）。

- **回归**：`python3 -m unittest discover -s scripts/tests`（16 tests OK）、`blinkclip-core-tests`（**29 / 0 / 0**）全部通过。

## 1.0.30 · 2026-11-17（GitHub Releases）

框选辅助线回到用户要的形态：**贯穿全屏、跟着指针走的横竖两条实线**。1.0.26–1.0.29 那套「吸附窗口边缘 + 拖拽吸边 + 显示中线」整体撤销——窗口四边描线、8pt 拖拽吸附、「框选辅助 → 显示中线」设置项与它的三语文案全部删除，设置页截图页回到两张卡。辅线仍是独立图层、同步刷新，指针移动期间不重绘冻结快照，240 帧 120Hz 扫掠实测跟随偏差 **≤0.3pt**。与吸附无关的成果一条没丢：放大镜 20Hz + 静态缓存、事件路径零内容请求、覆盖层 `.stationary`、尺寸标签屏幕边界钳制、hover 高亮独立图层、窗口枚举 2Hz。CloudKit、签名与更新通道均无变更。

### 截图

- **辅助线恢复为贯穿全屏、跟随指针的横竖两条实线。** 水平线跨满整屏宽、竖线跨满整屏高，交点就是指针位置；样式 **1.5pt、`systemGray` 50%、实线**（`lineDashPattern = nil`）。位置只来自指针（`mouseMoved` / `mouseDragged` / `mouseEntered` → 控制器广播 → 各屏 `updateCrosshair(globalPoint:)`），每条轴一个独立 `CrosshairBandView`（各自一个 `CAShapeLayer`），写 frame 与 line path 在同一个 `CATransaction.setDisableActions(true)` 事务内完成并 `displayIfNeeded()` 同步显示——位置属于本次鼠标事件，不等下一轮 runloop。**指针移动期间整窗 `draw(_:)` 重绘 0 次**：冻结快照不参与辅线刷新。240 帧 120Hz 扫掠逐帧断言（≤1pt）0 失败，逐帧数据落盘后独立复算 **`max|dx| = 0.3pt`、`max|dy| = 0.3pt`**（设备像素对齐取整，单帧 ≤0.5pt）。多屏：控制器把同一个屏幕坐标广播给各屏，每屏只写需要的那一轴——水平线跨屏连续，竖线只在指针所在屏。可见性：`.idle` / `.drawing` 显示，`.selected` / 滚动截图 / 编辑器接管隐藏。

- **窗口吸附式辅助线、拖拽吸边与「显示中线」设置项整体移除。** 删除 `SnapGuideView`（窗口四边描线 + 可选中线）、`SnapHighlightView`（吸附边 2pt 高亮），以及拖拽吸附整条链路：`showsDragSnap`、`dragSnapDistance = 8`、`DragSnapEdge`、`dragSnapCandidates`、`dragSnappedEdges`、`refreshDragSnapHighlight()`、`snappedDragRect(_:)`、`dragSnapCandidatesForCurrentDrag()` 与三个鼠标回调里的吸附调用——拖着选框画框时，边就是指针所在位置，不再粘到窗口边。设置侧删除「框选辅助 → 显示中线」整组（`@State`、section、行、binding）与 `BlinkClipScreenshotSettings.snapGuidesCenterLinesKey/Enabled`、`ScreenshotSettingsCopy` 的 `guidesSectionTitle` / `centerLinesTitle` / `centerLinesSubtitle` 三个三语键；设置页截图页由三张卡回到**两张卡**（截图后行为 / 翻译），三语键数 **92 → 89**、截图表 **35 → 32**。`WindowDetector.cachedWindows` 只为拖拽吸附候选而存在，一并删除（仓库内已无引用）。

- **与吸附无关的成果全部保留。** 放大镜内容刷新 **20Hz + 静态部分缓存位图**（每帧只重绘放大区与数值行）；**事件路径零内容请求**（无 `lens-request`，面板由自己的 20Hz 定时器驱动，`NSApp.activate` 每会话一次）；覆盖层 `collectionBehavior` 含 **`.stationary`**（切 Space 不跟着滑走）；**尺寸标签屏幕边界钳制**；**hover 高亮独立图层**（`HoverHighlightView`，点击选窗口那一套）；**窗口枚举 2Hz**（静止 2s 暂停、hover 命中→未命中补采、浮层 bundle-id 按 pid 缓存）；选区外观仍在 `SelectionChromeView` 子图层、`SelectionView.draw(_:)` 只画冻结快照；MEAS signpost 保留（gate 默认关），`snap-guide` 埋点改名 `crosshair-guide`。选框本体（蓝 1pt 实线 + 横条/L 角标 + 蓝底白字尺寸标签）、系统十字光标、轻提示、编辑器 chrome 均未改。

### 测试

- **`test-capture-chrome-exclusion.sh`：345 checks + SEL 9 + REV 19。** `CaptureChromeExclusionHarness` 由吸附语义改写为辅线语义：240 帧 120Hz 扫掠（`sweepMismatches=0`、`sweepDraws=0`）、200 次移动 0 次 `draw(_:)`、两图层 1.5pt/实线/`systemGray` 50%、`.selected` 后隐藏、跨屏广播（水平线同 y 连续、竖线只在指针屏）、离窗口右边 3pt 拖动不吸附（`selectionRect.maxX == 指针 x`）、`selectionLocked` 与编辑器接管隐藏。源码门由 14 条吸附门换成 19 条 REV 门。

- **回归**：`test-capture-integration.sh`、`test-editor-chrome-parity.sh`（51 checks，5592/5592 像素一致、差集 0）、`test-ui-interaction.sh`、`test-overlay-opt.sh`（16 checks + 9 gates）、`test-toolbar-upload-removal.sh`（315 checks / 34 renders）、`test-settings-architecture.sh`（63 条布局契约）、`test-settings-localization.sh`（89 键）、`python3 -m unittest discover -s scripts/tests`、`blinkclip-core-tests`（29/0/0）全部通过；`build-app.sh release universal` EXIT=0（x86_64 + arm64），`codesign --verify --deep --strict` exit 0。

## 1.0.29 · 2026-11-17（GitHub Releases）

框选覆盖层自身开销再降一档：120Hz 合成指针流实测，三项改动合起来把「我们代码」的合计从 **5.95–6.40 点降到 2.50–3.29 点**（−45%～−61%）。窗口枚举从 8Hz 降到 2Hz，并加了两条「该省就省」的规矩——指针静止 2 秒后暂停枚举、hover 由命中转为未命中时补采一次；放大镜内容刷新 30Hz → 20Hz，静态部分离线渲染成位图后复用，每帧只重绘放大区与数值行；鼠标事件路径上不再请求放大镜内容，改由 20Hz 定时器统一驱动。吸附辅助线、拖拽吸附、窗口中线、放大镜的坐标与色值全部保留，功能未变。CloudKit、签名与更新通道均无变更。

### 性能

- **覆盖层窗口枚举 8Hz → 2Hz，单项 2.2–2.7 → 0.4–0.7 点。** 窗口列表仍是「开场枚举一次 + 定时增量刷新」的结构，只是刷新周期从 125ms 放宽到 500ms；鼠标移动只扫这份缓存，不再自己发起枚举。两条配套规矩让降频不变成漏采：指针**静止 2 秒**后停掉定时器（下一次指针事件立即恢复），hover 由**命中转为未命中**时立刻补采一次（0.25s 下限，同一片空区域不重复补采，否则空白桌面会退回逐事件扫描）。浮层窗口的 bundle-id 查询**按 pid 缓存**，不再每次枚举都问一遍。

- **放大镜内容刷新 30Hz → 20Hz，静态部分进缓存位图。** 面板的圆角背景与三条提示行属于不随指针变化的内容，现在**离线渲染成一张位图**后每帧复用；每次刷新只重绘放大区（放大的像素）与数值行（坐标、色值）。每帧中位耗时 660–917µs → 468–805µs。

- **鼠标事件路径不再请求放大镜内容，该项 0.6 → 0.1–0.2 点。** 删除每个指针事件都会发出的 `lens-request`：面板改由控制器自己的 **20Hz 定时器**按固定频率读指针位置，**事件路径零请求**（`lens-request` 从 119.7 次/秒降到 20.1 次/秒），末尾仍补一次尾随刷新，末位置不会丢帧。

- **合计：覆盖层自身开销 5.95–6.40 → 2.50–3.29 点（120Hz 合成指针流实测）。** 空白桌面场景 5.95 → 3.23–3.48，跨窗切换 6.40 → 2.50–2.92，两段都落在既有 **<3%** 的口径内。跨窗场景修复前后 hover 目标切换都是 2.7 次/秒、`snap-guide` 与 `hover-highlight` 次数一致——降频没有让吸附少画一次线。

- **功能未变。** 吸附辅助线（含可选窗口中线）、拖拽期吸附（3pt 吸附 / 10pt 不吸）、放大镜的坐标与色值、空白桌面隐藏全部由 harness 实测断言；MEAS 埋点保留，`BLINKCLIP_OVERLAY_PERF=1` 时才输出。

### 测试

- **新增 `test-overlay-opt.sh`。** 源码门 9 项断言三项改法及其不变量（2Hz 枚举 + 静止暂停 + 未命中补采、20Hz 放大镜由自己的时钟驱动、事件路径零请求、pid 缓存），另含 `DESIGN.md` 口径门与 harness 断言门；harness 用**生产**的放大镜面板与采样器离屏跑合成快照，实测坐标映射、色值、缓存 chrome 与活动放大区。该脚本已注册进 `replica/scripts/test-affected.py`（`overlay-opt` 测试项 + `vendor-capture-gate` / `vendor-ui` / `design-doc` 规则）。

- **回归**：`test-capture-chrome-exclusion.sh`（356 条断言 + SEL 9 + SG 23）、`test-capture-integration.sh`、`test-editor-chrome-parity.sh`（51 条，5592/5592 像素一致）、`test-ui-interaction.sh`、`test-toolbar-upload-removal.sh`、`test-settings-architecture.sh`（布局契约 63 条）、`test-settings-localization.sh`、`python3 -m unittest discover -s scripts/tests`、`blinkclip-core-tests`（29/0/0）全部通过；`build-app.sh release universal` EXIT=0（x86_64 + arm64），`codesign --verify --deep --strict` exit 0。

## 1.0.28 · 2026-11-17（GitHub Releases）

框选拖拽期也能吸附窗口边缘：选区四条边各自吸附同轴最近的窗口边（严格 <8pt），只高亮被吸附的那一条，松开即清除；拖拽全程不再重绘冻结快照——选区外观搬进独立 `SelectionChromeView` 子图层，`SelectionView.draw(_:)` 只画快照（120 次拖拽采样实测 0 次调用）。覆盖层窗口加入 `.stationary`，切换 Space 时不再跟随滑动；空白桌面的 hover 清理短路，不再每次指针移动都开一个空事务。选框本体与编辑器 chrome 仍逐像素一致（5592/5592，差集 0）。本次没有新增设置行：截图设置页在 648×600 出货窗口里已无剩余高度。CloudKit、签名与更新通道均无变更。

### 框选

- **拖拽期吸附窗口边缘（同轴、严格 <8pt）。** 拖着选框画框时，四条边**各自**找与它**同轴**的最近窗口边（竖边对候选窗口的 `minX`/`maxX`，横边对 `minY`/`maxY`），距离**严格小于 8pt（`dragSnapDistance`）**才吸附；8pt 整不吸，10pt 也不吸。候选来自开场枚举的 8Hz 窗口缓存加上按下时指针下的窗口，按 `isSelectableCaptureTarget` 与 `isProductChrome` 过滤，所以放大镜、拖拽提示芯片这类本产品浮层不会把自己描进去。吸附只改几何：提交时仍用吸附后的 rect 从**拍摄前**的冻结快照里裁剪，成图像素跟着边缘走。

- **只高亮被吸附的那条边。** 新增 `SnapHighlightView`（独立 `CAShapeLayer`）：**2pt、100% `systemGray` 实线**，与 1.5pt / 50% 虚线的窗口辅线同一色系但更重，一眼能看出是**哪一条**边被粘住；没被吸附的边不画。几何与线段集合都没变时 `place()` 提前返回，0 次图层写入；`mouseUp` 清除，也包括 `selectionInteractionEnabled` 中途转 false 的提前返回分支——松手后不会残留高亮。

- **拖拽期 0 次重绘冻结快照。** 选区外观（暗化挖孔、1pt 实线边框、8 个手柄、蓝底白字尺寸标签、滚动截图红框）原来在 `SelectionView.draw(_:)` 里画，于是每个指针事件都要重绘整屏冻结快照（2x 屏上是几十 MB）。现在它整体搬进 `SelectionChromeView` 子图层：一次拖拽事件只做 `CATransaction.setDisableActions(true)` 事务内的几何/path 写入 + `displayIfNeeded()`，`SelectionView.draw(_:)` 只剩「画冻结快照」一件事。harness 实测 120 次拖拽采样 `draws=0`、`repaintScheduled=false`，`chromeWrites` / `highlightWrites` 各 120 次；两个视图都不吃指针（`hitTest` 返回 nil），绘制仍走同一个 `drawSelectionChrome`，编辑器 chrome 与覆盖层仍逐像素一致（5592/5592，差集 0）。

- **覆盖层加 `.stationary`。** `collectionBehavior` 变成 `[.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]`：切 Space 时覆盖层留在自己的屏幕上，冻结快照不会跟着 Space 动画滑走、十字光标也就不会落到错的像素上。

- **空白桌面 hover 清理短路。** `clearHover()` 在「没有 hover 目标、辅线也已隐藏」时直接返回，不再每次指针从空白桌面划过都 `CATransaction.begin/commit` 一次；只有真的留着一条要清的辅线时才去刷新。

- **锁定纵横比时不吸附，边被拉反时整轴回滚。** 比例锁的拖拽本来就必须保住用户要的比例，粘住一条边会静默改比例，所以 `aspectRatio != nil` 时整段跳过吸附；比两条吸附距离还薄的框可能把左右（或上下）两条边拉过彼此，此时该轴回滚到原始 rect 并撤掉这两条边的高亮，不会出现负宽度。

- **本次不加设置开关。** 拖拽吸附默认开（`SelectionView.showsDragSnap = true`），因为截图设置页在 648×600 的出货窗口里已经没有空余高度——再加一行会让「框选辅助」卡底部越过视口 53pt，直接破坏 `SettingsArchitectureHarness` 的逐卡口径。取舍写进了 `DESIGN.md`。

### 测试

- **吸附几何与「拖拽期不重绘」都是实测出来的。** `CaptureChromeExclusionHarness` 用真实 `NSEvent` 走 `mouseDown` / `mouseDragged` / `mouseUp`：3pt 处吸附后几何差 **0**；阈值边界 7.5pt 吸附、8.0pt 不吸（`maxX` 508）、10.0pt 不吸（510）；只吸附同轴边；高亮出现且只有 1 段、2pt；松手后清除；120 次采样 `draw(_:)` **0** 次、无重绘调度；再用生产 `ScreenCapturer.crop` 成图验证裁剪位置与吸附后的 rect 一致。断言总数 **356 条**，SEL 标签源码门 9 条、SG 辅线源码门 **23 条**（只加严没放宽：新增 9 条覆盖拖拽吸附、`SelectionChromeView` 与 `clearHover` 短路）。

- **回归**：`test-capture-chrome-exclusion.sh`（356 条断言 + SEL 9 + SG 23）、`test-capture-integration.sh`、`test-editor-chrome-parity.sh`（51 条，5592/5592 像素一致）、`test-ui-interaction.sh`、`test-settings-architecture.sh`（布局契约 63 条）、`test-settings-localization.sh`、`test-toolbar-upload-removal.sh`、`python3 -m unittest discover -s scripts/tests`、`blinkclip-core-tests`（29/0/0）全部通过；`build-app.sh release universal` EXIT=0（x86_64 + arm64），`codesign --verify --deep --strict` exit 0。

## 1.0.27 · 2026-11-17（GitHub Releases）

框选覆盖层的移动开销减半：同窗移动与跨窗切换在 120Hz 指针流下由 23.1% / 22.4% 降到 12.2%（−47% / −46%）。做法是把空闲态每次指针事件都要做的重活改成限频或一次性：放大镜内容刷新合并到 30Hz 单调度器、像素采样改为快照解码缓存、hover 高亮改为独立图层、激活调用每会话一次、光标提示 60Hz。功能零削减——放大镜、吸附辅助线（含可选中线）、hover 挖洞 + 蓝框 + 尺寸标签、拖拽框选全部保留。CloudKit、签名与更新通道均无变更。

### 性能

- **框选覆盖层移动开销减半。** 同窗移动 / 跨窗切换在 120Hz 指针流下 **23.1% → 12.2%** 与 **22.4% → 12.2%**（−47% / −46%）；60Hz 下 17.0% → 10.5%、15.1% → 10.5%；静止 1.0–1.2% → 0.8%。

- **放大镜内容刷新合并到 30Hz（带尾随刷新）。** 指针事件只写入「待刷新」状态，像素采样 + 面板重绘 + 跟随定位由**一个** 30Hz 调度器统一驱动：距上次应用 ≥33ms 就立即应用，否则只挂一个尾随任务，**停针时末位置一定会被应用、不会丢帧**。同一像素 + 同一屏幕 + 同一格式时跳过重绘，只校正面板位置。原来面板自带一份每事件定位监听（与覆盖层重复，每个事件两次 `setFrameOrigin`），现已并入同一刷新。

- **像素采样改为快照解码缓存。** 旧实现为读一个像素，把整张冻结快照（3360×2100 px）栅格化进 1×1 上下文——每个指针事件重绘约 700 万像素。现在每个快照**解码一次**成 device-RGB 缓冲、按 `(y*width+x)*4` O(1) 索引，像素值与旧实现逐值一致（同一次 1:1、`.none` 插值绘制）；快照按引用身份判定，覆盖层整会话只解一次，关闭时释放（约 28MB）。

- **hover 高亮改为独立图层。** 窗口悬停的挖洞遮罩 + 1pt 强调色边框 + 尺寸标签原来在 `SelectionView.draw(_:)` 里画，于是**每次换窗都要重绘整屏冻结快照**再盖遮罩。现在它由 layer-backed 子视图 `HoverHighlightView` 绘制，换窗只重画这一层；绘制仍走共享的 `drawSizeLabel`，尺寸标签几何与编辑器完全同源。进入选中/拖动状态时高亮统一隐藏，不会残留在编辑器选框上。

- **面板调色板与路径只解析一次。** 圆角背景路径按尺寸缓存、面板底色按 appearance 缓存（`viewDidChangeEffectiveAppearance` 失效）、两套段落样式与三套属性字典改为静态；原来每帧要建 2 个 `NSMutableParagraphStyle` + 3 个属性字典 + 6 次 `UserDefaults` 读取。

- **`NSApp.activate` 每会话一次。** 覆盖层呈现时已领过前台，`mouseMoved` 不再**逐事件**尝试激活，只在会话内补一次重试。

- **光标提示 60Hz。** 拖拽提示芯片的跟随定位合并到 60Hz + 位置未变则跳过；芯片是静态圆角矩形，60Hz 与逐事件无可感差异。

### 说明（<3% 口径）

- **绝对 CPU 达不到 3%，因为平台下限本身高于 3%。** 消融实测：同一 harness 同一构建把覆盖层的鼠标处理改成空实现（只剩窗口收事件），120Hz 下**仍是 8.2%**；一个 20 行的「最小空覆盖层」App 单独测是 **4.4% @120Hz**（1.4% @30Hz），且 CPU 与事件率线性（30Hz 4.0% / 60Hz 5.6% / 120Hz 8.2% / 240Hz 12.0%）。也就是说「全屏覆盖层在指针下 + 每事件唤醒」这件事本身按 120Hz 计就要 8–9 点，**这部分不是应用代码开销**。

- 按「覆盖层自身新增」口径（减去同构建零处理下限）：**修复前 14.0 点 → 修复后 3.0 点（约 −79%）**。剩余热点是平台事件投递加一个 30Hz 面板重绘，建议接受；再降只有「放大镜降到 15Hz（跟随可见跳动）」「放大镜改 CA 图层拼装（要重做视觉比对）」「把 HUD 并进覆盖层窗口（会改掉 HUD 独立窗口的会话排布与截图排除契约）」三条路，都不划算。

### 测试

- **功能未退化，逐张截图取证。** hover 挖洞像素探针：指针在窗口 A 时 A 区未被压暗 `(29,83,119)`、B 区被压暗 `(16,46,66)`，移到 B 后反转 `(16,46,65)` / `(29,83,120)`；蓝底白字尺寸标签仍是 3721 个 `#007AFF` 胶囊像素；吸附辅助线仍是 `systemGray` 50% / 1.5pt / **6/4 虚线**（实测 run 长度 6.5/3.5pt）；放大镜坐标 `800, 1200`、色值 `#1D5377` 与实际像素一致，两个位置的内容差异 bbox 覆盖整块放大区（说明 30Hz 刷新确实在更新）；拖拽框选后编辑器正常接管、**无残留悬停蓝框**。

- **回归**：`test-capture-chrome-exclusion.sh`（327 条断言）、`test-capture-integration.sh`、`test-editor-chrome-parity.sh`、`test-ui-interaction.sh`、`test-toolbar-upload-removal.sh`、`python3 -m unittest discover -s scripts/tests`、`blinkclip-core-tests`（29/0/0）全部通过；`build-app.sh release universal` EXIT=0，`codesign --verify --deep --strict` exit 0。

- **harness 断言未放宽**：`SnapGuideGeometry` 原来假设 `SelectionView` 只有 1 个子视图，新增的 hover 高亮图层是第 2 个；现在按类型名定位 guide 并单独统计高亮层，断言改为「恰好 1 个 guide 图层 + 1 个 hover 高亮图层 + 没有自绘指针」，guide 仍必须唯一、指针仍不得自绘。

## 1.0.26 · 2026-11-17（GitHub Releases）

框选期的辅助线从「跟随光标坐标的贯穿十字线」改为「吸附光标下窗口的四边描线」：线由 hover 目标决定，同一窗口内移动不写图层、换窗直接跳变、空白桌面隐藏；可选叠加窗口水平/垂直中线（设置页「截图 → 框选辅助 → 显示中线」，默认关）。窗口列表改为开场枚举一次 + 8Hz 增量刷新缓存，鼠标移动只扫缓存；覆盖层只改内容视图并同步 `display()`。系统十字光标保留不动，多屏各自吸附（含 Y 轴翻转）。CloudKit、签名与更新通道均无变更。

### 截图

- **辅助线改为吸附式。** 不再画穿过鼠标点的横竖两条贯穿线，改为用 **1.5pt `systemGray` 50% 虚线（6/4）** 描出**光标下窗口的四条边**；可选叠加该窗口的水平/垂直中线（设置项「显示中线」`blinkclip.screenshot.snapGuides.centerLines`，默认关，三语齐备）。线跟随 **hover 窗口**而不是光标坐标，写图层在 `CATransaction.setDisableActions(true)` 事务内完成后同步 `displayIfNeeded()`，因此线属于本次鼠标事件、不等下一轮 runloop。

- **同窗口零重绘、跨窗口跳变、空白隐藏。** `SnapGuideView` 只有一条 `CAShapeLayer` 与一条 path（四边 + 可选中线作为同一 path 的子路径），`place()` 在 `rect == placedTarget` 且中线开关未变时**提前返回**：同一窗口内怎么移动都是 0 次图层写入、0 次 `draw(_:)`；换到另一个窗口直接跳变（不插值、不做隐式动画）；光标落在空白桌面则整条辅助线隐藏。

- **8Hz 窗口枚举缓存 + 目标未变提前返回。** 打开覆盖层时枚举一次窗口列表，之后按 8Hz 刷新缓存（同一时刻只有一次枚举在飞）；`mouseMoved` 只在缓存里做命中扫描，不触发枚举；命中后若 `windowID` / 描线矩形都没变就直接返回，连 hover 回调和 `needsDisplay` 都不发。

- **排除本产品自身的浮层。** 枚举阶段按 `isProductChrome` 丢掉本进程的 HUD（放大镜镜片、拖拽提示芯片）与**同 bundle 孪生实例**的 floating 及以上窗口，否则光标芯片会被自己描一圈；控制器另外按自身窗口号过滤正在预备的池化覆盖层。

- **保留系统十字光标，多屏各自吸附（含 Y 轴翻转）。** 指针仍是 `NSCursor.crosshair`（cursor rect + 激活后 `set()`），本次不新增任何自绘或隐藏；每块屏幕的遮罩只处理落在自己 `frame` 内的指针，不做跨屏广播，所以不会串位；CG→AppKit 的 Y 翻转在全局坐标里只做一次（主屏高度），与窗口在哪块屏幕无关。

- **选框本体不变。** 蓝色 1pt 实线边框、边中点横条（20×4pt 圆角 2pt）、四角 L 形角标（12×2pt 沿角内侧）、蓝底白字尺寸标签（13pt semibold、内边距 10×6、圆角 6pt）全部保持原样。

### 测试

- **实测：120Hz 帧序列 240/240 命中、同窗口画圈 0 重绘、静止 CPU 0.8%。** 120Hz 采样下 240 帧全部描到光标所在窗口（240/240）；在同一窗口内画圈移动 200 个点，`SnapGuideView` 的图层写入 0 次、`draw(_:)` 重绘 0 次、hover 目标变化 0 次；指针静止时覆盖层 CPU 占用 0.8%（8Hz 枚举缓存）。
- **`CaptureChromeExclusionHarness` 增加吸附辅助线断言**：只有一条 guide 图层与一条 path、四边就是目标矩形（描边内缩半个线宽）、中线开关只增加两条子路径且不移动矩形、200 点画圈零写入、换窗跳变、空白隐藏、样式常量（1.5pt / `systemGray` 50% / `[6,4]`）；源码门同时断言 8Hz 缓存常量、`place()` 提前返回、`WindowDetector` 的自身与孪生排除，以及「无自绘光标、无 hide/unhide」继续成立。

## 1.0.25 · 2026-11-16（GitHub Releases）

框选期的十字光标改回系统光标（硬件合成、零延迟），删除此前的「自绘光标 + 隐藏系统光标」机制：没有隐藏就没有需要恢复的隐藏，「特殊时序下光标可能长时间隐藏」这一类失败模式被结构性消除。贯穿辅助线仍在独立图层，改为同步刷新并关闭隐式动画，样式降为低对比细实线（1.5pt、灰 50%）。选框本体保持不变。CloudKit、签名与更新通道均无变更。

### 截图

- **框选十字光标改回系统光标。** 1.0.24 的补丁让「隐藏系统光标 + 覆盖层自绘指针」这条路线本身带着两个失败面：系统光标的隐藏/恢复是进程级计数，AppKit 会丢弃非前台 App 的光标调用，一旦恢复调用被吞而计数已归零，就没有路径再补（真机上表现为光标长时间不可见）；而自绘光标由 App 图层绘制，永远比 WindowServer 的硬件光标晚一个显示帧。现在指针直接用 `NSCursor.crosshair`（`resetCursorRects()` 注册整视图 cursor rect，覆盖层激活后再 `set()` 一次），**不再自绘、不再隐藏系统光标**——自绘光标视图、pointer-drawn 状态回调与整套光标隐藏器（计数守恒状态机、非激活延后恢复、0.5s 读回看门狗）全部删除，全仓库再无 cursor hide/unhide 与 CG 光标隐藏调用。没有 hide 就没有需要恢复的 unhide，此前的整类失败模式因此不再成立。

- **贯穿辅助线改为独立图层、同步刷新，样式降为低对比细实线。** 辅线仍不住在 `draw(_:)` 里（每个遮罩各自持有两条独立图层），但位置更新改为在同一次 `CATransaction.setDisableActions(true)` 事务内写 frame 与 line path 后 `displayIfNeeded()` 同步显示，**关闭了此前会让线「骑」着 0.25s 隐式动画追指针的图层动作**：位置属于本次鼠标事件，不等下一轮 runloop。样式从「白 42% 1pt 压黑 35% 2pt 衬线」降为 **`systemGray` 50%、1.5pt、实线**（`lineDashPattern = nil`），按设备像素网格对齐。低对比实线是刻意取舍：指针是零延迟的硬件光标，App 侧图层最多晚一个显示帧，实线 + 半透明灰让这点偏差几乎看不出来；实线也是用户明确要求——虚线在穿越点反而更难读。实测 300 / 1200 pt/s、浅底与深底各一组，**辅线中心与指针位置偏差 max 0.25pt**（= 半个设备像素），移动期间整窗 `draw(_:)` 重绘 0 次。

- **选框本体不变。** 蓝色 1pt 实线边框、边中点横条（20×4pt 圆角 2pt）、四角 L 形角标（12×2pt 沿角内侧）、蓝底白字尺寸标签（13pt semibold、内边距 10×6、圆角 6pt）全部保持 1.0.22 以来的形态，本次只改框选期的指针与辅线，未改动选框、手柄、标签的几何与颜色。

- **轻提示底盘去掉 1pt 深色描边。** 轻提示底盘去掉 1pt 深色描边（浅色壁纸上看起来像黑框），保持尺寸/圆角/材质/文案/位置不变。

### 测试

- **`CaptureChromeExclusionHarness` 改为 210 checks**：删除隐藏器相关的 54 条光标单测，新增「只有两条辅线子视图（无第三指针视图）」「辅线交点 ≤1pt」「1.5pt / 实线（无 dash pattern）/ `systemGray` 50% 图层常量」「200 次移动 0 次 `draw(_:)`」「四种隐藏条件」「跨屏只画水平线」，以及**五轮开关期间拦截 cursor-hide 入口并断言 0 调用**。源码门升级为 CUR4 九条：自绘光标符号消失、全仓 Swift 无 hide/unhide/CG 隐藏调用、系统 crosshair（cursor rect + set）、独立图层、同步 display、低对比样式、可见性条件、harness 0 调用证明、DESIGN 约定。真机按「⌘⇧A 后 10ms 内开始拖动 → 松手 → 0.8s 后 Esc」连跑 10 次，关闭后 0.2s / 1s / 3s 光标全部可见（10/10 轮、30/30 次读数），独立 200ms 探针整段 282 个采样全 visible、0 hidden。

## 1.0.24 · 2026-11-16（GitHub Releases）

修复框选期间系统光标在特殊时序（覆盖层首帧未出现就开始拖动）下可能长时间保持隐藏的问题。光标隐藏改为计数守恒状态机；App 非激活时把恢复延后到重新激活；覆盖层关闭后 0.5s 看门狗兜底，任何离开路径都保证光标恢复。CloudKit、签名与更新通道均无变更。

### 截图

- **修复框选期间系统光标可能长时间保持隐藏。** 1.0.23 真机回归：⌘⇧A 之后在覆盖层首帧出现**之前**就开始拖动，松手时 App 失去激活，再按 Esc 关闭覆盖层，系统光标一直不可见（实测约 96 秒，直到切到别的 App 才恢复）。根因是旧的恢复在 App 非激活时当场调 `NSCursor.unhide()`，这个调用被 AppKit 丢弃，而「已恢复」的标志已经置位，随后的 `tearDown` / `deinit` 全部直接返回，再没有任何路径补一次。

- **光标隐藏改为计数守恒状态机。** `hideDepth` 是 0/1 状态机：一次读回确认成功的 hide 恰好换一次 unhide，重复 `hide()` 被直接拒绝（第二次 hide 需要第二次 unhide，多减一次就会偷掉别人的隐藏），`performUnhide()` 是唯一出口且拒绝在 0 时执行；另有进程级 `ownedHides` 守卫，已释放会话留下的激活重试不会偷走新会话的隐藏。

- **非激活时把恢复延后到重新激活。** `restore()` 发现 App 不在前台就不再当场 unhide（会被丢弃），而是把隐藏留在账上、把恢复挂到一次性的 `didBecomeActive`，重新激活后只减一次——这正是此前「失去激活 → 光标一直不可见」的那条路径。

- **覆盖层关闭后 0.5s 看门狗兜底，任何离开路径都保证光标恢复。** 选区提交、`tearDown`、失去激活、遮罩窗口 `willClose` 之后 0.5s 读回 `CGCursorIsVisible`：仍然隐藏就补一次 unhide 并写日志；读回接口不可用时无条件补一次（多一个光标好过没有光标）；`NSApp.willTerminate` 走同步兜底（终止时没有下一个 run loop）。看门狗强引用 hider，控制器先释放也能跑完。

### 测试

- **`CaptureChromeExclusionHarness` 的光标断言由 229 条扩到 283 条**（新增 8 组 54 条）：非激活恢复不当场 unhide、激活后恰好一次、unhide 被吞时看门狗只补一次、读回缺失时盲补一次、从未隐藏过会话不偷 unhide、按真机时序（先失去激活再 `tearDown`）端到端收尾、看门狗在控制器释放后仍执行、连续 5 次开关计数不漂移、已释放会话的激活重试不偷新会话的 hide。真机按同一时序连跑 10 次，关闭后 `CGCursorIsVisible` 全部 visible（证据 `evidence/patches/cur2-report.md`）。

## 1.0.23 · 2026-11-16（GitHub Releases）

框选期的十字光标并入覆盖层自绘：光标不再由窗口服务器单独绘制，而是和贯穿屏幕的横竖辅线放在同一个图层、同一次提交里移动，「辅线追着光标跑」的那一帧相对延迟因此消失。覆盖层期间隐藏系统光标，退出时在所有路径幂等恢复；隐藏确认不了就退回系统光标 + 辅线，不会出现两个光标。自绘光标与辅线均不入成图。CloudKit、签名与更新通道均无变更。

### 截图

- **框选期把十字光标并入覆盖层自绘，与辅线同一图层同一次提交移动。** 系统光标由窗口服务器按自己的节奏绘制，App 侧对辅线的任何图层更新都必然比它晚一帧，这就是「辅线追着光标跑」的来源——无论辅线那条路径本身多便宜都消不掉。现在光标是 `SelectionView` 里的一个图层子视图（`CrosshairCursorView`：横竖各 18pt、1pt 白线压 3pt 深色描边，中心留 2pt 空隙以便看清瞄准的那一个像素），和两条贯穿辅线在**同一个 `updateCrosshairLayers()`、同一次 `CATransaction.setDisableActions(true)`** 里写 frame，并且共用同一个设备像素对齐点，于是「光标 + 辅线」是一帧内容、相对位移恒为 0。实测 300pt/s 与 1200pt/s 匀速扫描、浅底与深底各一组、250Hz 合成画面采样，**自绘光标中心与辅线交点的偏差全程 0px**（最大 0，p99 0），移动期间整窗 `draw(_:)` 重绘 0 次。

- **覆盖层期间隐藏系统光标，退出时在所有路径幂等恢复。** 自绘光标只有在系统光标让位时才成立，所以进入框选（`NSApp.activate` 落地之后，因为 `NSCursor.hide()` 只在 App 持有前台时才被采纳）先 `NSCursor.hide()`，再用窗口服务器读回 `CGCursorIsVisible()` 确认它真的不再绘制，确认成功才开始自绘。**选区提交、会话结束/取消/失败、覆盖层失去激活、控制器释放**四条退出路径走同一份带幂等标志的恢复，一次 hide 只换一次 unhide，重复调用不会多减一次（删掉别人的隐藏），也不会漏掉一次（把用户留在没有光标的状态）。

- **隐藏失败回退为系统光标 + 辅线，不会出现双光标。** 读回接口取不到符号、隐藏前就报不可见、或隐藏后仍然可见，都判为「无法确认」：立刻 `unhide()` 把这次隐藏配平、写一条日志，本会话保持系统光标并把自绘光标关掉、只画辅线。`NSCursor.hide()` 在激活尚未落地时会被系统忽略，所以失败最多重试三次后停手，不再和系统抢光标。两种失败模式（读回缺失、hide 被忽略）都由新增的 `CaptureChromeExclusionHarness` 断言覆盖，hider 走注入的驱动，测试期间不碰真实光标。

- **自绘光标与辅线都不进入成图。** 两者都是遮罩窗口里的图层内容，不是 `draw(_:)` 画进快照的像素；成图仍然取自遮罩出现**之前**的预抓屏裁剪，遮罩窗口本身仍在会话抓屏排除集合里。本次没有改动任何成图/裁剪代码。

## 1.0.22 · 2026-11-16（GitHub Releases）

编辑器选框与框选覆盖层的 chrome 合并成一套：进出编辑器同样的 1pt 实线边框、边中点横条、四角 L 形角标与 22×22pt 命中区，编辑器不再叠一层圆点和虚线。发布链路新增源码指纹护栏，构建前作废过期架构缓存、产物落地即封存、公证前复核。CloudKit、签名与更新通道均无变更。

### 编辑器

- **编辑器选框 chrome 与框选覆盖层统一。** 编辑器那一层改前自己画一套：2pt `[6,4]` 虚线边框、8 个 8pt 圆点手柄、12×12pt 命中区；覆盖层画的是 1pt 实线、20×4pt 边中点横条、12×2pt 四角 L 角标、22×22pt 命中区。两套同时上屏，松手进编辑器就能看到「虚线圈 + 圆点 + 横条 + 角标」叠在一起。现在编辑器只有这一套：**1pt 实线边框、边中点横条、四角 L 形角标、22×22pt 命中区**，编辑器重复绘制的圆点与虚线已删除。

- **两侧改用同一个绘制函数，并以逐像素 parity 断言锁死。** 边框、8 个手柄、尺寸标签与抓取范围全部收进覆盖层的 `SelectionView.drawSelectionChrome(in:rect:showsHandles:sizeLabel:)`，编辑器的 `SelectionChromeOverlay` 只决定「什么时候画、命中谁」，不再自带形态与常量。新增 `EditorChromeParityHarness` 与 `replica/scripts/test-editor-chrome-parity.sh`：离屏渲染两侧逐像素比对强调色实心像素集合必须完全相同（编辑器多画一个圆点或一段虚线即失败），另断言边框实线无虚线段、横条 20×4pt、L 角标 12×2pt、圆点数为 0，以及角内 9pt 按下可缩放、12pt 按下不命中。

### 发布护栏

- **构建前按源码内容指纹作废过期架构缓存。** SwiftPM 只按 mtime 判断要不要重编，源文件时间不前进（`cp -p`、`git checkout` 还原旧时间、共享 scratch）时会静默复用过期 `.o`，产出「版本号是新的、代码是旧的」包，而打包脚本毫无察觉。新增 `replica/scripts/source-fingerprint.py`（`digest` / `seal` / `verify`）：`build-app.sh` 每次构建先算源码集（`Sources`、`Vendor`、`Assets`、`Package.swift`、`package.json`）的内容指纹，与 scratch 里记录的指纹不一致就清掉 `architectures/` 与 `build.db` 后重建（保留 `artifacts`/`checkouts`，不重新下载 Sparkle），指纹不变则复用缓存。

- **产物落地后 seal，公证前 verify。** 构建完成后断言可执行文件比所有源码输入新，并把源码指纹、git 提交、各可执行文件 sha256 写进 `BlinkClip.build-manifest.json`；`build-notarized.sh` 在公证前与 `validate.sh` 在验证前都跑 `verify`，**源码指纹 / 版本 / 可执行文件 sha256 / 时序任一不一致即中止发布**，签名清单同时记下 `source_digest` 与 `source_commit`，事后仅凭 DMG 与清单就能核对它由哪份源码构建。

## 1.0.21 · 2026-11-16（GitHub Releases）

框选覆盖层三处细节收紧：十字辅线改由独立图层驱动，指针移动期间不再重绘整窗快照；四种状态的边框线宽统一成 1pt；操作手柄由圆点换成边中点横条加四角 L 形角标，命中区扩大到 22×22pt。CloudKit、签名与更新通道均无变更。

### 截图

- **框选十字辅线改由独立图层驱动，跟随指针不再等整窗重绘。** 辅线（1pt 白色 42% 压 2pt 黑色 35% 衬线）此前画在遮罩的 `draw(_:)` 里，每个鼠标事件都要把整屏快照重新合成一次才能上屏；现在每块屏幕的遮罩各自持有两条独立图层（`CrosshairBandView` 的 backing layer 加内部 core 子层），`mouseMoved` / `mouseDragged` / `mouseEntered` 只改这两条图层的 `frame` 并在 `CATransaction.setDisableActions(true)` 里提交。实测效果：**指针移动期间整窗重绘次数为 0**（改前同一测法约 33 次/秒、事件到重绘中位 3.7ms），事件内约 0.02ms 就改完图层，**停针后不再出现追帧**（改前 1500pt/s 收尾时线还差 18.5pt）。多屏行为不变：控制器把同一个屏幕坐标广播给各屏遮罩，每屏只写自己需要的那一轴，水平线跨屏连续、竖线只出现在指针所在屏。

- **四种状态的边框线宽统一为 1pt（Retina 2px）。** 空闲悬停、拖动中、已选中、滚动截图四条边框改前分别是 3pt / 2pt / 2pt / 3pt（2x 下 6 / 4 / 4 / 6 设备像素），用户报的「悬停比框选粗」就是 3pt 对 2pt；现在四态统一 `borderWidth = 1`，描边按 `insetBy(-borderWidth / 2)` 贴选区外侧，正好压在外沿一圈、不侵入选区内像素。滚动截图的红色仍是防渗色标记（语义不变），外扩逻辑保留。

- **操作手柄由圆点改为边中点横条 + 四角 L 形角标，命中区扩大到 22×22pt。** 上下边中点是 20×4pt 水平横条（圆角 2pt），左右边中点是 4×20pt 竖直横条，横条以边线为中心上下各占一半；四角是两段 12pt 长、2pt 厚的直角线段沿角的内侧绘制，与 1pt 边框连成一体。手柄几何按屏幕像素网格对齐（2x 下 20×4pt 正好 40×8px，不出现 41×9 的模糊边）。抓取范围由 `handleSize 8` 圆点、12×12pt 命中区扩大到 **22×22pt**，八个手柄 ±10pt 内都能命中。颜色仍是覆盖层统一的主色。

## 1.0.20 · 2026-11-16（GitHub Releases）

框选覆盖层换成蓝色系：实线边框、蓝底白字尺寸标签、贯穿屏幕的十字定位辅线，覆盖层元素一律不入成图；四类轻提示的停留时长回到规范的 1.3s + 0.2s，修掉主线程忙时提示被拖到约 2.7s 的问题；面板卡片单击即复制并收起面板。CloudKit、签名与更新通道均无变更。

### 截图

- **框选覆盖层改版。** 选框边框、8 个手柄、尺寸标签底色与空闲态窗口悬停边框统一用系统强调色蓝（`NSColor.controlAccentColor`）；边框由绿虚线改成**实线**（2pt，悬停 3pt），绿虚线不再出现。滚动截图的红色边框是防渗色标记，语义不同，保持红色。

- **尺寸标签蓝底白字。** 蓝底 + 白色 13pt semibold 等宽数字，文案用乘号写法（如 `500 × 260`，滚动截图缩放时追加 `(67%)`），内边距 10×6、圆角 6pt、带投影；贴在选区左上角上方 8pt，既不压进选区、也不贴住左上角手柄。

- **全屏十字定位辅线。** 鼠标移动时在每块屏幕的遮罩上画穿过鼠标点的 1pt 横线与竖线，延伸满本屏宽/高（Retina 按 0.5pt 网格对齐），白色 42% 压 2pt 黑色 35% 衬线，浅底深底都看得见；多屏并排时水平线连续，垂直线只出现在鼠标所在屏；松手进入 `.selected` 后隐藏。

- **覆盖层元素都不入成图。** 边框、标签、手柄、辅线都画在遮罩窗口上，成图取自遮罩出现前的预抓屏裁剪，遮罩窗口本身也在抓屏排除集合中：成图与同区域 `screencapture` 逐像素比对 ΔRGB 全 0，成图内强调色像素数为 0。

### 编辑器

- **编辑器选框、手柄、长截图裁剪边线与放大镜十字统一跟随系统强调色（蓝色），与框选覆盖层同色。** 此前编辑器选区框是中性灰、手柄是品牌绿，选区和取景框看起来是两种颜色；现在这四处和覆盖层取同一份选区色常量（`selectionAccent`，`NSColor.controlAccentColor` 转 sRGB，失败回落 `systemBlue`；覆盖层的 `selectionTint` 也改为引用它，全产品只留一处定义），以后调整强调色只改这一个常量。工具栏选中态、预设选中环这类「当前启用哪个工具」的绿色不动——两个语义不混。编辑器选区框仍是虚线，只换颜色不换形态。

### 轻提示

- **四类轻提示时长回到规范（1.3s 停留 + 0.2s 淡出）。** 1.0.19 的淡出挂在 `NSAnimationContext` + `animator()` 上，整段动画由主线程推进；主线程一忙（截图后落库、写剪贴板）就把「已复制截图」拖到约 2.7s。现在停留与淡出交给渲染服务器的 Core Animation 时间线（`CAKeyframeAnimation` + `CATransaction`），计时锚点是首帧真正提交的那一刻，收起再按墙钟补一刀，主线程忙闲不再改变可见时长。

### 面板

- **单击一张卡片即复制并收起面板。** 双击仍是直接粘贴到前台 App，⌘/⇧ 单击仍是多选，拖动超过 3pt 仍是原生拖拽排序，右键 / ⌃ 单击仍是卡片菜单。单击走与面板 ⌘C 同一个复制入口，「已复制」提示先弹出，面板后收起；单击在系统双击判定窗口内挂起，这段时间里出现第二次按下就整段归双击粘贴，不会拆成「复制 + 粘贴」。

## 1.0.19 · 2026-11-16（GitHub Releases）

四条轻提示统一成同一个组件，暂停/继续不再有复述同一句话的第二行小字；顺带修掉 toast 的 `sharingType` 被窗口分享策略覆写、导致它能被截进图里的真实缺陷。CloudKit、签名与更新通道均无变更。

### 轻提示

- **四类 toast（已复制 / 已暂停采集 / 已恢复采集 / 已复制截图）统一为同一组件。** 都走 `ReplicaToast`：128×128pt 深色磨砂盘（`.hudWindow`，浅色系统外观下也是深底）、圆角 16pt、白色图标（42pt）与白色 14pt 文案、图标与文案间距 16pt，上图下字整块居中；位置固定在屏幕底部居中（底边压可用区域底边上方 120pt），停留 1.3s 再 0.2s 淡出，连续触发复用同一实例、不叠加。

- **「已暂停采集」「已恢复采集」文案精简。** 去掉重复同一句话的小字副标题；带定时暂停时把时间并进同一行主文案（「已暂停采集 · 至 14:30」）。文案收敛到三语同键集的 `ReplicaToastCopy`，繁体不再回落到英文。

- **修复 toast 的 `sharingType` 被窗口分享策略覆写为可截取的缺陷。** `WindowSharingPolicy` 会在 `didExpose` / `didUpdate` 上把窗口写回 `.readOnly`，所以只写一次 `.none` 在出货件里不成立，实测 `CGWindowSharingState` 仍为 1。现在 toast 面板把 `sharingType` 的读写都钉在 `.none`，状态变为 0——系统截图与 App 自身截图都拍不到 toast；截图流程开始前仍先 `hide()` 兜时序。

- **复制提示与截图提示共用同一个对勾符号。** 两条都用裸 `checkmark`（去掉圆形底衬），语义只靠图标区分（checkmark / pause / arrow.clockwise）。

### 测试

- **`CaptureIntegrationHarness` 的 toast 断言由 15 条扩到 40 余条**：同一窗口类、固定 128×128pt 盘面、盘内图文居中、图标 40–44pt、14pt/2 行/2pt 行距、图标与文案均为白色、底板恒为深色、底部几何、`CGWindowSharingState`、以及「没有第二行小字」。

## 1.0.18 · 2026-11-16（GitHub Releases）

App 图标按 macOS HIG 824 网格重制，尺寸终于和别的启动图标对齐；截图成功后补一句「已复制截图」，同时修掉 ⇧⌘V 在部分情况下毫无反应、以及双实例截图把浮层写进成图两处问题；设置页卡片的行留白落地，卡级/行级对齐断言从 186 条恢复到 612 条。CloudKit、签名与更新通道均无变更。

### 图标

- **App 图标按 macOS HIG 重制。** 1024×1024 画布、主体 824×824 居中（四边留白各 100）、圆角 185.4、含 macOS 标准投影；`BlinkClipAppIcon.icns` 由 `replica/scripts/build-icon.swift` 从新母版重新生成，产物内 icns 与仓库文件逐字节一致。此前主体铺满画布，在 Dock 与启动台里比相邻图标大一圈。

### 截图

- **截图成功后显示「已复制截图」轻提示**（1.3s 后 0.2s 淡出，三语齐全）。落库与写剪贴板都成功才弹，失败分支照旧只 beep；提示用 `.nonactivatingPanel` + `orderFrontRegardless` 出现，不抢焦点；每次截图开始前先收起并 `sharingType = .none`，所以不会被写进自己的成图，连续快速截图复用同一实例、不叠加第二个。

- **截图时排除同产品其它实例的浮层窗口。** 装好的 App 与开发构建（或测试夹具实例）同时运行时，另一实例悬浮层级的十字光标、提示 chip 会被合成进冻结桌面，用户在新截图里看到别人的光标。排除集合现在补上「同 bundle id、另一进程、窗口层级 ≥ floating」的窗口；这类窗口在枚举与取图之间退出属于正常情况（自家窗口缺失仍然直接失败）。

- **修复面板展示未结算时被误收起，表现为部分情况下 ⇧⌘V 无响应。** 从别的 App 呼出面板时，`orderFront` 与滑动动画结束后的激活之间有一段非激活期，窗口服务器把 key 交还前台 App，旧的「失焦即收起」就地收面板，热键看起来完全没生效。现在这段失焦不当作用户行为：0.25s 后若面板仍可见、仍不是 key window 且应用未激活，才按真实失焦收起。热键守卫与抓屏失败两条静默路径补上 OSLog，按了没反应时日志里能看出卡在哪一步。

### 设置

- **卡片行自带上下留白，卡片只留左右内边距。** 行高改为「内容 + 上下对称内边距」，留白常量收进 `SettingsSurfaceStyle` 的 `SettingsRowMetrics`（单行 9 / 带说明 8 / 成段内容 12）由权限页与同步控制器共用；关于页拆成身份 / 更新卡 / 页脚三层，更新卡与页脚之间留 20pt 节奏。

### 测试

- **卡级/行级居中与对齐断言从 186 条恢复到 612 条（三语合计）。** 覆盖五页 12 张卡的逐卡「首行上留白 / 末行下留白 = 该行常量」、26 个行带的逐行上下留白相等、13 行控件中线（含 Picker 与复选框）与关于页三层间距；卡数 8 → 16 张、行带 8 → 34 个。另补 15 条截图 toast 断言与三语本地化 85 键同集断言。

## 1.0.17 · 2026-11-15（GitHub Releases）

关于从独立窗口搬进设置页，通用页补上主题与语言；面板 ⋯ 与状态栏两张菜单收敛到同一份模型，复制/剪切/粘贴改为按动作区分的随包音效，面板可见时的 Stack 热键修复。CloudKit、签名与更新通道均无变更。

### 设置

- **关于改为设置页内的第七页，独立关于窗口移除。** 侧栏最后一行、应用菜单「关于 闪贴」与面板 ⋯ / 状态栏右键菜单的「帮助与关于」三个入口落到同一页；页面顺序固定为图标 → 名称 → 版本 → 一句话说明 → 分隔线 → **状态行 +「检查更新」** → 分隔线 → 链接行 → 版权/许可，即状态行与主按钮整体放到链接/许可**之上**；动作只剩「检查更新」一个（检查中置灰），没有关闭按钮——设置窗口自己的关闭按钮就是关闭路径。`.blinkClipOpenAbout` 现在有生产观察者，不再是一条只有测试会发的通知。三语实测（648×600）：页顶 → 卡片 16pt、状态行底 → 按钮顶 8pt、两行中线差 ≤0.25pt、页面动作按钮 1 个。

- **通用页新增「外观与语言」：主题与语言，切换即时生效、重启保持。** 主题三档（跟随系统 / 浅色 / 深色）写既有 `preferences.appearance`，选完立刻跑同一份 `applyAppearance()`，设置窗、底部面板、编辑器与预览窗同时换外观；语言四档（跟随系统 / 简体中文 / 繁體中文 / English）写 `appLanguage` 键（跟随系统 = 删除该键）并发同名通知，已经打开的设置页当场重算文案——分区标题、侧栏、工具栏标题与窗口标题一起换（实测「设置」→「設定」）。语言名按自称显示、不随界面语言翻译；说明写明「界面语言；部分系统弹窗仍跟随系统语言」，避免选项名被当成全部。

- **通用页按职责分成「启动与运行 / 外观与语言 / 同步与更新 / 声音」四组**，组标题进三语表（设置表 44 → 52 键，全表 84 键三语同集），组内保留分隔线、组间只留 20pt 间距。

- **设置卡片内容垂直居中，行内文字与控件对齐。** 行高改成「内容 + 上下对称内边距」（`SettingsRowMetrics`），复选框、页脚说明、按钮行与保留期网格各自带留白；七张口径卡在浅色下上下留白差 ≤0.5pt（英文界面原本最大 5.5pt 的那张归零），按字形降部另给说明文字卡 1.5pt 上限。行内对齐收敛到唯一的 `settingsRow`（显式 `HStack(alignment: .center)`、文字块与控件同一行高），并新增逐行「控件中心 ↔ 文字块中心」≤0.5pt 断言，不再靠人眼比对。

### 交互

- **底部面板 ⋯ 与状态栏右键菜单统一为同一份模型，固定四组（动作 / 应用 / 维护 / 退出）。** 每一项带 SF Symbol 图标，新增「检查更新」与「帮助与关于」（后者落到设置页的关于页），「退出 闪贴」改为二次确认；两个变体的「应用」「退出」两组直接共用同一份数据，面板 ⋯ 顶层 6 项、状态栏顶层 8 项，分组数不随热键注册失败提示变化（提示并入「维护」组尾部）。

### 提示音

- **反馈音改为按动作区分。** 复制（含多选聚合与剪切）播放随包分发的 Write（`CopySound.mp3`，20,732 B），粘贴（含直接粘贴到前台应用与 Stack 粘贴）播放随包分发的 Knock（`PasteSound.mp3`，15,716 B）；两条音频在 `BlinkClip_BlinkClipCore.bundle` 内，由 `SoundEffects` 用 `NSSound(contentsOf:)` 运行时加载，不从仓库外路径引用，`playSounds` 关闭时全部静音。没有调用点分类的其它成功动作（例如截图写入剪贴板、MCP / App Intent 写入）继续使用 macOS 系统自带 Purr，由 `NSSound(named:)` 运行时加载。两条音频不是苹果系统音频，来源与范围声明见 `NOTICE.md`「反馈音效来源」。

- **面板可见时 Stack 全局热键不再注销。** 旧实现一显示面板就 `unregister`，Carbon 收不到按键，面板可见期间的 ⇧⌘C（面板内「复制为纯文本」）整条链路失效；现在注册不随面板可见性变化，两种语义由 `StackHotKeyRouting.route` 在动作里判断（应用在前台 + 面板为 key window + 默认组合 → 复制为纯文本，其余 → 打开 Stack），截图前收起面板、结束还回的行为不变。Stack 粘贴补上 `.paste` 分类后也播 Knock，不再落回系统 Purr。

### 设计规范

- **`DESIGN.md` 补上这两块的规范。** 「关于页几何」改写为「设置页内的第七页」，写明页面顺序、唯一主按钮、三语实测值，并记下工程约束（关于页图标是图片资产，墨迹边界不能当布局证据）；通用页分组由三组改为四组，新增「外观与语言」一条（写哪个键、发哪个通知、重启后的回显口径），逐卡居中断言按卡片身份重新点名。

## 1.0.16 · 2026-11-15（GitHub Releases）

收尾卡片 footer 小字的浅色可读性、设置内容区的垂直节奏与关于窗的重复动作，并把本轮评审结论写进设计规范；CloudKit、签名与更新通道均无变更。

### 界面

- **卡片 footer 小字浅色对比度 4.00:1 → 5.33:1。** 文本卡的「N 个字符」与两张链接卡的 URL 改用独立的脚注前景 token（浅色 58% 黑 / 深色 55% 白），不再共用工具栏的 50% 黑；深色保持原值（文本卡 6.15:1、链接卡 5.08:1），正文 15.08:1 与标题颜色不变。来源自带浅灰底（`#D1D1D1`）的卡片按底色兜底到 5.28:1；回归断言阈值由 2.5:1 提到 4.5:1，并新增链接卡与来源底色两组像素采样。（同一 58% 颜色按 WCAG 复算为 5.32:1，见下方 1.0.15 段落的数值订正。）

- **设置内容区「装得下就垂直居中」。** 六个分区共用 `SettingsPageScroll`：内容矮于可视区时上下留白相等（通用页在 648×600 下为 173.5 / 173.5pt，差 0pt），装不下时仍是 16pt 顶部起、可滚到底（隐私页文档 664pt > 可视 548pt）；上下内边距统一为 16pt，长页底部不再多 4pt。

- **关于窗去掉重复的「关闭」。** 动作行只剩「检查更新」一个按钮并居中（左右各 131pt）；Esc 改由窗口层键盘等价物处理，⌘W 仍走 `performClose:`，两条路径都有真实按键断言。`updates.close` 资源键保留，以维持两种语言的键集一致。

### 交互

- **通用页新增「自动检查更新」。** 位于「iCloud 同步」与「播放操作提示音」之间，默认关；开关直接读写 Sparkle 的 `SUEnableAutomaticChecks`（`SPUUpdater.automaticallyChecksForUpdates`），不另存副本，杀掉进程重启后仍保持，手动「检查更新」不受影响。

### 设计规范

- **`DESIGN.md` 补充六节验收口径。** 面板卡片配色、设置页几何与节奏、关于页几何、危险动作、状态与反馈、浅深一致性验收，并新增「变更记录」；文档更新日期改为 2026-11-15。

## 1.0.15 · 2026-11-15（GitHub Releases）

接通自有 CloudKit 容器与签名能力；设置中的 iCloud 开关在可用时优先请求 CloudKit 确认，取消后不会转而开启 iCloud Drive。无 CloudKit 授权的构建继续使用原有路径。

- 修复真实 SDK 测试发现的失败回调重入崩溃：取消操作使用不继承 delegate task-local 上下文的独立任务。
- 修复附件、列表元数据的级联所有权方向，并按 zone 原子提交关联修改，避免删除时的服务端引用约束错误。
- 签名脚本支持 Apple 实际下发的 CloudKit 服务及 KV 授权通配符，展开为具体授权；校验证书属于描述文件允许列表，移除调试授权。
- 已通过单机两个隔离客户端的真实开发服务测试：新增、附件字节、修改、并发标题冲突、停止客户端后重启补传、内容及分组删除。补测全部六类记录和所有字段，随机测试区域自清理。
- 完整 schema 已部署到 Production，同样的真实服务验收与磁盘重开后的附件字节检查通过。Universal 应用与 DMG 均完成 Apple 公证、票据装订和 Gatekeeper 验证；本版通过 GitHub Releases 发布。
- 70 项 CloudKit 合同、13 项签名配置、5 项公证流程、9 项打包契约及 UI 交互测试通过。核心测试直接运行编译后可执行文件为 29 项、0 失败；`swift run` 在仓库外 scratch 下会传入无法定位 worker 的相对路径，因此该调用方式不能作为本轮核心测试入口。
- 双机、物理断网、Intel 真机、macOS 26 与跨应用直接粘贴仍保留为未测边界，不把单机服务测试当作这些验收。

本轮同时完成一轮 UI/UX 评审的实现：面板浅色下的可见性缺陷、设置页层级与节奏、关于窗口的间距与状态语义，以及四处交互反馈。

### 界面

- **浅色外观下底部面板的文本卡片正文消失（阻断级）。** 文本卡片的正文前景色、脚注渐隐带与「N 个字符」此前按「创建时刻的外观」定色，深色创建后切到浅色重新呼出就会变成白底白字，脚注色带冻结在深色。现在全部改由当前生效外观（`effectiveAppearance`）与当前卡片底色驱动，不再覆盖 `appearance`。真机实测：缺陷态正文区暗像素 **0**、对比度 **1.00:1**；修复后「深色创建 → 切浅色」为 **772** 个暗像素、**15.13:1**，反向「浅色创建 → 切深色」为 **13.43:1**，深色基线截图修复前后逐字节相同。新增四态矩阵回归（创建时浅/深 × 当前浅/深，断言真实前景/底色对比度 ≥ 4.5:1、脚注带等于当前外观下卡片底色，缺陷复现时跨外观两态必然失败）。
- **设置页浅色外观的卡片层级方向反了。** 浅色卡片由「比页面暗 7 级（`229` vs `236`）」改为「比页面亮 19 级（`255`）」并加 1pt 内描边；说明文字对比度由 **3.76:1** 提升到 **5.32:1**。深色同步保持「卡片更亮」的方向（卡片 `56` → `62`，说明文字 `4.76:1` → **4.80:1**，未压暗）。（数值订正：按 `SettingsSurfaceStyle` 的 58% 前/背景色复算，浅色 5.32:1、深色 4.80:1；原文写作 5.33/4.82，为旧测量口径，本节已按订正后的数值改写。）
- **设置页六分区的节奏与局部布局。** 保留期选项统一为 4 列网格；六个分区顶部节奏统一；AI 分区的动作收进卡片；iCloud 行状态文案改为「上次同步」。
- **「关于闪贴」窗口的间距与状态语义。** 更新状态行与按钮行的间距由 **26pt** 收紧到 **9pt**（贴住按钮行）；按钮组按窗口中轴居中，左右各 **84pt**（误差 0pt）；浅色与深色下主次动作一致——「检查更新」为默认按钮、「关闭」为次级。更新状态改为带时间戳的检查事实（持久化到 `updates.lastCheckDate`），未检查时不再断言「已是最新版本」。

### 交互

- **关于项关闭后侧边栏选中态回退。** 点「关于闪贴」仍然不改分区，窗口关闭时把选中态落回点击前的分区，右侧内容与标题一起回到该分区；回调只触发一次，菜单入口行为不变。
- **「刷新状态」给出可见反馈并移到卡片标题行。** 位置从卡片正文底部移到「系统权限」标题行右侧，与卡片共用同一份状态模型，明确作用于整张卡片；点击后按钮依次显示「正在刷新…」（禁用）→「已刷新 · HH:mm」→ 3 秒后淡出回「刷新状态」，时间戳固定 24 小时制。
- **两个不可撤销动作写明影响面。** 「清空历史记录…」移到内容区页尾并改用系统红，确认正文写明本次会清空多少条、不可撤销、已钉到分组的项目保留，确认按钮自带计数（「清空 N 条」），Return 仍是取消；历史为空时保留旧行为不弹窗。「恢复全部快捷键…」沿用同一页尾区域策略，确认文案改为点名「6 条快捷键」，取消不改变任何偏好。
- **快捷键冲突提示落到正在编辑的那一行。** 提示从页面底部移到该行正下方 4pt，并指名占用者（「此快捷键已被「打开堆栈面板」占用。」）；被拒的组合不写入偏好、不结束录制态，可以直接改按别的组合。截图分区的两条热键走同一口径，旧的整页共享错误字段已删除。

## 1.0.14 · 2026-11-14（GitHub Releases）

文本预览崩溃修复版：本版在 1.0.13 基础上修掉两个真实产品缺陷——纯文本条目预览的无限递归（栈溢出崩溃）与删除分组失败时确认状态被清空；同时把 `test-ui-interaction` 的 8 处陈旧断言与产品实际语义对齐，该脚本恢复绿色。CloudKit 同步仍**未启用**。完整差异可用 `git diff --stat v1.0.13..HEAD` 复核。

### 修复

- **文本预览不再栈溢出。** `ReplicaPreviewAdapter.swift` 里 `makeReplicaPreview` 调用的同名重载 `makeReplicaTextPreview(state:item:input:)` 接受的 `item` 是非可选 `ClipboardItem`，而它末行又把同一个非可选 `item` 传回同名重载——精确匹配到自己，形成无限递归，真正带可选 `item` 的私有实现永远调不到。因此任何走 `makeReplicaPreview` 的纯文本（含富文本）条目预览都会 `EXC_BAD_ACCESS` 崩溃，不只是测试环境。现在把私有实现更名为 `makeReplicaTextPreviewBody`，两处调用点（`:10`、`:111`）改为调用它，重载不再自我匹配；对外行为与调用点参数均未改变。
- **删除分组失败时保留可重试的确认状态。** `confirmPinboardRemoval` 的成功路径此前就正常，失败路径却会丢失状态：失败事务同样投递一次列表快照，被删分组在快照里已消失，随后 `reconcileTabListSelection` 按 03a538 的「相邻夹取」改选相邻列表，而 `ReplicaUIState.applySelectedList` 会顺手 `cancelPendingDeletion()`——于是面板内确认与 `pendingPinboardDeletion` 在 `catch` 之前就被清掉，错误文案失去承载处（确认 UI 直接消失）。现在 `catch` 里先 `chooseList(identifier:)` 恢复原列表（该调用内部会清 pending，故顺序不可颠倒），再恢复 pending 目标与错误，失败后确认面板、错误与选中列表都停在原分组上，可以继续重试；成功路径一行未改。

### 测试

- **`test-ui-interaction.sh` 由红转绿。** 8 处断言改为与产品现有语义一致，而不是为了过测试改产品：①Stack 保留重复项、逐行消费（CHANGELOG 第 81/114 轮），断言不再假设去重；②队列不再写入偏好，重开从空队列开始（第 147 轮）；③删除源码中不存在的「返回剪贴板历史」按钮断言，改测真实返回路径（非空查询下 Esc 退出搜索、面板保持，空查询才关窗）；④搜索框宽度按真实布局常量 `max(400, 工具栏宽 × 0.25)` 计算（旧断言硬编码再减 16，只在 macOS 26 成立），并把「历史按钮 8pt 间距」改成搜索框内筛选按钮的真实约束；⑤⑥删组后按相邻夹取落到相邻列表（03a538），不再假设跳回历史；⑦删除测试 fixture 缺 `pinboardOwnerID` 导致非空组确认分支不可达的问题；⑧失败删除的确认态与错误保留（对应上面的产品修复）。另外 3 处连带发现也按产品语义修正：搜索态 Esc 语义、`chooseBoard` 后需等原生集合快照排空再 `select`、无 owner 的多分组旧值条目在删组后仍存活（按观察到的现状锁定，无产品结论）。
- 未删除仍有效的断言，净增「失败后取消清理」「选择落点」「集合就绪等待」等更强断言；harness 自报的 `checks` 列表同步更新，不再声称「第一次 Esc 关面板（含搜索态）」。

### 验证

- `test-ui-interaction.sh` 连续 3 次 `EXIT=0`，最后一条报告为 `{"status":"passed","passed":true,...}`。
- `test-copy-restore.sh`、`test-pasteboard-write-feedback.sh`、`test-feedback-shortcuts.sh`、`test-toolbar-upload-removal.sh`、`test-settings-architecture.sh`、`test-settings-localization.sh`、`test-panel-scroll.sh`、`test-packaged-resources.sh`、`test-blinkclip-owned-resources.sh`、`test-permission-status.sh`、`test-settings-window-focus.sh` 全部 `EXIT=0`。
- `python3 replica/Tests/Native/test_cloudkit_signing.py`、`python3 replica/scripts/test-release-changelog.py`、`python3 -m unittest discover -s scripts/tests` 通过；`swift run --package-path replica blinkclip-core-tests` 29 个用例全部通过（0 失败）。
- 产物：ad-hoc 构建 `1.0.14`，`codesign --verify --deep --strict` 通过。

### 已知限制

- CloudKit 跨设备同步仍未启用：本构建不带 CloudKit 授权，也还没有账号侧容器；设置里会提示「此版本未設定 … 專屬 CloudKit 容器與開發者簽章，暫時無法連線 iCloud」。启用步骤见 `docs/CLOUDKIT_SETUP.md`。
- 跨应用直接粘贴未完全验证，未对所有目标应用逐一实测。
- Sparkle 更新密钥已轮换，旧版本只能手动下载新版本后重新安装。
- 延续 1.0.13 的其余已知限制。

## 1.0.13 · 2026-11-14（GitHub Releases）

设置页全量繁中版：本版在 1.0.12 基础上把设置页（含截图分区）文案统一改成 en / zh-Hans / zh-Hant 三语，语言判定收敛到一份实现；同时修正多选复制的剪贴板表示与 CloudKit 构建的签名授权。CloudKit 同步仍**未启用**。完整差异可用 `git diff --stat v1.0.12..HEAD` 复核。

### 本地化

- **设置页与截图分区完整繁中。** 155 条文案一次写全三语（en / zh-Hans / zh-Hant）：设置页 123 条（79 处调用点 + 39 条词条 + 5 条保留期内部文案，覆盖 `SettingsCopy` / `PermissionCopy` / `HistoryRetentionCopy` / `CloudKitSyncController` / `AuxiliaryViews` / `HistoryCapacityControl` / `ShortcutRecorder`），截图分区 32 条独立表（`ScreenshotSettingsCopy`：窗口标题、两条截图快捷键、控件可访问性标签、注册失败/重复/恢复默认、截图后行为与翻译分区）。侧栏六项现为「一般 / 剪貼簿與歷史記錄 / 截圖 / 快捷鍵 / 隱私與權限 / AI 工具」，权限页、保留期下拉、iCloud 行状态与确认弹窗、MCP 面板、关于入口同步三语化。
- **语言判定只有一份。** 新增 `replica/Sources/BlinkClipCore/SettingsStrings.swift`（`SettingsLanguage` + `SettingsStrings.trilingual`）：应用内显式选择的语言优先，其次按系统首选语言；`zh-Hant` 与 `zh-TW` / `zh-HK` / `zh-MO` 一律判为繁体，`zh` / `zh-Hans` / `zh-CN` 为简体，日 / 韩 / 法 / 俄 / 越等回落英文。「任何 zh 即简体」的分支已从设置页全部删除。
- **截图分区不再自带一套判定。** `ScreenshotSettingsCopy` 原先自己读一次 `appLanguage` 再扫一遍首选语言，现在改为调用同一个 `SettingsLanguage.resolved()`；它的 32 个 key 仍集中在同一张三语 `Entry` 表里，构造器要求三语齐全，所以不存在「某语言缺键回落英文」的分支。
- **`ResourceBundle.selectedLocale` 走同一判定。** 繁中读者的 Core 资源键回落到英文（开发地区），不再回落简体：Core 资源包没有 `zh-Hant.lproj`，与其把简体字形当繁体给出去，不如回到英文；`zh-hant-falls-back-to-english` 断言把它钉住。

### 修复

- **多选复制改为单一聚合。** 面板 ⌘C 与右键「拷贝」改用与单卡片复制相同的解析写入器（`appliedSelectionItems()` + `writeToPasteboard(selectedItems:)`）：普通模式把所选条目合成一个聚合条目并附 RTF，纯文本模式写 string，文本按显示顺序换行拼接。此前的按条写入在纯文本条目上会留下空表示，多选后粘不出内容。
- **CloudKit 签名修正。** `configure-cloudkit-signing.py` 不再把 `aps-environment` / `get-task-allow` 复制进签名（`get-task-allow` 只影响调试器挂载，却会随分发产物一起签出去），并补上 `com.apple.developer.ubiquity-kvstore-identifier`（逐字取描述文件里的值，即 `TeamIdentifierPrefix.CFBundleIdentifier`；描述文件没有该项时不补——签名授权必须是描述文件的子集）。`build-app.sh` 的 CloudKit 分支增加身份守卫：`BLINKCLIP_SIGNING_IDENTITY=-` 时直接中止，而不是构建出运行时必然连不上的产物。CloudKit **仍未启用**，账号侧容器与描述文件步骤见 `docs/CLOUDKIT_SETUP.md`。

### 验证

- `test-settings-localization.sh`：en / zh-Hans / zh-Hant 各 99 条断言通过；71 个键（39 条设置 + 32 条截图）三语键集一致且都解析出真实文案，zh-Hant 截图文案 31/32 与简中不同、0 条简体残留；源码闸门核对 79 处三语调用点、39 条词条，并断言两份 provider 都走同一个 resolver。
- `test-settings-architecture.sh`：三轮（en / zh-Hans / zh-Hant），zh-Hant 一轮 284 条断言、六项繁体分区名、5 张繁中离屏渲染。
- `test-permission-status.sh`（三语各 104 条）、`test-blinkclip-owned-resources.sh`（en 436 / ja 408 / fr 408 / zh-Hans 408 / zh-Hant 409）、`test-toolbar-upload-removal.sh`（315 条检查 / 34 张渲染）、`test-packaged-resources.sh`、`test-settings-window-focus.sh`、`test-history-retention.sh`、`test-settings-shortcut-reset.sh`、`test-shortcut-row-restore.sh`（182 条）全部通过。
- `python3 replica/Tests/Native/test_cloudkit_signing.py`（10 项）、`python3 -m unittest discover -s scripts/tests`（16 项）通过；`swift run --package-path replica blinkclip-core-tests` 29 个用例全部通过（0 失败）。
- 产物：ad-hoc 构建 `1.0.13`，`codesign --verify --deep --strict` 通过。

### 已知限制

- CloudKit 跨设备同步仍未启用：本构建不带 CloudKit 授权，也还没有账号侧容器；设置里会提示「此版本未設定 … 專屬 CloudKit 容器與開發者簽章，暫時無法連線 iCloud」。启用步骤见 `docs/CLOUDKIT_SETUP.md`。
- 跨应用直接粘贴未完全验证，未对所有目标应用逐一实测。
- `test-ui-interaction.sh` 仍失败（harness 第 132 行等 8 处陈旧断言等待决策），本版没有为了过测试改动产品。
- 繁中下由 Core 资源包提供、又不在设置词条表里的少量键（例如 MCP 配置正文、部分预览提示）回落英文，而不是简体。
- 沿用 1.0.12 的其余已知限制（更新私钥轮换后旧版本只能手动下载等）。

## 1.0.12 · 2026-11-14（GitHub Releases）

关于窗口与更新检查修复版：本版在 1.0.11 基础上重做「关于闪贴」窗口，把版本检查从 GitHub REST API 换成应用本来就用于 Sparkle 的签名 appcast；同时把 Apple 翻译改为默认开启，并修掉 ⌘⇧V 面板呼出时沿用上次横向滚动位置的问题。完整差异可用 `git diff --stat v1.0.11..HEAD` 复核。

### 修复

- **版本检查不再依赖 GitHub REST API。** 关于窗口的「检查更新」原来直接请求 `api.github.com/repos/aexachao/BlinkClip/releases/latest`；GitHub 对匿名请求按 IP 限流（每小时 60 次），额度用完后一律返回 `403`，窗口里就会出现「无法从 GitHub 获取版本信息…(HTTP 403)」。现在改读 `Info.plist` 里 Sparkle 一直在用的那份签名 appcast（`SUFeedURL` → `https://github.com/aexachao/BlinkClip/releases/latest/download/appcast.xml`）：发布资产走 CDN，不受匿名 API 限流影响。
- 检查器用自带 `XMLParser` 解析 appcast 的 `<item>`，读 `sparkle:version` / `sparkle:shortVersionString` / `sparkle:minimumSystemVersion` / `<enclosure url>`，带命名空间和不带命名空间两种写法都认；版本比较改为数值比较（此前按字符串比，`1.0.10` 与 `1.0.9` 这类会错），支持四段版本号与预发布后缀，只取稳定项，`minimumSystemVersion` 高于本机的项跳过并回退到下一项。
- 网络、状态码、解析三类失败统一收敛成一句温和文案「暂时无法检查更新，请稍后再试。」，不再把 HTTP 状态码渲染进窗口；状态码、URL、解析字节数与选中版本只写进 `os.Logger`（subsystem `com.chrisli.blinkclip`，category `updates`）便于诊断。
- 「检查更新」按钮现在真正触发 Sparkle（`SPUUpdater`）的更新流程，窗口状态行只反映 appcast 读取结果，两件事不再混在一起。`BlinkClipInAppUpdater` 的 `SPUStandardUpdaterController` 改为进程内单例，应用菜单与设置侧栏两条入口不会各起一个 updater。
- **关于窗口重做。** 380×420 固定窗口：应用图标、产品名、「已安装版本」、一句话描述、GitHub 项目 / 更新日志 / AGPL-3.0 许可证链接、版权行；按钮区右对齐贴底，按钮上方是独立的次要颜色状态行（读取中 / 已是最新 / 有新版本）。Esc 关闭窗口，Return（默认按钮）执行「检查更新」。
- **设置侧栏新增「关于闪贴」入口**（`info.circle`，排在「AI 工具」之后）：点击打开同一个关于窗口（不改变当前分区选中）；侧栏页脚只保留帮助入口，原来的「闪贴设置」产品名一行已删除，产品身份由关于窗口承载。
- **Apple 翻译默认开启。** 从未设置过 `translation.apple.enabled` 时，系统支持 Apple 翻译即按「开」读；这次读取不写入该键（缺省值不落盘），所以用户显式关掉后重启仍然是关。显式写入的值永远优先：显式 `false` 不会被缺省值覆盖；系统不支持 Apple 翻译时，缺省值不会把不可用的供应商算成可用。设置页开关、截图 OCR 面板的可用供应商列表与配置存储读同一个值。
- **⌘⇧V 面板每次呼出重置横向滚动。** 卡片行横向偏移回到 0，分组标签条同时回到「当前选中标签可见」的初始位置；同一会话内用户自己滚动的位置不会被抢走。归零挂在确定性生命周期点上（`showPanel()` 开始 + 滑入动画结束结算），期间每次布局都重新归零，不会被揭示动画或快照排空引起的布局回弹压掉。

### 继承自 1.0.11（本版未改动）

许可与打包：AGPL-3.0 与许可文本随包（`Contents/Resources/LICENSE.txt`、`NOTICE.txt`），资源白名单断言仍在签名前 fail closed。本地化：`zh-Hant.lproj` 随包（674 键，与 zh-Hans 键集合一致）。数据可靠性：持久化投影回填、无变更导入回填、损坏负载降级。技术标识：`capcap.*` → `blinkclip.*` / `com.chrisli.blinkclip.*` 改名与兼容别名。详见 1.0.11 段落，本版不重复。

### 验证

- 原生测试全部通过：`test-app-updates.sh`（含 `--live`，直接读线上 appcast）、`test-panel-scroll.sh`、`test-settings-architecture.sh`、`test-settings-localization.sh`、`test-translation-integration.sh`、`test-permission-status.sh`、`test-settings-window-focus.sh`、`test-feedback-shortcuts.sh`、`test-toolbar-upload-removal.sh`、`test-packaged-resources.sh`、`test-blinkclip-owned-resources.sh`、`test-identifier-namespace-migration.sh`。
- 核心测试 `swift run --package-path replica blinkclip-core-tests`：29 个用例全部通过；`python3 -m unittest discover -s scripts/tests` 通过。
- 产物核验：包内 `SUFeedURL` 指向 appcast（`releases/latest/download/appcast.xml`），`LICENSE.txt` / `NOTICE.txt` / `zh-Hant.lproj` 随包，`codesign --verify --deep --strict` 通过。

### 已知限制

- CloudKit 跨设备同步未启用：本构建未带 CloudKit entitlements，也没有可用的自有容器，设置里会直接提示「此构建未配置 … CloudKit 容器和开发者签名，暂不能连接 iCloud」。
- 跨应用直接粘贴未完全验证，未对所有目标应用逐一实测。
- Sparkle 更新私钥已轮换，公钥随之更换；用旧公钥构建的版本无法自动升级到本版，只能手动下载安装，之后可走应用内更新。
- 面板每次呼出都回到最左：若上次选中的是远端卡片，重开后选中仍在但需要手动滚过去。
- 沿用 1.0.11 的其余已知限制：繁中下设置页文案仍由 zh-Hans 表提供（`ScreenshotSettingsCopy` 对任何 zh* 语言只保留一张中文表）；二进制内保留 1 个 `cn.skyrin.capcap.skip-clipboard-text-history` 兼容别名与 `capcap-LICENSE.txt` 许可证文件名。

## 1.0.11 · 2026-11-14（GitHub Releases）

许可、本地化与数据可靠性变更版：本版在 1.0.10 基础上并入核心持久化投影修复、损坏负载降级、繁体中文本地化表，以及许可文本入包、打包白名单与 CI 强推修复；功能行为除此之外无改动。完整差异可用 `git diff --stat v1.0.10..HEAD` 复核。

### 许可

- 许可证自本版起为 [GNU AGPL-3.0](LICENSE)（`package.json` 记 `AGPL-3.0-only`，仓库中没有「or later」授权表述）；第三方组件各自保留原许可：capcap 为 MIT，Sparkle 及其依赖保持原告知。
- 安装包内附许可文本：仓库根目录的 `LICENSE` 以 `Contents/Resources/LICENSE.txt` 入包，`NOTICE.md` 以 `Contents/Resources/NOTICE.txt` 入包，与既有 `capcap-LICENSE.txt`、`Sparkle-LICENSE.txt` 并列；构建时用 `cmp` 与仓库文件逐字节比对。
- README、CONTRIBUTING 与官网的许可表述同步为 AGPL-3.0；`NOTICE.md` 增加「许可证」「版权」两段，并移除了此前的反编译/逆向表述（第三方归属与许可文件保持不变）。

### 修复

- 保存成功后，发布的内存条目改为回填与读投影一致的持久化值（`nativeIdentifier`、`nativeChecksum`、分组显示顺序、来源应用关系）：读投影以列与关系表为准，此前内存态停留在未投影值，同一次成功提交后两者就不相等，下一次三方合并会按旧副本把列改写回去，可能丢掉由负载推导出的校验和。
- 无变更导入（`importArchive` 不产生事务修改）同样执行回填：此前归档中的未投影值会覆盖已发布值。
- 私有负载容器损坏时降级而不是整体报错：`com.chrisli.blinkclip.internal.items+json` 整个数组解不开时改为条目级恢复，仍可解码的条目保留、无法解码的条目计数并写入诊断；全部解不开时投影负载里剩余的其它表征（例如 `public.html`）。`types+json` 损坏时按负载实际写着的类型投影。此前这类损坏会让该记录此后每次保存都失败，连带无法删除；真正的损坏（存储状态、归档、受管记录）仍然照原样报错。
- 修复强推（force-push / 改写根提交）后 CI 计划任务整轮变红：`GITHUB_EVENT_BEFORE` 指向的提交在浅克隆中不可达时，`release-plan.py` 原来直接以 `exit 128` 抛 `CalledProcessError`。现在 `before` 缺失、全零或不可达时回退为「与父提交比较」，父提交也取不到则按「版本未变」处理，并在日志打印回退原因；任何回退都不会被当成「有新版本要发布」。
- 新增 `replica/scripts/test-release-plan.py`：覆盖 `before` 缺失、`before` 不可达（浅克隆 / 根提交 / 可回退到父提交）与正常可达三种输入，并锁定「`workflow_dispatch` + `publish=true` 才发布」的门禁语义。
- 核心测试补充持久化投影回填与损坏负载降级的回归用例（`swift run --package-path replica blinkclip-core-tests`：29 个用例全部通过）。

### 本地化

- 新增 `zh-Hant.lproj/Localizable.strings`（668 键，由 ICU `Hans-Hant` 逐值转换后再做台湾用语修订，例如剪貼簿、螢幕、檔案），来源与 en / zh-Hans 同目录（`replica/Vendor/capcap/Resources/zh-Hant.lproj`）。
- `build-app.sh` 用 `ditto` 复制整个 zh-Hant 目录进包，写入繁体 `InfoPlist.strings`（閃貼）与 6 条 App Intents 繁体名，并对 zh-Hant / zh-Hans 的 `Localizable.strings` 键集合做 fail-closed 一致断言（含 App Intents 后两侧均为 674 键）；键集合一旦漂移构建直接失败，避免繁中逐键回落英文。
- 工具栏与原生测试 harness 改为遍历随包语言（zh-Hans / zh-Hant / en），并断言繁中表不是简中表的副本。
- 设置页文案仍由 zh-Hans 表提供（见「已知限制」）。

### 打包

- `build-app.sh` 复制 AGPL 许可与 NOTICE 进包，并对 `Contents/Resources` 增加资源白名单断言（fail closed）：出现未列入的资源、缺少必需资源、`*.lproj` 内出现未列入的成员都会让构建失败；断言在签名之前执行，未列入的文件既不会进包也不会破坏签名。

### 技术标识改名与兼容别名

- 截图引擎内部的 `capcap.*` 技术标识统一改为 `blinkclip.*` / `com.chrisli.blinkclip.*`：9 个 `NSColor.Name` 语义色名、7 个 `DispatchQueue` 标签、12 个 `Notification.Name`、2 处无障碍标识（`blinkclip.toolbar.*`）、4 处临时目录/临时文件名前缀与上传 multipart 边界前缀。全部为进程内标识，不写入任何持久化格式。
- 剪贴板历史跳过标记由 `cn.skyrin.capcap.skip-clipboard-text-history` 改为 `com.chrisli.blinkclip.skip-clipboard-text-history`：读取先看新名、缺失再回退旧名（保留一个版本周期），写入同时写新名与旧名别名，所以回退到旧版本仍能跳过自己写入的那一条。实现在 `ClipboardHistorySkipMarker`。
- 新增 `LegacyPreferenceKey`：偏好键改名时的双向兼容读取——新键优先；新键缺失则读旧键并把值写回新键；写入只写新键；两者都缺返回 `nil` 交给调用方默认值，旧键永不清空。
- 通知名一并改名。全部 12 个通知只走 `NotificationCenter.default`，只在本进程内、同一版本内通信，没有跨进程或跨版本依赖，因此不需要保留旧名监听。
- 不改动：`capcap-LICENSE.txt` 许可证文件名与内容、`replica/Vendor/capcap/` 目录名与 `Package.swift` 的 `path: "Vendor/capcap"`、NOTICE / README 的第三方归属说明，以及代码里标明「这段是上游 capcap 引擎」的来源注释。
- 验证：新增 `replica/scripts/test-identifier-namespace-migration.sh`，覆盖旧标记 / 新标记 / 双标记 / 无标记四种剪贴板状态，以及偏好键「旧键存在→新键生效」「新键存在→旧键被忽略」「两者都无→默认值」三态（30 项检查）。

### 已包含在 1.0.10 中的项（本版未改动）

下列各项随 `v1.0.10`（提交 `35751c4`）发布，1.0.11 不再重复修改：工具会话重置（新编辑会话从默认工具开始）、设置页隐私/权限说明精简与权限行合并、工具栏下拉开行 hover、线条工具默认箭头（含 v1 旧值一次性迁移）、箭头在工具下拉菜单首位。

### 已知限制

- CloudKit 跨设备同步未启用：本构建未带 CloudKit entitlements，也没有可用的自有容器，设置里会直接提示「此构建未配置 … CloudKit 容器和开发者签名，暂不能连接 iCloud」。
- 跨应用直接粘贴未完全验证，未对所有目标应用逐一实测。
- Sparkle 更新私钥已轮换，公钥随之更换；用旧公钥构建的版本无法自动升级到本版，只能手动下载安装，之后可走应用内更新。
- 繁体中文（zh-Hant）：截图、工具栏与 App Intents 的本地化表已随包提供；设置页文案仍由 zh-Hans 表提供（`ScreenshotSettingsCopy` 对任何 zh* 语言只保留一张中文表），繁中下设置页显示的是简体文案。
- 应用二进制内仍保留 1 个 `capcap` 兼容别名 `cn.skyrin.capcap.skip-clipboard-text-history`（剪贴板跳过标记，双读双写保留一个版本周期，见「技术标识改名与兼容别名」）与 `capcap-LICENSE.txt` 许可证文件名，属技术标识保留，不代表与上游存在关联或背书。

### 兼容性

Bundle ID 仍为 `com.chrisli.blinkclip`，数据目录仍为 `~/Library/Application Support/BlinkClip`，直接覆盖安装即可，不需要迁移数据。

## 1.0.10 · 2026-11-13（首个公开版，GitHub Releases）

首个公开版本，从 [GitHub Releases](https://github.com/aexachao/BlinkClip/releases) 免费下载，不在 Mac App Store 上架，也不需要 App Store 账号或内购。

### 分发属性

- 使用 `Developer ID Application: Chao Li (4NJM425J3B)` 签名，已启用 Hardened Runtime 与可信时间戳；应用与 DMG 均通过 Apple 公证（`notarytool` 状态 `Accepted`），票据已 staple，`stapler validate` 通过，Gatekeeper 评估为 `accepted / Notarized Developer ID`。
- 单一 Universal 二进制，包含 `x86_64` 与 `arm64`；最低要求 macOS 14.0。

### 相对上一内部版本的修复

- 核心持久化写失败不再崩溃：Core Data 保存失败改为返回可重试的错误并走 `StoreSaveRecovery`，不再 `fatalError` 终止应用。
- 无 payload 的剪贴板条目不再被错误合并到无关条目上，仅在实际存在 payload 身份时合并；补了对应回归测试。
- 设置页页脚显示产品名（「闪贴设置 / BlinkClip Settings」），不再回落为其他名称。
- 资源渲染在 macOS 15 上正确：改为显式绘制 2× 位图再采样到 1×，绕开 `NSImage` 块式初始化在 macOS 15 只记录 `NSCustomImageRep`、`representations` 为空的问题。
- 修复验证脚本与原生测试 harness：`validate.sh` 去掉已删除脚本调用并修正 Universal 布局检查，六个原生 harness 恢复可编译，打包与 CloudKit/Sparkle/helper 相关测试脚本修复。
- 补 Apple Events 权限（`com.apple.security.automation.apple-events`），使 Finder 选区在 Hardened Runtime 下可用；entitlements 仅此一项，不含 App Sandbox、`get-task-allow` 或 JIT 例外。
- 截图编辑器工具栏按钮新增鼠标悬停高亮（禁用态不高亮）。
- 线条工具默认改为箭头。
- 画笔 / 高亮笔 / 聚光灯合并为一个下拉分组（主区一键使用当前工具）。
- 撤销/重做：只保留撤销按钮，重做仍可用且快捷键改为 ⇧⌘Z。
- 确认按钮提示由「复制到剪贴板」改为「完成」。
- 分组下拉改为与工具栏同风格的自绘面板（支持 ↑↓/Return/Esc、点外部关闭、贴边自动内移）。

### 已知限制

- CloudKit 跨设备同步未启用：本构建未带 CloudKit entitlements，也没有可用的自有容器，设置里会直接提示「此构建未配置 … CloudKit 容器和开发者签名，暂不能连接 iCloud」。
- 跨应用直接粘贴未完全验证，未对所有目标应用逐一实测。
- Sparkle 更新私钥已轮换，公钥随之更换；用旧公钥构建的版本无法自动升级到本版，只能手动下载安装，之后可走应用内更新。
- 繁体中文（zh-Hant）缺本地化表：包内只有 `zh-Hant.lproj/InfoPlist.strings`，没有 `Localizable.strings`，未覆盖的界面文案回落英文或简体。
- 应用二进制内仍保留 capcap 命名空间的技术标识（如通知名、默认值键）与 `capcap-LICENSE.txt` 许可证文件名，属技术标识保留，不代表与上游存在关联或背书。

### 兼容性

Bundle ID 仍为 `com.chrisli.blinkclip`，数据目录仍为 `~/Library/Application Support/BlinkClip`，从内部构建升级不需要迁移数据。

## 未发布 · BlinkClip 清理（2026-11-12）

- 产品改名 Snapclip → BlinkClip（中文名仍为「闪贴」），Bundle ID 改为 `com.chrisli.blinkclip`；数据目录改为 `~/Library/Application Support/BlinkClip`，iCloud Drive 同步目录改为 `BlinkClip`；登录项改为 `BlinkClip Helper.app`；MCP 服务改为 `blinkclip-mcp`。
- 删除「从 Paste 迁移分组」整个功能（迁移源码、菜单入口、测试与脚本）；自有归档导入/导出保留。
- 从仓库删除 `decompiled/` 反编译产物、`reports/` 研究报告、`docs/REVERSE_ENGINEERING.md` 及旧提取资源（旧本地化、旧设置插图、`OriginalStackIcons.bundle`）。
- 中英 README 全面重写：GitHub Releases 免费下载、Sparkle 应用内更新，不再上架 Mac App Store。
- 仍保留：Sparkle 更新机制、主 App 模块 `Pasto` 与 Core Data 实体名、`Original*` 文件名与 `f_100xxx` 函数名、内部函数对照台账 `replica/function-map.json`。公开安装包尚未发布。

## 1.0.10 · 2026-11-11（源码更新，安装包尚未发布）

（历史段落，仓库名后已定为 aexachao/BlinkClip；安装包已于 2026-11-13 发布，见上。以下为当时记录。）

- 仓库定为 aexachao/BlinkClip（当时短名写作 Snapclip，后统一为 BlinkClip）；帮助、README、官网源码与应用更新源使用本项目地址。
- 精简设置说明，移除截图编辑器“上传到图床”入口及遗留工具配置中的入口。
- 六条快捷键均可清空，截图热键真正注销；保留单项与全部恢复、反馈提示音及截图浮层排除修复。（当时只有系统提示音；现行分类见上方「未发布」段：复制 / 剪切用随包 Write、粘贴用随包 Knock，其它成功动作才用系统 Purr。）
- 自有生成图标与插图、中英文原创表不包含上游提取图像；Bundle ID、数据、归档、云和 helper 服务身份保持兼容。
- 本仓库尚未发布安装包，不冒用上游 1.0.8 下载。源提交和版本标签只做契约检查，发布须显式手动选择。

### 前期开发记录（历史阶段）


- 应用中文名统一为「闪贴」，英文名为「Snapclip」；更新菜单、关于窗口、显示名称、本地化名称与图标，保持既有应用标识和数据路径兼容。
- 将区域与全屏截图快捷键移入「键盘快捷键」，用应用唤起、分组切换、粘贴操作和截图四组标题与卡片统一设置；截图页保留截图后行为和翻译。
- 接入所选蓝色回形针启动图标，以及适配菜单栏明暗外观的单色回形针标志；同步中英文说明与官网源码，保留实际已发布的 1.0.8 下载链接。
- 修复截图设置重复深链停在旧分区、统一重置遗漏两条截图快捷键、录制会话提前恢复全局热键，以及截图录制清除/关闭后显示与实际偏好不一致的问题；截图项不提供清空，原有四项保持可清空。
- Helper 优先按包含应用的 Bundle ID 定位，兼容 Snapclip.app、旧 Pasto.app 和用户改名；保留既有身份、延迟及重试逻辑。
- 应用、发布附件和 Sparkle 签名工具的缓存/下载/解包遵循受管外部输出路径；保留旧 hosted CI 布局、固定版本、公钥校验及 Universal 发布契约。
- 定向自验与独立审计已完成：生产录制器/会话 23 项、Helper 定位 10 场景及实际隔离生命周期、打包路径 8 项、更新源/工具路径 9 项通过。完整 native 包及 Universal 双架构包通过构建、版本、本地化名称、图标和严格签名检查；本地 DMG 已只读校验文件树、签名和 Applications 链接并卸载。独立 CUA 已验证中文四组 / 六条录制项、截图页无重复、区域录制、内部冲突保留旧值、重置取消和确认恢复六项默认。本轮中英截图/快捷键两页主体、五种 action、Apple on/off、关闭重开及重启保留也通过；英文设置标题、快捷键 AX 后缀和禁用全局热键帮助的三处中文残留已修复，生产文案 provider 中英各 39 项及四处源码接线通过独立审计；修复后的真实窗口 / AX 尚未重验，不代表全 App 英文无遗漏。真实截图 / OCR 设置深链、交叉占位初值、浅色外观、菜单栏图像抓取及物理 / 全局 Carbon 仍未验；未进行 Intel 真机运行、安装升级、提交或发布。
- 前轮新增截图接入 52 项与翻译 18 项原生验证，均经独立审计：前者覆盖真实设置/协调器/历史/Store 与私有剪贴板，截图引擎、Carbon、隐藏/焦点使用 double；后者完成已安装 Apple 模型的真实中英互译和合成图片 OCR 文本到服务，未执行可见 OCR 翻译面板、结果/错误卡或真实设置深链。保存/确认按钮本轮只核对源码；restore 只验原 draft 同对象转交。该轮未改产品源码或下载模型。
- 修复保存后 published items / 本地 baseline 的时间投影：仅在 Core Data 保存成功后读回实际 Item 日期，保留去重、身份、内容与排序。最终截图接入 63 项通过并经独立审计：PNG/text/color 序列化字段重开无差异、Date 精确相等，no-op、真实 required-data 保存失败 rollback 及合成 syncApply 时间分支通过。泛型事务返回值快照与 cloud journal save 前 capture 时序不在修复范围，不代表全 API / 全 Core 时间一致或真实云同步。
- 两项修复后重新构建 native Release，371 产品输入前后摘要稳定，1.0.9 版本、本地化名称、原身份、三个 arm64 可执行、图标字节和严格签名通过，guard exit 0；未启动或安装应用，Universal / DMG 仍为修复前历史结果。
- 前轮 CUA 两次隐式无隔离启动与收尾中断/后续清理已如实记录在 [HANDOFF](HANDOFF.md)，不能称全程完全隔离；证据与完整边界见 [TESTING](replica/TESTING.md)。

## 1.0.9 - 2026-11-09

- 新增截图：⌘⇧A 区域截图显示遮罩与十字光标，拖选矩形后松手直接进入标注编辑器，按 Esc 取消不产生任何条目。
- 新增截图：⌘⇧E 直接抓取当前屏幕并进入同一个标注编辑器。
- 标注编辑器的“确认”把图片写入 Pasto 历史并当场可用 ⌘V 粘贴，“保存”仅导出文件、不写入历史，这是预期行为。
- 编辑器提供矩形、箭头、画笔、马赛克、聚光灯、文字、二维码、OCR 和钉图等工具，界面包含 668 条中文词条；编辑器内可用 `,` 和 `.` 翻阅历史图片。
- 截图期间 Pasto 面板自动收起、不会被拍进底图，取消后恢复；双击遮罩可挂起本次截图，下次按 ⌘⇧A 时恢复继续标注。
- 新增长截图：编辑器右侧竖排工具条的“滚动截图”支持自动滚动（注入滚轮事件，需要 macOS 辅助功能授权）和手动滚动（自行滚动滚轮，无需授权），结束后进入裁剪，确认后回到编辑器。
- 长截图实测可用两条路径：⌘⇧A 手绘矩形，以及双击遮罩挂起后恢复再拖矩形。
- 长截图的选框内必须只含滚动内容：把窗口标题栏、工具栏或标签栏框进去时，自动滚动会中途静默结束且不写入历史，把上边缘往下拖让固定栏落在框外即可正常跑完。
- 窗口吸附（⌘⇧A 点击窗口）与 ⌘⇧E 全屏两条路径的“滚动截图”按钮默认禁用，属上游设计；窗口吸附后拖动选区边缘可解禁，但仍需遵守上面的选框规则。
- 钉图与图片文字识别（OCR）已在本机实测可用。
- 截图翻译点击后提示需先在“设置 → 翻译”启用，但截图的所有设置项目前都未接入 Pasto 设置面板，暂时无法配置。
- 录屏入口已存在，是否可用尚未验证。
- 未验证项：窗口吸附门禁、多显示器、自动滚动的拼接质量，以及长截图在其他应用中的表现。
- 截图引擎为 MIT 许可的 capcap，上游文件逐字节保留在 `replica/Vendor/capcap/`，适配代码位于 `replica/Sources/Pasto/Screenshot/`。
- 已知限制：安装包仍为临时签名，更新后可能仍需重新开启辅助功能授权；编辑器内的“打开设置”按钮和钉图窗口的“编辑”按钮仍是占位，点击无反应。

## 1.0.8 - 2026-11-06

- 修复面板顶部搜索按钮被透明输入层拦截点击的问题，根据当前搜索状态分派原生鼠标命中。
- 对照 Paste 原版搜索回调链，点击后同步展开搜索并设置输入焦点，消除等待 SwiftUI 刷新造成的延迟，沿用原版展开动画。
- 增加隔离搜索入口回归，覆盖 27 个命中点、三轮鼠标搜索和三轮 ⌘F、输入筛选及空搜索收起，并检查鼠标事件返回前已获得输入焦点。
- 本机 macOS 26.2、Apple 芯片和 SDK 26.5 的 Release 构建及实际点击输入验证通过。Intel 真机和旧系统仍待验证。
- 同步中英文 README、官网及测试范围说明，继续提供 Universal DMG 和签名应用内更新源。
- 当前为临时签名，应用更新后辅助功能授权可能需要重新开启。

## 1.0.7 - 2026-11-04

- 发布供 1.0.6 用户验证应用内更新的新版本，沿用现有功能，通过“关于 Pasto → 检查更新 → 下载并安装”升级。
- 继续提供一个兼容 Intel 与 Apple 芯片的 Universal DMG，以及使用原有 Ed25519 密钥签名的更新源和安装包。
- 同步中英文 README 和官网的版本说明，正式发布后自动同步下载链接。
- 当前仍为临时签名，更新后的辅助功能授权可能需要重新开启；授权连续性未通过此前实测，本版不声明已解决。

## 1.0.6 - 2026-11-04

- 在“关于 Pasto”中新增版本检测与“下载并安装”入口，异步读取 GitHub 最新正式 Release，支持手动重新检查。
- 接入 Sparkle 2.10.1，使用完整 Universal DMG 完成应用内下载、签名验证、安装及重启，继续兼容 Intel 与 Apple 芯片。
- 正式版发布流程新增 Ed25519 签名更新源 appcast.xml，同时校验更新私钥与应用嵌入公钥是否匹配，缺失或错误密钥时阻止发布。
- 同步中英文 README、官网及应用内更新说明。1.0.5 及更早版本需先手动安装 1.0.6，之后才能使用应用内更新。
- 本机双架构构建、更新器启动、版本检测及签名防篡改测试通过。macOS 26.2 的隔离应用已实际完成 Sparkle 下载、安装和重启。
- 已知限制：当前仍为临时签名，实测更新前辅助功能授权为 true，更新后为 false，尚未解决更新后的重复授权；Pasto 线上跨版本升级及其他 macOS 版本仍待验证。

## 1.0.5 - 2026-11-04

- 修复设置插图依赖开发机资源路径导致的安装后闪退，统一设置、本地化、音效和 Stack 的应用内资源查找。
- 修复部分 Paste 分组记录因缺少规范校验值而无法保存的问题，保留原始内容字节，支持实际安装位置查找和历史模型匹配。旧版 v4/v5-old 数据库需要先由新版 Paste 升级。
- 将无法被 CoreUI 正常读取的 Stack 裁剪目录替换为原版导出的 1×/2× 模板 PNG，并校验 Retina 像素覆盖。
- 对照原版补齐较旧 macOS 的背景材质及新旧系统卡片阴影分支。
- 默认构建 Universal 应用，按需嵌入当前 Swift 工具链的兼容动态库，校验主程序、助手和 MCP 的双架构、最低系统版本及运行库搜索路径。
- 同步中英文 README 和官网的本次修复、构建方式及可选 iCloud Drive 同步说明，将后续文档同步规则写入项目 AGENTS.md。
- 本机 arm64 与 Rosetta x86_64 的隔离资源、分组导入和通用包校验通过。旧系统及 Intel 真机运行仍待复测，四项既有扩展存储回归失败见兼容迁移报告。

## 1.0.4 - 2026-11-03

- 设置窗口改用原生分栏和侧栏列表，支持整行点击与键盘导航，并对齐通用、隐私、快捷键和 MCP 页面布局。
- 修复 iCloud 同步标题字号与其他设置项不一致的问题，保留同步状态及单开关入口。
- 对照 Paste 调整快捷键设置的无边框修饰键选择器、36 点行高、输入框留白与标题字号。
- 删除历史确认附着在可见设置窗口；删除与快捷键重置确认默认取消，减少误操作。
- 增加关闭窗口的 ⌘W 菜单命令，完善应用排除列表、粘贴目标插图及 17 种语言的设置说明。
- 继续发布单个 Universal DMG，同时支持 Intel 和 Apple 芯片；上述设置变更经过定向验证，不代表原版全部功能一比一验收。

## 1.0.3 - 2026-11-03

- 整合离线 P0/P1 迁移修复，覆盖历史记录存储与恢复、原生卡片集合、搜索、编辑、快捷键和 Stack 等路径；不代表全部原版函数或交互已一比一验收。
- 修复分组颜色点被拉长的问题，保留整块标签点击范围及原版编辑焦点环。
- 修复旧版 SQLite 数据升级和应用启动兼容问题，保留本机既有历史及分组。
- 更新发布后的下载链接同步流程，自动刷新中英文 README 与官网，并部署 GitHub Pages。
- 新增面板拉起性能排查报告；关闭系统窗口动画等方案仅为隔离实验，本版本尚未纳入相关性能优化。
- 继续提供一个 Universal DMG，同时兼容 Intel 和 Apple 芯片。

## 2026-11-01 本地迁移复查第188轮（未发布）

- 对齐格式切换及编辑字体规范化的描述符读取与失败回退时机，保留字体创建失败的两种原策略。
- 批量核对选区union、逐段格式变换、保存范围的Undo及实际工具栏路径，已有等价实现直接复用。
- 2804项源码检查覆盖通过；已确认差异250/250已修，其他编辑及OCR真实父合同继续核对。

## 2026-11-01 本地迁移复查第187轮（未发布）

- 文本进入和取消编辑按原版使用已持有正文，移除多余记录重读及提前抢焦点。
- 保留提交重读、观察更新和窗口展示后的独立聚焦，未改布局样式。
- 2786项源码/静态检查通过；已确认差异247/247已修，编辑及OCR其他真实父合同继续核对。

## 2026-11-01 本地迁移复查第186轮（未发布）

- 补齐搜索建议description协议与完整查询文本格式化，保留原顺序、空文本、日期和分组名称规则。
- 启动安装同本地数据上下文的分组名称回调，支持动态名称和重入替换，避免缓存或UUID猜测。
- 2770项源码/静态检查通过；已确认差异246/246已修，未知函数和其他实际父合同继续核对。

## 2026-11-01 本地迁移复查第185轮（未发布）

- 筛选图标改读同本地实体：应用原图/空图像、设备专属符号、本地分组颜色圆点，保留原名称匹配与回退顺序。
- 复用原请求工厂及圆点/描边算法；删除旧缓存和NSWorkspace猜图路径，CKShare协作子链保持排除。
- 2751项源码/静态检查通过；已确认差异245/245已修，实际包装器消费者和未知函数继续核对。

## 2026-11-01 本地迁移复查第184轮（未发布）

- 筛选建议按原方法生成标题，保留原始类型值/大小写，图标后解析日期和分组标题；合法空名不替换。
- 核实并复用UTF16上下文、光标边界和原节点候选输入；修正伪代码遗漏String inout写回的误判风险。
- 2731项源码/静态检查通过；已确认差异242/242已修，原查询格式分支和图标服务继续核对。

## 2026-11-01 本地迁移复查第183轮（未发布）

- 搜索建议控件按原show链延迟创建；键盘监听、选择及冷却由列表随窗口管理，逐行保存接受回调。
- 鼠标监听强持锚点、分段弱读菜单；鼠标/失焦先取回调再交由原关闭链处理，保留Esc收起底部面板。
- 2714项源码/静态检查通过；已确认差异241/241已修，真实context和未知函数继续核对。

## 2026-11-01 本地迁移复查第182轮（未发布）

- 搜索建议菜单先更新回调/条目并清选中，再定位窗口；移除额外空行关闭，定位失败保留对应鼠标监听anchor。
- 2694项源码/静态检查通过；已确认差异238/238已修，完整上下文/监听生命周期及未知函数继续核对。

## 2026-11-01 本地迁移复查第181轮（未发布）

- 搜索建议定位改为原owner可空回调，缺少布局管理器时保留菜单；有效零矩形正常交付。
- 2680项源码/静态检查通过；确认差异237/237已修，完整菜单/context及未知函数继续核对。

## 2026-11-01 本地迁移复查第180轮（未发布）

- 搜索建议接回已安装可选数据源，每组重新读取，保留源替换、nil、独立错误与日期行为。
- 2662项源码/静态检查通过；确认差异236/236已修，完整菜单生命周期及未知函数继续核对。

## 2026-11-01 本地迁移复查第179轮（未发布）

- 搜索建议任务绑定实际搜索框并持有到请求结束；取消检查移到候选生成后，仅清菜单，不取消较新的任务。
- 2645项源码/静态检查通过；已确认差异234/234已修，完整producer及未知函数继续核对。

## 2026-11-01 本地迁移复查第178轮（未发布）

- 搜索建议接受复用同一协调器，接受/关闭回调弱引用原搜索框；修复Undo恢复时查询重入重复写历史。
- 2628项源码/静态检查通过；已确认差异232/232已修，完整建议生产者及未知函数仍待核对。

## 2026-11-01 本地迁移复查第177轮（未发布）

- 筛选弹窗使用独立查询快照，更新后只回调打开它的搜索框，移除全局查询回退。
- 2609项源码/静态检查通过；已确认P0/P1差异230/230已修，整体迁移及未知函数仍待核对。

## 2026-11-01 本地迁移复查第176轮（未发布）

- 分组筛选保留原始字符串标识，标题读取原生列表名称，缺项回到原标识。
- 2590项源码/静态检查通过；已确认差异229/230（99.57%），筛选模型查询快照与弱回调仍待修复，整体迁移未验收。

## 2026-10-31 本地迁移复查第175轮（未发布）

- 修复富文本编辑事件的owner生命周期：视图由桥接层持有，样式通知后重新弱读owner，再决定是否发送内容通知。
- 2572项源码/静态检查通过；确认差异清单228/228（有限100%），剩余一个源码待证入口，整体迁移未验收。

## 2026-10-31 本地迁移复查第174轮（未发布）

- 核实搜索TextView解档初始化的真实注册、默认字段及超类返回合同，确认现有实现可复用，源码待证由2项减为1项。
- 2558项源码/静态检查通过；247生产文件未改，确认差异清单227/227（有限100%），整体迁移未验收。

## 2026-10-31 本地迁移复查第172轮（未发布）

- 接通卡片拖入本地分组/历史标签，按原条目标识读取、同List分支写入及错误处理，保持分组重排。
- 2546项源码/静态检查通过；已确认差异227/227（有限100%），两个未知及整体迁移未验收。仅本地源码修改，不编译运行或提交发布。

## 2026-10-31 本地迁移复查第171轮（未发布）

- 分组标签接通原生对象ID/更新快照，按原diff规则局部更新或重建，独立同步选择并重新配置拖放后的标签。
- 2529项源码/静态检查通过；关闭列表源有限差异，新增卡片拖入分组入口待修，总226/227（99.56%）。完整迁移未验收，不编译运行或提交发布。

## 2026-10-31 本地迁移复查第170轮（未发布）

- 标签配置前更新显示索引；拖放提交解锁后完成布局，并将目标位置的选中标签滚入可见区域。
- 2511项源码/静态检查通过，已确认差异225/226（99.56%）；完整renderer/拖放链与两个未知合同保留。未编译运行或提交发布。

## 2026-10-31 本地迁移复查第169轮（未发布）

- 分组拖放按实际显示顺序定位；保存及本地排序期间暂停快照，随后在主队列处理最新数据，防止重复移动。
- 2501项源码/静态检查通过；有限差异进度225/226（99.56%），完整分组消费者与两个未知合同继续开放。未编译运行或提交发布。

## 2026-10-31 本地迁移复查第168轮（未发布）

- 创建和右键重命名改用同原生List的一次事件，移除兼容缓存门和字符串待办；按对象ID定位标签，滚动后进入既有编辑器。
- 2489项源码/静态检查通过；乐观applier链仍待，225/226（99.56%）有限进度保持，不编译运行或提交发布。

## 2026-10-31 本地迁移复查第167轮（未发布）

- 拖放排序接入原生全List身份和顺序，迁移index写入、后台metadata KVO、保存失败回滚及通知合并顺序；String标识不再先经UUID过滤。
- 2477项源码/静态检查通过；创建及乐观applier消费者仍待，225/226（99.56%）有限进度保持，不编译运行或提交发布。

## 2026-10-31 本地迁移复查第166轮（未发布）

- 分组删除改用同一原生List贯穿计数、panel内确认与事务；按真实归属清理，保留历史内容，补齐读取失败后的本地删除分支。
- 2466项源码/静态检查通过；原生排序等仍待，225/226（99.56%）有限进度保持，不编译运行或提交发布。

## 2026-10-31 本地迁移复查第165轮（未发布）

- 分组菜单计数、改名与颜色修改持有同一原生List，补齐名称比较、颜色失败分支和菜单错误收尾；避免旧兼容字段覆盖修改。
- 2455项源码/静态检查通过；原生删除和排序仍待，225/226（99.56%）有限进度保持，不编译运行或提交发布。

## 2026-10-31 本地迁移复查第164轮（未发布）

- 标签接入原生全List实时集合和原生标识选择；保留ObjectID原始位置，删除后按旧索引选择邻近项，不再强制回历史。
- 2442项源码/静态检查通过；原生写动作仍待迁，225/226（99.56%）计数保持，不编译运行或提交发布。

## 2026-10-31 本地迁移复查第163轮（未发布）

- 读取时补齐缺少兼容数据行的原生普通分组，保留原生名称、属性与排序；不写数据库。
- 确认标签实时数据源和选择仍有差异，新增待修记录：225/226（99.56%），未虚报整条链已迁；2428项静态检查通过。

## 2026-10-31 本地迁移复查第162轮（未发布）

- 新分组改用原生实体初始化与保存校验生成metadata/排序，不再提前手写日期、元数据和最大分组序号；保存后从同对象更新兼容值与返回结果，保留旧归档/历史创建路径。
- 2420项源码/静态检查通过；既有地址追加一项合同，不增加225函数分母，不编译运行或提交发布。

## 2026-10-31 本地迁移复查第161轮（未发布）

- 复核保存失败后的Undo/通知及成功发布边界；移除独立文本setter从伪代码猜测的整数返回，保留赋值，不冒称原完整Swift ABI已恢复。
- 2408项静态检查通过；有限计分保持225/225、两个未知不关闭，无编译运行提交发布。

## 2026-10-31 本地迁移复查第160轮（未发布）

- 修正原事务错误路径的判断：保存失败时补齐DB诊断、逐项新增/修改校验和同上下文回滚，重新抛出最初保存错误；业务回调错误仍直接退出。
- 2400项源码/静态检查通过，保留历史失败日志与真实ARM证据；有限差异225/225，整体完成度未证，不编译运行或提交发布。

## 2026-10-31：原始数据空值桥接（第一百五十九轮，本地）

- 对齐原版NSData空值桥接，继续空表示解码、搜索诊断与预览回退，保留真实Objective-C异常处理。
- 2390项源码静态检查通过；未编译、运行或发布。

## 2026-10-31：编辑保存失败处理（第一百五十八轮，本地）

- 文本、图片、链接和颜色编辑对齐原事务错误收口，移除多余系统错误弹窗，保留各自结束与刷新动作。
- 2382项源码静态检查通过；未编译、运行或发布。

## 2026-10-31：图片延迟读取诊断（第一百五十六轮，本地）

- 图片索引延迟加载对象失败时，使用原命名日志记录本地warning并返回空值，保留正常图片提取和文本路径。
- 2366项源码静态检查通过；未编译、运行或发布。

## 2026-10-31：原生创建日期字段（第一百五十五轮，本地）

- Item新增独立原生创建日期和插入回调，修复搜索诊断读取不存在字段的问题；旧库沿用已存日期回填，已有内容不重建。
- 2358项源码静态检查通过；未编译、运行或发布。

## 2026-10-31：序列化格式源码复核（第一百五十四轮，本地）

- 确认原版useBinaryPlist默认值、编码失败分支及五条本地写入路径，复用现有实现，未改应用源码。
- 新增8项定向静态检查通过；复用输入不变的2340项既有验证证据，未编译或运行。

## 2026-10-31：原生数据对象本地日志（第一百五十三轮，本地）

- ItemData创建时持有本地日志对象，主读取和搜索读取共用，保留旧模型和异常解码逻辑。
- 2340项源码静态检查通过；未编译、运行或发布。

## 2026-10-31：来源创建与保存回调（第一百五十二轮，本地）

- Application、Device接入原生创建日期及共享保存日期回调，保留旧模型候选和来源兼容字段。
- 2332项源码静态检查通过；未编译、运行或发布。

## 2026-10-31：记录原生保存回调（第一百五十一轮，本地）

- 将相同保存回调移到Item/List/Metadata共同基类，让原生记录关系和时间变更也更新updatedAt；分组原有回调体保持。
- 2322项源码静态检查通过；未编译、运行或发布。

## 2026-10-31：分组本地保存时间戳（第一百五十轮，本地）

- 按原版willSave条件，为已有List/Metadata的本地实际改动更新updatedAt，保留新插入、syncApply作者及无改动分支和父类调用。
- 2314项源码静态检查通过；未编译、运行数据库或发布。

## 2026-10-31：分组原生插入校验（第一百四十九轮，本地）

- 接入List/Metadata子类、模型与默认排序，插入时恢复缺失metadata并保留已有metadata，父类校验错误继续传播。
- 保留旧模型候选、存档和现有创建helper；2306项源码静态检查通过，未编译、运行数据库迁移或发布。

## 2026-10-31：Stack 会话关闭与队列（第一百四十七轮，本地）

- 按原版真实创建/关闭所有权链，关闭Stack后释放窗口内容、观察者及本次队列，重新打开从空队列开始。队列不再写入或从旧偏好恢复；方向偏好与历史内容保留。
- 2290项源码静态检查通过；未编译、运行或发布，不声称完整ARC及UI生命周期验收。

## 2026-10-31：Stack 表视图拖动许可（第一百四十六轮，本地）

- 对照原版getter及本机AppKit默认行为，为实际Stack表格接入专用子类，明确允许鼠标按下移动窗口；行操作与布局保持。
- 2278项源码静态检查通过；未编译、运行或发布，未把实际拖动交互标为已验收。

## 2026-10-31：Stack 单元格归档构造（第一百四十五轮，本地）

- 对照原始嵌套NIB与构造器，移除Stack单元格coder入口的直接终止，改为初始化原生图标读取后转发父类；程序化构造保持。
- 2262项源码静态检查通过；未编译、运行归档或发布，未迁移布局与NIB加载父合同。

## 2026-10-31：默认快照同步交付（第一百四十四轮，本地）

- 搜索和分组集合按原默认ImmediateSnapshotScheduler同步发布首个待处理快照，取消额外上下文排队，保留缓存与更新合并顺序。
- 2246项源码静态检查通过；未编译、运行或发布，未声称实际时延测量。

## 2026-10-31：搜索与分组复用成员缓存（第一百四十三轮，本地）

- 集合按原版仅在ID顺序变化时重建成员Set；无待处理快照时复用缓存，保留相同ID的更新发布及空快照逻辑。
- 2230项源码静态检查通过；未编译、运行或发布，未声称时延实测。

## 2026-10-31：分组菜单三态与色点（第一百四十二轮，本地）

- 主分组菜单补全部、部分和未匹配三态及原12pt本地色点；点击任意状态仍只批量分配一次，保留创建和取消固定顺序。
- 2214项源码静态检查通过；未编译、运行或发布，完整P1迁移继续。

## 2026-10-31：分组定位读取当前归属（第一百四十一轮，本地）

- 单项定位从原生项目读取历史及所属分组，取消旧内容归档和缓存分组的前置依赖；定位回调沿用原生输入ID，保留旧值兼容规则。
- 2198项源码静态检查通过；未编译、运行或发布，完整P1迁移仍在进行。

## 2026-10-31：复用离线编辑链并确认共享权限范围（第一百四十轮，本地）

- 批量核验四类内容显式编辑输入链，复用现有实现；明确原共享权限与普通离线类型检查的边界。
- 新增12项源码静态检查通过；生产代码保持，未编译、运行或发布。

## 2026-10-31：链接编辑直接使用原生项目（第一百三十九轮，本地）

- 链接编辑器构造取消先解码旧历史归档的条件，直接接收原生项目及已有URL观察/编辑路径；保留旧值和只读渲染适配。
- 2170项源码静态检查通过；未编译、运行或发布，完整P1迁移仍在进行。

## 2026-10-31：核对预览状态消费者范围（第一百三十八轮，本地）

- 静态确认已定位的顶部预览订阅属于Handoff，按当前范围排除该子链；保留本地状态发布及焦点逻辑。
- 新增8项静态检查通过，生产代码与旧测试未改；未编译、运行或发布。

## 2026-10-31：预览事件读取当前标识（第一百三十七轮，本地）

- 预览发布、编辑回调和脱离窗口登记按事件时点读取原生identifier及对象URI，保留旧值UUID回退。
- 2146项源码静态检查通过；完整模型/生命周期与两个待证地址继续保留。未编译、运行或发布。

## 2026-10-31：预览使用存储对象身份（第一百三十六轮，本地）

- 原生预览查重与注册统一使用Core Data objectID URI，旧值数据保留UUID兼容路径。
- 2130项源码静态检查通过；完整生命周期、原标识字符串桥及两未知地址仍待证。未编译、运行或发布。

## 2026-10-31：预览保留所选项目对象（第一百三十五轮，本地）

- 显式传入项目对象的卡片与Stack预览，直接沿用该对象；没有输入时保留集合定位和滚动重试。
- 2114项源码静态检查通过，完整预览身份/生命周期及两未知地址继续待证。未编译、运行或发布。

## 2026-10-31：搜索空主内容的详细诊断（第一百三十四轮，本地）

- 对齐预览回退前本地诊断，保留成功回退日志、内容类型顺序及实际字节摘要；同步标记只查询本地元数据。
- 2102项源码静态检查通过；原模型适配、两个待证地址与完整父合同继续保留。未编译、运行或发布。

## 2026-10-31：恢复空剪贴板表示的诊断（第一百三十三轮，本地）

- 搜索空表示数组按原版记录数据大小与6字节十六进制前缀；诊断读取失败仍继续内容回退。
- 2086项源码静态检查通过；另一个空主内容详细诊断继续待修。未编译、运行或发布。

## 2026-10-31：搜索内容读取诊断（第一百三十二轮，本地）

- 对齐原版内容读取失败、对象类型不符两条命名 level 2 本地日志，保留图片与其他异常路径。
- 2074项源码静态检查通过；空数据和空内容详细诊断继续待修，未编译、运行或发布。

## 2026-10-31：搜索原始数据异常后的回退（第一百三十一轮）

- 搜索与主面板复制复用同步原始数据读取器；Objective-C getter异常记录错误并返回空表示后，搜索继续原生预览回退。
- 主面板保留按数据对象缓存日志器，搜索保持私有context所属队列，正常读取及普通缺失数据边界保留。
- 2062项源码与静态检查通过；两个待证地址未凭邻近签名或资源缺失升级完成。未编译、运行、提交或发布。

## 2026-10-31：原生搜索记录与空内容回退（第一百三十轮）

- 索引记录直接读取原生元数据并延迟读取内容，避免旧兼容归档解码阻断索引记录构造。
- 空内容按原版预览类型恢复，富文本读取完整表示，保留unknown、缺失元数据及零长度字段的不同返回结果；旧值适配和原始归档不改写。
- 2048项源码与静态检查通过；P1继续复查具体父合同，未编译、运行、提交或发布。

## 2026-10-31：P1入口源码检查（第一百二十九轮）

- 复核搜索、分组、Stack、编辑和OCR当前入口，复用已对齐的有限合同，区分系统文字选区复制和新增整图OCR菜单。
- 新确认搜索记录构造依赖旧归档，以及空内容未走原生预览回退两处差异，重新打开对应合同，进入P1修复；未修改生产代码。
- 2030项源码与静态检查通过；仅本地证据与测试，不编译、运行、提交或发布。

## 2026-10-31：P0源码阶段收口并进入P1检查（第一百二十八轮）

- 原始指针链确认数据读取后的独立遥测回调；仅该子链按本阶段范围排除，本地错误日志仍保留。
- 已确认的P0源码差异修复完成，进入P1源码检查，再处理检查中发现的差异；不声称完整一比一迁移验收。
- 8项新增静态检查通过，2012项上轮检查所绑定的生产源码全部保持；本轮不重复跑整套。未编译、运行、提交或发布。

## 2026-10-31：剪贴板数据读取的本地错误日志（第一百二十七轮）

- 数据读取触发Objective-C异常时，按原版记录命名错误日志，再返回空内容；记录器由对应数据对象持有并复用。
- 保留正常读取、存储模型、归档迁移、编码和复制写入逻辑；不增加遥测能力。
- 2012项源码与静态检查通过；未编译、运行、提交或发布。

## 2026-10-31：采集记录的当前设备身份（第一百二十六轮）

- 新采集按原版设备标识查询并复用设备；未命中时才创建设备，保持设备初始化先于内容写入。已有设备和归档兼容数据保留。
- 迁移原版机型显示名称与读取失败回退；只迁移代码，不执行硬件信息读取。
- 1998项源码与静态检查通过，P0继续复查本地诊断路径；未编译、运行、提交或发布。

## 2026-10-31：混合分组条目的复制与拖放（第一百二十五轮）

- 旧多组归档条目与原生条目同时选中时，原生条目继续使用持有的实体，不再因整批回退而要求解码旧内容。旧值项的复制、拖放格式和整批聚合行为保留。
- 历史恢复只按ID准备旧值目标，原生目标保留同一对象；保留顺序和重复项，并维持各自的元数据写回规则。
- 1980项源码与静态检查通过，五个P0模块的有限边界审计已记录；未编译或运行。P0整体仍未完成，未提交或发布。

## 2026-10-31：新捕获设备顺序与未保存对象重试（第一百二十四轮）

- 原生查询未命中时，在写入内容和预览前初始化设备，随后更新来源应用时不再重复写设备；其他来源写入默认行为保持。
- 捕获失败留下的未保存对象，仅在尚无兼容内容时按原生元数据重试；已保存对象和非空损坏内容仍严格处理，保护已有分组。
- 1958项源码与静态检查通过，包括本地SDK的pending-fetch默认行为核对；未执行数据库故障注入、编译或运行。有限P0 73/73不代表整个P0完成，未提交或发布。

## 2026-10-31：捕获替换内容与设备关系保留（第一百二十三轮）

- 原生查重命中而状态缓存缺项时，只读取需保留的名称和分组等兼容元数据；新内容替换旧载荷，不再要求旧载荷、日期、预览和来源应用均能完整解码。可读的旧图片OCR分析仍可选保留。
- 更新已命中记录时保留创建设备关系，包括空关系；来源应用仍按本次捕获更新，新建记录及其他写入保持原设备处理。
- 1939项源码与静态检查通过；旧兼容元数据损坏仍报错，避免丢失旧分组。有限P0 73/73不代表整个P0完成。未编译、运行、提交或发布。

## 2026-10-31：采集原生查重与同实体更新（第一百二十二轮）

- 采集按原生checksum查询记录，保留原排序、单项结果与fetch失败为空的处理；命中后继续更新同一实体，避免状态快照选错记录或再次按UUID查找。
- 非采集导入比较、内容预览与来源/历史顺序保持；缓存缺项时的旧内容解码限制继续处理，不删除兼容成员数据。
- 1916项源码与静态检查通过；确认选区发布的已定位订阅用于跨设备Handoff，按离线范围排除该子链，本地焦点恢复保留。有限P0 73/73不代表整个P0完成。未编译、运行、提交或发布。

## 2026-10-31：原生拖放输入与实时标识（第一百二十轮）

- 拖放从当前已应用选区取得原生记录，失效项与对应预览一起跳过；保留嵌套内容分组，普通复制结果不变。
- 惰性拖放请求从保留的原生记录读取当前标识，避免使用本地UUID快照替代；旧数据兼容路径保留。
- 1886项源码/静态检查通过；P0已有73条有限差异均修复，不代表整个P0完成。按P0修复→P1检查→P1修复继续，未编译、运行、提交或发布。

## 2026-10-31：采集逐项发布与委托清理顺序（第一百一十九轮）

- 按原版在每个非空项目处理完成后立即追加到共享采集状态；后续类型读取可见相同已完成前缀。
- 每次类型读取前重新检查弱委托；委托不存在时绕过其格式过滤，存在时保持到过滤调用结束。回调结束后先清临时内容再记完成日志；Swift回调失败保留原清理和错误记录适配。
- 类型顺序、重复项及1GiB累计上限原文保持；1863项源码/静态检查通过。有限196/196（100%）不等整体迁移完成。未编译、运行、提交或发布。

## 2026-10-31：复制与轮询共用剪贴板状态（第一百一十八轮）

- 正常监控实例直接执行剪贴板写入，并由同一实例维护轮询使用的changeCount；保留写入表示顺序、空内容写入和后置保存/通知流程。
- 旧Writer作为兼容入口保留。自定义或同名异对象仍写入传入对象，并按旧规则同步注册实例计数；不建立全局强缓存或启动额外定时器。
- 1842项源码/静态检查通过；源码确认正常路径少一次初始化count读取，未声称实测提速。有限196/196（100%）不等整体迁移完成，继续P0。未编译、运行、提交或发布。

## 2026-10-31：恢复事务移至剪贴板写入后（第一百一十七轮）

- 对齐原版写入顺序：先写剪贴板并保存changeCount，再准备/保存恢复记录；准备或保存失败仍继续清理Undo并发送恢复通知，复制成功后的收起流程保持。
- 原生及旧值/ID入口共用相同顺序，选区解析和内容格式处理保持，不新增模式或等待。
- 1821项源码/静态检查通过。既有函数额外修复不重复计数；有限196/196（100%）不等整体迁移完成。继续P0，之后检查并修复P1。未编译、运行、提交或发布。

## 2026-10-31：原生恢复不回放旧内容或误删缺缓存记录（第一百一十六轮）

- 原生复制仅更新时间时，直接保存本地时间/历史兼容字段，不再经过通用Item内容回写；有其他本地修改时仍按原逻辑保存，旧值/ID入口保持。
- 保护本次恢复但显示缓存缺项的原生记录，避免被旧快照差分误判为删除；不创建替代记录，其他记录删除不受影响。
- 1802项源码/静态检查通过；现有有限196/196（100%）不等整体迁移完成。继续P0，之后检查并修复P1。未编译、运行、提交或发布。

## 2026-10-31：复制直接使用原生记录（第一百一十五轮）

- 原生复制直接读取捕获记录的内容、类型和来源；图片准备目录和数据后才读取文件名所需元数据，保留原聚合与写后事件顺序。
- 恢复时间保存直接使用同一原生记录；显示缓存缺项只跳过缓存投影，不再阻止原生保存。旧值和ID入口、错误后通知及Undo处理保留。
- 1781项源码/静态检查通过。有限差异196/196（100%）不代表整体迁移完成；优先继续P0，之后检查并修复P1。未编译、运行、提交或发布。

## 2026-10-31：Stack 按行读取原生内容（第一百一十四轮）

- Stack加入、更新、插入与消费直接传记录句柄，显示行时读取原生类型和预览；行数/高度不预解码队列。保留顺序和重复项、旧值API、原布局和动画时序；多文件标题保持懒读。
- 1755项源码/静态检查通过；新增并修2条有限合同同属1渲染链。有限194/194（100%）不是整体迁移完成，永久删除/owner等仍待核。未编译、运行、提交或发布。

## 2026-10-31：统一共享读取的分组类型门控（第一百一十三轮）

- 普通历史/搜索/观察/移除回退共用的记录投影仅接受rawType2原生分组，避免把其他List类型误作分组。旧归档多组成员保持，兼容策略仍待核对。
- 1731项源码/静态检查通过。本次补已计函数的消费者差异，不重复计地址；有限192/192（100%）保持，整体迁移未完成。未编译、运行、提交或发布。

## 2026-10-31：新建分组直接返回原生目标（第一百一十二轮）

- 新建分组保留原生实体，列表与预览菜单直接向该目标分配内容，省去按UUID重查；旧值接口、默认名、未用颜色优先及预览当前记录读取时点保持。
- 补齐原属性编码失败时以空属性继续设置类型并返回分组的分支，纠正旧反编译省略造成的错误传播判断。1721项源码/静态检查通过，192/192（100%）仅为有限已确认差异清单，完整迁移仍进行中；未编译、运行、提交或发布。

## 2026-10-31：对齐本地分组子菜单（第一百一十一轮）

- 取消固定放回分组子菜单，使用原本地化标签和已捕获记录；移除额外的顶层“从此分组移除”，保留当前列表的普通删除流程。
- 1701项源码/静态检查通过，新增并修1条有限拓扑差异；190/190（100%）仅为已确认差异清单。完整菜单/删除/模型合同仍开放，未编译、运行、提交或发布。

## 2026-10-31：列表菜单移除输入和显示资格（第一百一十轮）

- 从所有分组移除沿用打开菜单时捕获的记录，直接交原生移除事务；普通本地历史列表的显示条件改读非空输入及当前原生分组归属。搜索保留列表上下文，从当前分组移除仍待独立核对。
- 1689项源码/静态检查通过。新增两条有限差异并修复；189/189（100%）仅为已确认差异清单，完整迁移仍进行中。未编译、运行、提交或发布。

## 2026-10-31：原生分组移除及孤立记录清理（第一百零九轮）

- 原生记录移除分组按顺序处理当前owner；只在不属于历史且无分组时使用记录自身context删除，保留原排序值。兼容保存避免重复删除和覆盖原生内容/来源/时间等字段；旧值接口保持。
- 1674项源码/静态检查通过，新增并修2条有限合同、归同一移除流程；187/187（100%）仅为已确认差异清单。其他移除入口、兼容blob及完整错误/模型继续处理，未编译、运行、提交或发布。

## 2026-10-31：预览窗口分组菜单与默认创建（第一百零八轮）

- 预览菜单每次读取新的原生分组集合，以原生归属显示勾选/颜色，点击时使用预览当前记录；原生新建组直接使用默认名称再分组，不额外弹出命名框。旧值接口保持。
- 1650项源码/静态检查通过，新增并修2条有限合同；185/185（100%）仅为已确认差异清单。移除分组的原生事务及其他未闭合父链继续处理；未编译、运行、提交或发布。

## 2026-10-31：分组菜单使用原生实时集合（第一百零七轮）

- 分组菜单直接读取按原版List默认顺序维护的原生分组集合，懒加载并处理成员变化、重排和更新，不再先遍历值缓存再逐ID查询目标。菜单名读取当前分组实体，已有捕获和写入逻辑保持。
- 1630项源码/静态检查通过，新增并修1条有限合同；183/183（100%）仅为已确认差异清单。预览菜单及完整模型/生命周期继续处理，未编译、运行、提交或发布。

## 2026-10-31：分组菜单保留目标对象（第一百零六轮）

- 已有分组菜单在构建时强持目标分组对象，与选中记录一起传入事务，点击后不再按ID重新取目标；原有移动排序与旧ID接口保持。
- 1606项源码/静态检查通过，新增并修1条有限合同；182/182（100%）仅为已确认差异清单，完整分组生命周期及其他未闭合合同继续处理。未编译、运行、提交或发布。

## 2026-10-31：分组菜单直接修改原生记录（第一百零五轮）

- 分组菜单和新建组后的分配保留捕获的原生记录，按原版先读取目标组、过滤已有归属、移动和排序；读取失败不移动。兼容缓存随后更新，避免重复写入分组关系和顺序。
- 1588项源码/静态检查通过，新增并修1条有限合同；181/181（100%）仅表示已确认差异清单。其他组入口、完整模型和错误生命周期继续处理，未编译、运行、提交或发布。

## 2026-10-31：核实两类图片旋转入口（第一百零四轮，仅验证）

- 绑定原版工具栏按钮的真实回调，确认配置步进旋转与通用400ms延迟提交属于不同入口；本轮复用已有工具栏局部实现，未修改应用代码。
- 1570项源码/静态检查通过，新增12项；有限已确认差异仍180/180（100%），未将只读核对计作新修复，通用旋转及完整Undo/异步仍未闭合。

## 2026-10-31：图片原生创建、读取和提交刷新（第一百零三轮）

- 原生图片创建和取消直接读取同一实体，尺寸取当前预览元数据；不再先解析DTO或依赖旧Store列表。提交后保留当前画布，取消时才重读原图，旧值接口继续保留。
- 1558项源码/静态检查通过，新增并修3条有限合同，180/180（100%）；图片异步/Undo、完整错误及其他未闭合模块继续处理。未编译、运行、联网、提交或发布。

## 2026-10-31：颜色与链接直接读取当前原生元数据（第一百零二轮）

- 原生颜色创建不再要求完整DTO；颜色、URL与本地元数据刷新使用同一当前实体。编辑颜色时保留屏幕输入并更新模型，链接事件不覆盖正在输入的URL；旧值入口与保存代码保留。
- 1540项源码/静态检查通过，新增并修3条有限合同，177/177（100%）；完整渲染、删除生命周期与图片异步等继续核对。未编译、运行、联网、提交或发布。

## 2026-10-31：图片、颜色与链接保存使用捕获的原生实体（第一百零一轮）

- 三类编辑保存直接向同一原生实体写入，复用文本已有事务：校验和有效后替换内容，再生成预览，保留原生记录时间；旧值接口继续保留。图片接口保留空表示并拒绝非空且无支持图像类型的输入。
- 1522项源码/静态检查通过，新增并修3条有效提交有限合同，174/174（100%）；完整读取/通知、图片异步与错误和模型仍未完成。未编译、运行、联网、提交或发布。

## 2026-10-31：文本预览创建与编辑资格直接使用原生输入（第一百轮）

- 空格预览、脱离窗口、选区更新及编辑窗口的原生文本路径不再先解整份条目；编辑资格和Writing Tools直接读取原生类型，保留完整筛选后逐项路由及窗口登记顺序。
- 1504项源码/静态检查通过，新增并修2条有限差异，171/171（100%）；非文本、完整错误与模型父合同继续核对。未编译、运行、联网、提交或发布。

## 2026-10-31：预览标题栏与分享直接读取当前实体（第九十九轮）

- 原生预览标题、分组外观和分享数据不再先解析整份条目或读取UUID缓存；正文复用相同原始内容读取方法，保持此前错误处理。删除顺序、旧值入口与布局不变。
- 1486项源码/静态检查通过，新增并修1条有限差异，169/169（100%）；完整父合同仍待核对，未编译、运行、联网、提交或发布。

## 2026-10-31：文本预览直接读取原生内容（第九十八轮）

- 文本预览的初值、条目变更通知及重新载入直接读取ItemData中的原始表示，不再先解整份条目元数据；正文基线与编辑中保留输入的行为不变。原生raw getter的Objective-C异常按原版更新为空文本。
- 1471项源码/静态检查通过；新增并修1条有限差异，清单168/168（100%）。缺失字段、完整坏字节解码等仍未完成，未编译、运行、联网、提交或发布。

## 2026-10-31：分离实体查询与内容读取错误（第九十七轮）

- 实时条目提供者只在对象查询失败或类型不符时返回空；内容投影放在句柄消费者处，避免把有效条目的内容错误当作不存在而静默跳过选区。必需/索引读取共用同一提供者。
- 1456项源码/静态检查通过，已确认有限差异清单167/167（100%）；完整内容解码、实体模型和生命周期仍未完成，此比例不是整体复刻完成率。未编译、运行、联网、提交或发布。

## 2026-10-31：预览卡片不可见时按索引滚动重试（第九十六轮）

- 原生预览先取当前索引对应条目和可见卡片，未就绪则滚动；仅成功且视图仍存活时按同一索引重新读取，不复用滚动前的条目。已有原生弹出窗的关闭/显示也在取得有效卡片后处理。
- 1441项源码/静态检查通过，有限进度保持166/167（99.40%）；相交卡片同步回调及完整重入等边界未运行验证。未编译、运行、联网、提交或发布。

## 2026-10-31：普通预览与拖出窗口保留同一条目（第九十五轮）

- Space、卡片与Stack预览及选区定位回调传递原生条目，弹出窗持有该条目；拖出或转入编辑窗口时沿用它，不按UUID重查历史缓存。修复选区回调中集合条目与内容参数的类型不一致。
- 1428项源码/静态检查通过，有限进度保持166/167（99.40%）。原版缺可见卡片时的异步重试等完整交互仍开放；未编译、运行、联网、提交或发布。

## 2026-10-31：预览随原生条目删除关闭（第九十四轮）

- 原生编辑预览按条目所属上下文接收变更，初始显示和后续更新共用实体输入；删除时先取消标题编辑，再关闭所属窗口，不在删除后读取正文。正文观察器保留原版忽略删除的不同策略。
- 1415项源码/静态检查通过；普通弹出预览仍保留旧缓存入口，有限进度保持166/167（99.40%）。修正反编译伪代码造成的“初始实体为nil”误判，未编译、运行、联网、提交或发布。

## 2026-10-31：卡片标题回写同一条目（第九十三轮）

- 卡片从渲染、复用到标题提交保留同一原生条目；实体发生变化时刷新标题回调，避免同UUID内容复用旧目标。
- 1401项源码/静态检查通过。原版缺项卡片与预览标题删除通知仍待迁移，有限进度保持166/167（99.40%）；未编译、运行、联网、提交或发布。

## 2026-10-31：标题提交对齐原版处理顺序（第九十二轮）

- 提取共享标题处理：显示值相同不改，输入不同时去除首尾空白，清空时区分nil与空字符串。原生预览标题先比较再开启事务，并写回会话持有的实体，不更新时间。
- 旧ID入口复用规范化但保留事务适配。1386项源码/静态检查通过，有限进度仍166/167（99.40%）；完整迁移未完成，未编译、运行、联网、提交或发布。

## 2026-10-31：正文保存回写同一条目（第九十一轮）

- 原生编辑入口直接回写会话持有的实体，不按UUID重找目标，缓存缺项也不会拒绝有效原生输入；保留该实体当前元数据及时间，避免正文编辑额外刷新排序时间。
- 旧值入口保留兼容查询和时间更新。1371项源码/静态检查通过，有限进度仍166/167（99.40%），完整迁移未完成；未编译、运行、联网、提交或发布。

## 2026-10-31：编辑入口保留选中的原生条目（第九十轮）

- Cmd+E及本地写作工具入口保留选中条目句柄，筛选后将同一条目交给正文观察器，不再在该路径按UUID重新查询；窗口与编辑呈现顺序保持。
- 1356项源码/静态检查通过，有限进度仍166/167（99.40%）。普通预览和写回等适配尚未全部迁移，未编译、运行、联网、提交或发布。

## 2026-10-31：正文编辑直接观察原生条目（第八十九轮）

- 正文预览持有条目及其上下文，按对象ID接收变更；编辑中刷新模型基线、保留当前输入，退出编辑时读取原生现值。
- 删除/缺项更新不再自动关闭正文窗口；无原生源内容保留旧入口。1341项源码/静态检查通过，完整迁移未完成，有限进度保持166/167（99.40%）；未编译、运行、联网、提交或发布。

## 2026-10-31：文本编辑复用原生内容替换（第八十八轮）

- 正文提交在同一事务内准备内容，先替换原生数据，再生成预览；相同内容仍按原版更新，保存阶段避免重复替换。格式识别设置停止标志后继续处理当前属性字典。
- 核实原版先退出编辑再提交，现有界面顺序保留。1326项源码/静态检查通过，有限差异仍166/167（99.40%）；完整迁移未完成，未编译、运行、联网、提交或发布。

## 2026-10-31：标题改用独立元数据（第八十七轮）

- 按原版将可选标题独立保存并供实时卡片与搜索读取；仅重命名不再重写内容归档或更新内容时间。提交统一处理首尾空白、默认标题及清空标题。
- 补齐旧模型候选与一次迁移代码；未执行实际数据库迁移。1313项源码/静态检查通过，有限差异计数保持166/167（99.40%），完整迁移未完成；未编译、运行、联网、提交或发布。

## 2026-10-31：原生单项粘贴不再重查旧ID（第八十六轮）

- 双击与数字快捷键在已应用实体查询失败时停止本次粘贴，不再转入独立ID写入；旧值界面的兼容路径保留。
- 1298项源码/静态检查通过，已有合同覆盖补全，计数保持166/167（99.40%）。完整迁移未完成；未编译、运行、联网、提交或发布。

## 2026-10-31：选区跳过不可用实体（第八十五轮）

- 已应用选区读取按原版可选ID查询处理，跳过读取失败或类型不符的项，保留顺序；普通渲染及必需索引读取仍严格检查。
- 1285项源码/静态检查通过，有限差异清单已修166/167（99.40%）。完整迁移未完成；未编译、运行、联网、提交或发布。

## 2026-10-31：分组菜单保留打开时的选区（第八十四轮）

- 添加到现有分组或新建分组时复用菜单创建时的选区，避免点击时转而读取新的选区；空选区与旧直接入口分开处理，强引用保留到写操作完成。
- 1271项源码/静态检查通过，有限差异清单已修165/166（99.40%）。完整迁移未完成；未编译、运行、联网、提交或发布。

## 2026-10-31：Stack保留原生内容引用（第八十三轮）

- 捕获和多选加入Stack改为保留原生实体；快捷键和行菜单直接交实体恢复输入，旧UUID存档保留原有重载/删除校验。
- 判空、首项和高度使用ID，避免这些检查读取整队载荷。1259项源码/静态检查通过；完整迁移仍未完成，计数保持164/165（99.39%）。未编译、运行、联网、提交或发布。

## 2026-10-31：Stack快捷键在执行时处理权限（第八十二轮）

- 移除Stack注册⌘V时的辅助功能权限前置条件，保留现有粘贴权限提示、队首消费和写入处理。
- 1241项源码/静态检查通过；清单已修164/165（99.39%），完整迁移未完成。未编译、运行、联网、提交或发布。

## 2026-10-31：Stack保留重复项并逐行移除（第八十一轮）

- 按原版队列允许相同内容重复入队；右键移除或粘贴成功只消费当前行，保留同ID的其他项。原有队首消费、反转和动画顺序保持。
- 1232项源码/静态检查通过；新增并修复1项差异，清单已修163/164（99.39%）。未编译、运行、提交或发布，完整迁移仍未完成。

## 2026-10-31：保留复制和归组的完整输入（第八十轮）

- 单项复制直接使用传入内容；Set归组适配保留缓存外的请求ID，再由事务处理当前状态。
- 复制准备阶段仅在持久版本变化时读取/合并状态，避免把有效原生选区误判为缺失；原有预建事务及保存/通知顺序保持。1216项源码/静态检查通过，有限清单162/163（99.39%）；未编译、运行、提交或发布。

## 2026-10-31：列表按对象引用保留成员（第七十九轮）

- 普通列表与搜索结果直接保留FRC ID/对象引用，Store旧快照缺项不再丢掉有效成员；选区计算只读ID，可见渲染和动作按需读取内容。
- 主选中项使用已应用列表，双击/数字粘贴按已应用ID交持实体入口。旧归档/回收站保留兼容。1199项源码/静态检查通过；有限清单162/163（99.39%），未编译、运行、提交或发布。

## 2026-10-31：实时读取条目关联的来源应用（第七十八轮）

- 实时条目的来源应用从原生实体关系读取；关系为空时保持为空，不退回旧缓存。恢复来源标识、图片来源名称及卡片图标/颜色复用该读取。
- 只读来源快照不写入归档，静态核对原23个归档字段集合保持。1179项源码/静态检查通过，有限清单162/163（99.39%）；未编译、运行、联网、提交或发布。

## 2026-10-31：直接粘贴保留权限弹窗前选中的实体（第七十七轮）

- 双击、回车及 Command-V 的直接粘贴路径持有已选实体，在权限弹窗返回后的恢复阶段读取内容；保留目标应用、权限设置及焦点交付顺序。
- 1164 项源码/静态检查通过，未编译或运行应用。完整实时内容读取链仍未迁移完，有限进度162/163（99.39%）；本轮没有提交或发布。

## 2026-10-31：同步复制直接使用已解析选区（第七十六轮）

- 同步选区复制直接把已解析条目交给处理/写入，省去这条路径的ID→Store输入重建；保留ID调用兼容入口。处理、保存失败后的Undo/通知及收起时序保持。
- 1149项源码/静态检查通过；直接粘贴/其他ID入口及元数据投影仍未闭合，有限进度162/163（99.39%），未作性能测量。未编译、运行、联网或提交发布。

## 2026-10-31：P1 已应用选区实时读取（第七十五轮）

- 选区、编辑/打开等消费者按已应用的选中ID读取实时内容，拖拽按对应已应用位置读取，保留顺序和预览位置；只解析选中项。复制/粘贴选区入口已接，恢复写入仍需继续核对。
- 1137项源码/静态检查通过；整项仍未闭合，有限进度162/163（99.39%）。元数据成员及恢复writer的Store读取路径未迁移，不宣称性能改善。未编译、运行、联网或提交发布。

## 2026-10-31：P1 托管条目引用与可见卡片渲染（第七十四轮）

- FRC发布同批对象引用，卡片按需读取当前托管内容；待应用/已应用快照保留对应引用，避免渲染时混用新的数据源。普通、搜索卡片及焦点刷新已接入，旧数据无引用时保留本地适配。
- 1125项源码/静态检查通过。选区及复制等动作消费者仍需迁移，整项保持待修，有限进度162/163（99.39%）。未编译、运行、联网或提交发布，版本仍1.0.2。

## 2026-10-31：P1 集合内容读取差异复查（第七十三轮）

- 确认原集合按对象ID读取当前托管对象，Pasto正常列表与搜索仍通过Store.items快照找内容；新增一条待修复差异，应用源码未改。
- 有限差异清单已修162/163（99.39%），P1为93/94；本轮完成协议表、读取/错误分支及实际消费者静态绑定。前轮1112项结果保留，未重复运行全套，也未声称新差异已修。未编译、运行、联网或提交发布。

## 2026-10-31：P1 FRC 初始化 ID 查询与回退（第七十二轮）

- 按原版为共享 FRC 构造器补齐干净上下文的 ID-only 查询及数量、首尾校对；有待保存修改或核对不符时从 FRC 重建。ID 查询失败返回空候选，首次 performFetch 失败仍按原合同处理。
- 1112项源码/静态检查通过，新增并修复一条有限差异，累计162/162；未执行数据库或性能回归，完整父合同及两处未知继续保留。未编译、运行应用、联网或提交发布，版本仍1.0.2。

## 2026-10-31：P1 普通列表 provider 证据核对（第七十一轮）

- 绑定原 ItemRepositoryReading 的实际协议表、真实列表请求和 FRC 构造路径；区分集合工厂与 Core Data 上下文 getter。现有实现可复用，本轮不改应用源码。
- 47项定向源码/静态检查通过（新增11项）；有限差异清单仍161/161，完整生命周期及两处未知继续核对。未编译、运行、联网或提交发布，版本仍1.0.2。

## 2026-10-31：P1 普通列表数据源与顺序列（第七十轮）

- 历史和分组接长期FRC；分组成员按实际list关系和displayOrderInPinboard排序。新增独立顺序列、旧数据一次回填及旧模型候选；重排单独写字段，避免重编码未变载荷。旧额外分组成员和删除视图保留兼容适配。
- 1087项源码/静态检查通过，v14有限差异161/161；真实CoreData迁移/运行回调未验证，两个未知及完整父合同继续保留。未编译、运行数据库/应用、联网、提交或发布，版本仍1.0.2。

## 2026-10-31：P1 分组类型与历史回退（第六十九轮）

- 分组选择按原类型区分普通分组和历史；未知类型先记本地诊断，再惰性回退历史，保留旧数据nil类型的普通组兼容。
- 新确认并修复一条有限回退差异，清单扩为v13的160/160；1067项源码/静态检查通过，两个未知和完整父合同继续保留。未编译、运行数据库/应用、联网、提交或发布，版本仍1.0.2。

## 2026-10-31：P1 搜索结果接入 FRC（第六十八轮）

- 搜索面板接入长期FRC有序结果源，保留原首次抓取失败边界、差分回退、更新/刷新ID合并和批次发布顺序；取消/替换结果正确保留或释放旧订阅。
- 1054项源码/静态检查通过；已确认的有限差异清单159/159已修，但两个未知与完整父合同仍未闭合，不能视为全量迁移完成。未编译、运行数据库/应用、联网、提交或发布，版本仍1.0.2。

## 2026-10-31：P1 主列表与读取上下文分离（第六十七轮）

- 保持主列表/写入上下文稳定，将快照、索引和历史读取放在同协调器私队列；避免读取reset使列表对象失效，批前/投影后重置私有读取缓存。
- 主上下文按原策略合并变更，本地跨进程历史通过独立内存游标合并；保存顺序及索引错误返回保持。1038项源码/静态检查通过，FRC实际接入尚待处理，有限进度158/159（99.37%）不变。未编译、运行数据库/应用、联网、提交或发布，版本仍1.0.2。

## 2026-10-31：P1 Stack 类别图标资源与接线（第六十六轮）

- Stack 改按托管内容类型选择原四种类别图标；独立43KB资源包保留原图标/必需图集字节，替换来源应用图标和通用符号。资源来源及非MIT范围已写入NOTICE。
- 1023项源码/静态检查通过；有限清单158/159（99.37%），P1为89/90（98.89%）。未验证原生资源加载或视觉，不编译、运行框架/应用、联网、提交或发布，版本1.0.2不变。

## 2026-10-31：P1 分组属性观察与可见卡片刷新（第六十五轮）

- 接通所选列表托管属性的通知、语义去重及可见卡片强制重载；纯属性变更不再触发全局搜索/选区数据尾。渲染按稳定对象ID重取属性，兼容现有快照读取reset。
- 1007项源码/静态检查通过；有限清单157/159（98.74%），P1为88/90（97.78%）。不编译、运行框架或应用、联网、提交及发布，版本1.0.2不变。

## 2026-10-31：P1 索引写入服务持有边界（第六十四轮）

- 分离界面持有的索引服务与后台索引任务；四条写入路径在弱服务消失时正常跳过，保留 SDK 错误传播、分批、重试及进度保存顺序。
- 991项源码/静态检查通过；有限清单155/159（97.48%），P1为86/90（95.56%）。不编译、运行框架或应用、联网、提交及发布，版本1.0.2不变。

## 2026-10-31：P1 专用 Item 类型与查询工厂（第六十三轮）

- Item 读取与计数接入实际专用托管类型、类默认排序/谓词和batch20工厂；保留物理实体名与字段，7个旧模型候选显式使用原通用类描述。
- 979项源码/静态检查通过；有限清单154/159（96.86%），P1为85/90（94.44%）。不编译、运行数据库、联网、提交或发布，版本1.0.2不变。

## 2026-10-31：P1 索引委托完成顺序（第六十二轮）

- SDK完成回调移到操作owner的helper返回之后；缺owner仍回调，队列只恢复等待中的continuation，既有重建/定向ID/错误与OCR逻辑保持。
- 967项源码/静态检查通过；有限清单151/159（94.97%），P1为82/90（91.11%）。不编译、运行、联网、提交或发布，版本1.0.2不变。

## 2026-10-31：P1 本地候选源接入搜索服务（第六十一轮）

- 实际索引服务持有可选context-backed候选源，筛选弹层读取服务聚合结果；每类源独立重读与处理错误，缺源不生成固定类型，日期始终保留并按原版向零取整。
- 957项源码/静态检查通过；有限清单149/159（93.71%），P1为80/90（88.89%）。不编译、运行、联网、提交或发布，版本1.0.2不变。

## 2026-10-31：P1 筛选候选异步发布（第六十轮）

- 筛选弹层模型初始候选为空，MainActor任务延迟读取本地来源并发布到同一可观察模型；保留候选顺序、折叠、错误兜底及现有交互。
- 945项源码/静态检查通过；有限清单147/159（92.45%），P1为78/90（86.67%）。不编译、运行、联网、提交或发布，版本1.0.2不变。

## 2026-10-31：P1 强制重选分组（第五十九轮）

- 列表标识以真实Optional状态发送，同组强制重选先nil再目标；nil被消费者忽略，不误切换到历史。成功解析复用已有选择和collection更新。
- 937项源码/静态检查通过；有限清单145/159（91.19%），P1为76/90（84.44%）。不编译、运行、联网、提交或发布，版本1.0.2不变。

## 2026-10-31：P1 本地分组菜单与计数（第五十八轮）

- 菜单与删除确认各自读取托管历史/分组实际计数，迁入原版空数据与错误分支；对齐本地菜单动作顺序，保留命名颜色点、面板内分组确认和拖动排序。
- 927项源码/静态检查通过；有限清单144/159（90.57%），P1为75/90（83.33%）。未编译、运行、联网、提交或发布，版本1.0.2不变。

## 2026-10-31：P1 分组创建与关系类型（第五十七轮）

- 新分组先在同一托管事务中插入与获取永久ID，再编码属性；永久ID错误按原版忽略后继续，属性错误仍传播。公开owner getter及其消费者严格判断普通组类型。
- 旧nil类型在兼容写入/发布时规范为2；真实0/1保持非组，防止大整数截断为2。915项源码/静态检查通过，有限清单143/159（89.94%），P1为74/90（82.22%）。
- 未执行数据库/原生框架、编译、运行、联网、提交或发布，版本1.0.2不变。

## 2026-10-31：P1 索引监听句柄替换（第五十六轮）

- 索引初始化按原版直接创建并替换监听任务，移除额外active/旧句柄nil条件；停止路径原有取消流程保留。
- 复核已有索引不可用处理，确认原版同样抛错并清活动状态，复用已有实现。899项源码/静态检查通过，有限清单140/159（88.05%），P1为71/90（78.89%）。
- 未编译、运行、联网、提交或发布，版本1.0.2不变。

## 2026-10-31：P1 原始搜索标识符往返（第五十五轮）

- 搜索、SDK写入、删除及系统定向重建改为保留原始字符串ID，移除额外私有前缀门和store过滤，查询结果保留顺序/重复值。
- 旧索引格式通过一次性兼容marker重建；仅SDK清理成功后标记，用户剪贴板历史和分组不变。888项源码/静态检查通过，有限清单138/158（87.34%），P1为69/89（77.53%）。
- 未实际运行迁移、编译、运行、联网、提交或发布，版本1.0.2不变。

## 2026-10-31：P1 全量索引失败收尾（第五十四轮）

- SDK批次重试失败后保留已保存进度和索引活动状态，不再误触发初始化失败与外层重置重试。区分CancellationError类型与实际任务取消，按原分支完成收尾和Bool日志消费。
- 870项源码/静态检查通过，有限清单135/158（85.44%），P1为66/89（74.16%）。完整fetch/save错误与observer/SDK所有权仍需核对。
- 未编译、运行、联网、提交或发布，版本1.0.2不变。

## 2026-10-31：P1 全量索引批次重试（第五十三轮）

- 按原全量快照实际descriptor补上逐批SDK写入重试；保持同批记录和OCR入队不重复，SDK成功后才推进计数、游标及持久状态。
- 859项源码/静态检查通过，有限清单134/157（85.35%），P1为65/88（73.86%）。完整快照错误收尾仍需核对。
- 未编译、运行、联网、提交或发布，应用版本1.0.2不变。

## 2026-10-31：P1 OCR 搜索索引与停止等待（第五十二轮）

- 图片索引接入延迟OCR队列，按原版顺序重新取数、识别、投影并更新搜索索引，不改剪贴板原内容。取消及空结果/错误分支保留原处理方式。
- 重置前取消并等待OCR，保留未处理队列；851项源码/静态检查通过。当前有限清单133/156（85.26%），P1为64/87（73.56%）。
- 未编译、运行、联网、提交或发布，应用版本1.0.2不变。

## 2026-10-31：P1 全量重置重试与清理顺序（第五十一轮）

- 全量请求以整个 reset 操作为单位接入原瞬态重试；普通初始化和定向请求保持各自边界。清理成功后才激活初始化，启动前清理与 nil-state 初始化清理分别保留。
- 初始化/SDK clear 抽为实际生产方法，错误仍传播到重试或记录/ack；OCR 停止等待尚未接入。833 项源码/静态检查通过，固定清单 126/152（82.89%），P1 57/83（68.67%）。
- 未编译、运行、等待、联网、提交或发布，版本 1.0.2 不变。

## 2026-10-31：P1 本地索引瞬态错误重试（第五十轮）

- 定向重建按原版对整个操作处理临时 Spotlight 错误：最多三次尝试，间隔 1 秒和 2 秒，普通错误与等待取消直接传播。全量重置的外层重试仍待接入。
- 新纳入并修复两条本地 helper 合同，有限清单扩至 152，累计 125/152（82.24%），P1 56/83（67.47%）；817 项源码/静态检查通过。
- 未实际执行等待/原生/编译/联网、提交或发布，版本 1.0.2 不变。

## 2026-10-31：P1 独立索引活动状态（第四十九轮）

- 用独立活动状态区分服务运行与队列任务；初始化成功保持活动、失败清除，定向写入错误不清活动。批次停止/取消正常退出并保留已成功进度。
- 区分真正初始化与定向请求：停止状态下的定向请求不触发全量索引，完整重置可及时停止原批次及取消变更监听；OCR 队列/等待仍待迁移。
- 800 项源码/静态检查通过；固定清单 123/150（82.00%），P1 54/81（66.67%）。未编译、运行、联网、提交或发布，版本 1.0.2 不变。

## 2026-10-31：P1 索引错误与监听顺序（第四十八轮）

- 索引错误记录后返回，不再自动请求全量重建；变更监听前移到初始索引前。指定 ID 先过滤空值、保留顺序和重复，任务取消在下一批正常退出。
- 原类 metadata 已证停止流程等待 OCR task，而非全量 worker；独立活动状态及完整 OCR 生命周期仍待迁移。
- 780 项源码/静态检查通过；固定清单 118/150（78.67%），P1 49/81（60.49%）。未编译、运行、联网、提交或发布，版本 1.0.2 不变。

## 2026-10-30：P1 系统索引重建入口（第四十七轮）

- 系统重建请求不再因尚无界面快照而提前回调完成，已有 store 会独立提供原生索引输入；查询及普通更新入口不变。
- 762 项源码/静态检查通过；关闭两条共享入口门差异，固定清单 115/150（76.67%），P1 46/81（56.79%）。SDK owner/回调生命周期仍待处理。
- 未编译、运行、联网、提交或发布，版本 1.0.2 不变。

## 2026-10-30：P1 索引断点续传（第四十六轮）

- 兼容的未完成状态继续使用已有索引，按保存时间游标查询后续记录，保留原计数及无效 ID 处理规则；空结果保留原状态，显式全量重置仍优先。
- 746 项源码/静态检查通过；关闭两条共享持久恢复策略差异，固定清单总进度 113/150（75.33%），P1 44/81（54.32%）。取消、错误恢复及完整生命周期继续待修。
- 未编译、运行、联网、提交或发布，版本 1.0.2 不变。

## 2026-10-30：P1 已完成索引状态恢复（第四十五轮）

- 原五字段JSON状态和独立来源ID接入真实索引启动；已完成、版本/来源有效的状态经原查询探测后可复用，probe错误按原分支保留，避免每次冷启动清空重建。显式reset继续覆盖恢复。
- 全量改用按时间降序的native ID字典读取，100输入ID分批live fetch及SDK写入，批次成功后保存计数/Date，完整pass完成后标记完成。中断游标续传和worker生命周期仍待处理。
- 731项源码/静态检查通过；仅关闭旧f00dc健康完成分支，总进度111/150（74.00%），P1 42/81（51.85%）。原SDK完整数组捕获已核，不添加猜测的空内容过滤。
- 未执行原生/defaults/数据库，未编译、联网、提交或发布，版本1.0.2不变。

## 2026-10-30：P1 索引恢复前置合同（第四十四轮）

- 历史token使用原固定应用级槽；重建清空实际named索引；按ID索引fetch失败记录并返回空结果，投影/错误后重置context，nil-ID与非fetch错误保持传播。
- 索引初始化SDK工作前增加availability检查，worker生命周期仍partial，不计已修完成；原持久状态五字段、Config键与JSON编码证据已补齐，状态恢复实现继续待办。
- 714项源码/静态检查通过；总进度110/150（73.33%），P1 41/81（50.62%）。未执行原生/defaults/数据库，未编译、联网、提交或发布，版本1.0.2不变。

## 2026-10-30：P1 原生延迟索引记录（第四十三轮）

- 搜索记录改为携带内容和图片的延迟读取闭包；实际SDK写入用原生元数据，求值时按对象ID在独立私有context读取最新ItemData。
- 正常多项文本完整空格连接；文件路径及链接预览名按原分支投影，设备可空、分组为单个实际owner；类型名保留原大小写。5,000字符限制移到SDK序列化。
- 图片content按原版置空并保留独立imageData读取，移除此前猜测的预先OCR混入；OCR识别源码未改。完整空内容/富文本预览回退和索引父生命周期继续待修。
- 692项源码/静态检查通过；总进度107/150（71.33%），P1 38/81（46.91%），不是全函数迁移完成率。未编译、运行应用、联网、提交或发布，版本1.0.2不变。

## 2026-10-30：P1 定向搜索索引更新标志（第四十二轮）

- 定向重建在每批实际SDK对象上设置isUpdate=true；普通快照路径显式保留false，不改变内容和队列。
- 670项源码/静态检查通过，关闭同一调用链5条旧有限差异；总进度99/150（66.00%），P1 30/81（37.04%）。
- 索引延迟读取及持久状态/owner生命周期继续待修；未编译、运行、联网、提交或发布，版本1.0.2不变。

## 2026-10-30：P1 应用与设备原生候选来源（第四十一轮）

- 补原生应用/设备关系，保留旧记录、内容和UUID；为旧模型提供显式迁移候选与一次性关系回填标记。
- 采集在时间戳前写来源，普通复制不重复查询/写来源；候选使用原生distinct名称/反向计数/正则与排序，错误向逐组建议消费者传播。
- 660项源码/静态检查通过；关闭6旧有限记录，总进度94/150（62.67%），P1 25/81（30.86%）。旧设备本地UUID与原硬件身份不同，数据库迁移/运行及完整原工厂未验收。
- 未编译、运行应用、安装、联网、提交或发布；版本1.0.2不变。

## 2026-10-30：P1 搜索回调顺序与原生分组候选（第四十轮）

- 输入正常化后先重绘再发布、最后清建议；撤销/重做恢复标志覆盖全部回调，避免再次记录恢复过程。
- 分组候选改用已有ListEntity原生字典查询，按类型、名称正则及名称排序取值；错误沿真实provider传播，不重建模型或另加值缓存。
- 641项源码/静态检查通过，关闭5旧有限记录；总进度88/150（58.67%），P1 19/81（23.46%）。完整模块、Task/数据库运行与原ABI未验收。
- 未编译、安装、运行应用、联网、提交或发布；版本1.0.2不变。

## 2026-10-30：P1 搜索控件与输入历史（第三十九轮）

- 搜索滚动器/文本控件按原raw2改用外部焦点环；筛选键盘监听每次请求均注册，不再额外去重。
- 输入历史Timer保留弱持有，排程后的MainActor任务强持有存活对象直至flush，避免第二次弱读取跳过。
- 614项源码/静态检查通过，关闭6条既有有限记录；总进度83/150（55.33%），P1 14/81（17.28%）。不代表原生交互运行验收或全部函数完成。
- 未编译、运行应用、安装、联网、提交或发布；版本1.0.2不变。

## 2026-10-30：P0 原生恢复序列交接（第三十八轮）

- 复制前准备并持有真实原生对象、顺序与事务，复制后使用同一序列恢复；不在写板后刷新/合并或重查选中对象。
- 保留倒序时间戳、容量清理、refresh、保存及失败后Undo/通知；普通更新保留原fallback。
- 578项源码与静态检查通过；已确认P0有限差异清单69/69（100%），总计77/150（51.33%）。转入P1检查，不代表所有原函数或运行行为验收通过。
- 未编译、安装、运行应用、联网、提交或发布；版本1.0.2不变。

## 2026-10-30：P0 采集许可与快捷键接口边界（第三十七轮）

- 采集许可仅检查当前策略，移除两次历史存储刷新；保留后台刷新及实际暂停到期保存。
- 原地址注册入口返回Void，Pasto状态提示改用独立适配接口，共用未变的注册副作用。
- 565项源码与静态检查通过；P0有限差异68/69（98.55%），总计76/150（50.67%）。尚余原生恢复序列交接；未编译运行、联网、提交或发布，版本不变。

## 2026-10-30：P0 原生键位边界与默认图片目录（第三十六轮）

- 布局属性沿原生CFData/Carbon调用路径处理，移除额外Swift nil返回；源对象存活范围、4字符容量和结果筛选保留。
- 生产图片准备改用系统临时目录/images，显式测试根仍可隔离注入；不执行目录写入或清理。
- 复查复用已实现的原生恢复/删除容量与refresh链，关闭3条共享链旧记录，没有重复重写。554项源码/静态检查通过，累计有限记录74/150（49.33%），P0 66/69（95.65%）。
- 原生异常结果/目录操作/CoreData实际运行未验证；未编译、安装、联网、提交或发布，版本仍1.0.2。

## 2026-10-30：P0 同事务原生采集顺序（第三十五轮）

- 原生数据替换完成后再生成/写入本地预览，随后采样来源、写原生时间戳并保存；真实采集摘要计算也移到事务内，普通值导入适配保留。
- 以同一repo实际目标ID避免通用保存二次替换数据，并跳过已写入的相同标识/摘要/时间戳；Schema和迁移目标结构不变。
- 540项源码/静态检查通过；累计有限差异69/150（46.00%），P0 61/69（88.41%）。完整上下文/实体序列、重复metadata存储与实际运行仍待验证。
- 未编译、运行、迁移用户数据、联网、提交或发布，版本仍1.0.2。

## 2026-10-30：P0 原生数据实体与迁移接线（第三十四轮）

- 新增ItemDataEntity及与本地Item的真实关系，复制内容更新可删除旧数据并创建替代实体；重复采集同内容也执行替换，普通时间戳恢复继续避免内容重写。
- 增加五种旧模型识别和必需关系迁移policy，读取原生raw数据和预览；保留旧归档字节、图像预览元数据、内容和标识，不实际运行迁移。
- 528项源码/静态检查通过；完整预览/source/Date顺序尚未对齐，因此本轮不增加已完成记录，仍68/150（45.33%）、P0 60/69（86.96%）。
- 未编译、运行、联网、安装、提交或发布，版本仍1.0.2。

## 2026-10-30：P0 剪贴板归档身份兼容（第三十三轮）

- 对应项类使用原版序列化兼容运行时名称，保留已有归档入口、字段与MD5算法；解码继续兼容旧Pasto类名，不修改显示品牌和Codable键。
- 静态核对原类及本机Foundation归档类名写入链，516项源码/静态检查通过。未编译、执行归档或验证最终MD5字节。
- 当前有限差异修复68/150（45.33%），P0 60/69（86.96%）；共享根因覆盖2记录，不代表2个独立功能或全函数完成。未联网、提交或发布，版本仍1.0.2。

## 2026-10-30：P0 采集匹配已保存的内容摘要（第三十二轮）

- 真实采集按原版匹配策略用新内容摘要对比候选已保存摘要；无摘要时不回退到内容匹配，不再重新计算旧记录摘要。
- 保留手工导入及CreateItem兼容行为、命中记录ID/标题/创建设备。候选实体fetch与归档字节身份仍待闭合。
- 508项源码/静态检查通过；当前有限差异修复66/150（44.00%），P0 58/69（84.06%）。未编译、运行、联网、提交或发布，版本仍1.0.2。

## 2026-10-30：P0 历史恢复的原生写入顺序（第三十一轮）

- 在原生事务内倒序恢复记录，每次取时间后立即更新对应实体，再清理历史、refresh 和保存；避免保存时重复写相同时间戳。
- 保留重复输入顺序、未保存值记录及旧显示日期兼容；缺失或删除记录在原生改动前报错。完整实体身份/克隆及生命周期仍待迁移。
- 502项源码/静态检查通过；当前有限差异修复65/150（43.33%），P0 57/69（82.61%）。不代表运行验收或全部函数完成。
- 未编译、运行、联网、提交或发布，版本保持1.0.2；继续先修P0，再检查P1，最后修P1。

## 2026-10-30：P0 面板显示/关闭参数与回调持有（第三十轮）

- 显示时按当前内容高度设置窗口且display=false，恢复原frame写入顺序；显示/关闭复用原动画包装和相应时长、曲线。
- 完成回调按原代码强持有控制器及窗口/内容，保留代次检查、通知、焦点交还和清理顺序。
- 492项源码/静态检查通过；有限差异累计64/150（42.67%），P0 56/69（81.16%），完整原子类/DI及运行表现仍未验证。
- 未编译、运行、联网、提交或发布，版本保持1.0.2；下一批继续P0数据与删除安全。

## 2026-10-30：P0 首次面板创建与订阅时点（第二十九轮）

- 延迟创建native panel与NSWindowController，完成配置后才安装可见状态订阅；普通状态、外观与目标查询不再提前创建隐藏窗口。
- 原父类经真实dyld绑定确认，显示与关闭走NSWindowController父调用；窗口和订阅在重开时复用。
- 480项源码/静态检查通过，有限差异累计62/150（41.33%），P0 54/69（78.26%）；完整UIState/DI及原子类仍待证。
- 未编译、运行、联网、提交或发布，版本保持1.0.2；继续先修P0，再检查P1，最后修P1。

## 2026-10-30：P0 面板可见状态与 Stack 快捷键（第二十八轮）

- 显示/关闭动画完成后按原顺序发布可见状态；真实订阅在已显示时停用全局Stack快捷键，关闭完成后恢复。
- 元数据确认该字段为Stack快捷键，保持普通面板toggle使用native visible/closing；录制与禁用参数等既有策略保留。
- 468项源码/静态检查通过；修复1条旧差异并新增/修复1条消费者差异，累计61/150（40.67%），P0 53/69（76.81%）。
- 原lazy首显安装与当前startup订阅等父合同仍待续；未编译、运行、联网、提交或发布，版本保持1.0.2。

## 2026-10-30：P0 选区滚动与完成回调使用已应用数据（第二十七轮）

- 显式reveal不再同步更新/排空未来快照；完成后按请求索引读取当前applied项和visible cell。
- 保留当前布局与即时/异步回调分支，不猜改缺少独立生产入口的外部selection适配；完整反馈与preview生命周期仍待证。
- 458项源码/静态检查通过；新增1条有限差异、扩充1条既有修复，累计59/149（39.60%），P0 51/68（75.00%）。
- 下一批继续P0面板生命周期，P1检查及修复仍排队。未编译、运行、联网、提交或发布，版本保持1.0.2。

## 2026-10-30：P0 拖拽内容与预览使用同一已应用快照（第二十六轮）

- 拖拽启动不再以future projection覆盖原生items或提前重新铺卡片；按有序选区解析已应用数据及预览索引。
- 保留原3pt阈值、数值选区门、modifier与现有writer/formation路径；缺项、重入及完整provider合同仍待续。
- 448项源码/静态检查通过；新增1条有限差异后累计58/148（39.19%），P0 50/67（74.63%），P1历史依赖8/81（9.88%）。
- 继续先修P0，再检查P1，最后修P1；未编译、运行、联网、提交或发布，版本保持1.0.2。

## 2026-10-30：P0 鼠标输入使用已应用卡片数据（第二十五轮）

- 修复单击、双击、长按和右键预选回读尚未应用的新列表；双击按屏幕上命中的索引读取applied数据后交现有粘贴入口。
- 保留长按捕获数值索引、右键多选保持、双击不触发reveal及未挂载兼容入口；完整drag/reveal/provider合同仍待续。
- 440项源码/静态检查通过；分母加入2条新发现有限差异，累计57/147（38.78%），P0 49/66（74.24%），P1依赖8/81（9.88%）。
- 执行顺序明确为先修复P0、再检查P1、最后修复P1。未编译、运行、联网、提交或发布，版本保持1.0.2。

## 2026-10-30：P0 集合来源安装与首快照刷新（第二十四轮）

- 将真实查询交付、显式分组切换和失效分组回退接到同state的集合来源替换，清旧pending数据并重置首快照；新首个accepted快照按原full规则更新。
- 普通数据/选区重画复用增量链；源替换本身不清邻项、不改选区或焦点。保留原模型/完整取消和重入等未闭合边界。
- 430项源码/静态检查通过，有限修复55/145（37.93%），P0 47/64（73.44%），P1依赖8/81（9.88%）。
- 未编译、运行、联网、提交或发布，版本保持1.0.2。

## 2026-10-30：P0 增量选区在快照应用后交付（第二十三轮）

- 活跃面板的数据/查询投影不再提前补选首项；native应用新items和布局后按增量规则保留有序幸存选区，空选区保持为空，最后项作为端点。
- 失效分组与删除确认清理保留，未挂载及显式切换分组的既有初选行为保留；完整move/模型替换与鼠标入口仍待续。
- 420项源码/静态检查通过；扩充已计函数有限域不重复计数，累计54/145（37.24%）。补证真正tuple Map为7eac0的search??list，不据子审错误Map身份改实现。
- 未编译、运行、联网、提交或发布，版本保持1.0.2。

## 2026-10-30：P0 全量刷新选择与滚动策略（第二十二轮）

- 对照原22be98去掉排队选区相等门：全量刷新按当前集合重置空/首项，再归零滚动；随后仍处理有效邻项请求。
- 删除仅用于旧保护的pending selection字段，保留真实owner/generation检查；普通增量与提前normalize仍待续，不声称整个applier已完整。
- 410项源码/静态检查通过；本轮扩充已计函数的修复域，不重复增加台账，累计54/145（37.24%）。未编译、运行、联网、提交或发布，版本保持1.0.2。

## 2026-10-30：P0 删除读取已应用卡片快照（第二十一轮）

- 删除目标、选中顺序和后续邻项统一从真实面板owner的appliedItems读取，不再用可能先行的新筛选投影过滤。
- 复用历史恢复的逆序时间、列表容量和保存前刷新，保留原实体/事务及逐对象写入顺序未闭合项，不重复计分。
- 401项源码/静态检查通过；有限修复54/145（37.24%），P0 46/64（71.88%），P1依赖8/81（9.88%）。未编译、运行、联网、提交或发布，版本1.0.2不变。

## 2026-10-30：P0 关闭态全局恢复通知（第二十轮）

- 恢复操作在Undo清理后发送原名DidRestore通知，关闭态统一使用object=nil的创建/恢复publisher，直接交付并统一取消。
- 保留既有音效subject兼容通道，不重复监听；计时器已与原scheduled NSTimer及取消链有限一致，继续复用。
- 393项源码/静态检查通过；有限修复53/145（36.55%），P0 45/64（70.31%），P1依赖8/81（9.88%）。完整DI/context/恢复父合同仍待证。
- 未编译、运行、联网、提交或发布，版本保持1.0.2；继续P0数据与删除安全。

## 2026-10-30：P0 搜索协调器与查询交付（第十九轮）

- 原生搜索栏直接持有field/coordinator，接嵌套动画、popover/window焦点门和关闭reset/额外query发布/resign顺序；移除旧SwiftUI焦点转接。
- 保留清空接口false参数，按原桥接mode1保留Undo；关闭mode0清历史。筛选mode0先更新内部query/history/editor，再公开查询及清建议。
- 模型订阅保留原非空过滤，非空先焦点/关闭判断再交mode1；重复query仍发实际subject，等值输入不重复写SwiftUI字段。
- 383项源码/静态检查通过；有限修复52/145（35.86%），P0 44/64（68.75%），P1依赖8/81（9.88%）。保留完整生命周期/建议/取消等未闭合合同，未编译、运行、联网、提交或发布，版本保持1.0.2。

## 2026-10-30：P0 原生标签折叠与展开滚动（第十八轮）

- 用同一NSStackView和持久原生cell替代两套SwiftUI内容切换；折叠逐项改约束及文字alpha，展开按原weak owner/strong selected异步滚动。
- ARM已证frame水平扩展17点、0.15秒easeOut动作；折叠滚零矩形，保留nil completion。菜单、颜色、重命名、移动、删除与兼容本地拖放仍接原业务方法。
- 标题非编辑态补菜单/拖动转发及alpha0命中门，编辑态保留文本处理。原wrapper/完整协调器仍待迁，未计父00e74c完成。
- 370项源码/静态检查通过；有限修复仍48/145（33.10%），P0 43/64（67.19%），P1依赖5/81（6.17%）。未编译、运行、联网、提交或发布，版本保持1.0.2。

## 2026-10-30：P0 搜索关闭约束与动画动作（第十七轮）

- 搜索头部接真实AppKit约束，复用原动画helper；timer/Esc先清query，再停用活动约束并执行easeOut动作，duration与completion均保留nil。
- 原active/collapsed/hidden/layout发生在动作块内，纠正旧完成回调误述；新建按钮隐藏目标、活动约束第四端点和priority已重新核对。
- 保留搜索框实例，关闭时清本地Undo和内容并释放焦点；保留现有分组菜单、颜色、重命名及拖放动作。TabBar原生逐cell/滚动和完整协调器继续待迁，不称父合同完成。
- 358项源码/静态检查通过，旧344项未改；有限修复48/145（33.10%），P0为43/64（67.19%），P1依赖5/81（6.17%）。未编译、运行、联网、提交或发布，版本保持1.0.2，官网等仅本地。

## 2026-10-30：P0 导航组合键与原分类器（第十六轮）

- 将2348a8的Control字母及箭头分类迁为真实接线组件，保持分类优先级和0/1相邻、2/3边界、4未处理的结果。
- 修复Control+Command+A被当作全选的分支；相邻选择保留Command回退与Shift覆盖，边界只按Shift扩展并保持不动画。
- 保留其他更早快捷键、applied集合输入和OSStatus本地扩展；不声称完整系统菜单、responder或输入法行为一致。
- 344项源码/静态检查通过，旧336项未改；本轮补已计父分支，不重复计分，仍46/145（31.72%）。未编译、运行、联网、提交或发布，版本保持1.0.2。

## 2026-10-30：P0 选区操作使用已显示快照（第十五轮）

- 全选、左右导航及首尾定位统一读取当前集合已应用的items，不使用尚在排队的新查询结果；全选端点和主选项均设为最后一项。
- Space预览和Return粘贴使用既有appliedSelectionItems按有序选择解析实体，保留原有空输入及预览时序处理。
- 原SelectAll范围、manager count返回与dataSource/applier来源经C及ARM静态数据绑定；不把零项策略或全部键位组合称为已完成。
- 保留被本地界面实际消费的快捷键OSStatus扩展，未添加无消费者兼容包装或修改注册行为。
- 336项源码/静态检查通过，旧326项未改；本轮补已计父合同分支，不重复加分，累计仍46/145（31.72%）。未编译、运行、联网、提交或发布，版本保持1.0.2。

## 2026-10-30：P0 事务错误与保存异常边界（第十四轮）

- 业务commit直接使用同步performAndWait，错误跳过保存并传播，不再经由读取适配的自动rollback；保留本次Transaction的完整生命周期。
- Objective-C异常桥只包围有changes时的save，操作callback保持直接调用；初始化、读取、revision和搜索的回滚适配不变。
- 原C、8段ARM范围及2个Sequence导入重新绑定；普通无CKShare的目标/来源走原数组直返，不误把共享克隆分支搬入离线历史。
- 326项源码/静态检查通过；累计46/145（31.72%），P0 41/64（64.06%）、P1依赖5/81（6.17%）。仍余99条差异及2未知入口，不代表完整原模型或产品完成。
- 未编译、运行、联网、提交或发布，版本保持1.0.2，官网、README和Actions继续仅保留本地。

## 2026-10-30：P0 可空历史时间戳与事务对象保留（第十三轮）

- 实际Item.timestamp支持nil；历史存在性读取以时间戳为准，移出历史写nil、恢复写Date，旧布尔字段仅保留兼容。
- 新增本地显示日期字段保留已移出历史的分组内容日期；四种旧模型明确保留旧字段定义，同一初始化事务内先回填显示日期再清理非历史时间戳，不改旧内容blob。
- 删除commit业务回调前的额外context.reset；现有错误rollback与原版错误后仅跳过save仍有差异，完整事务不计完成。
- 更正原恢复顺序与克隆条件的审查解释：先反转后遍历不构成顺序差异，克隆不覆盖所有输入。
- 318项源码/静态检查通过；本轮补父合同基础，不提前增加完整计数，仍45/145（31.03%）。未编译、运行、联网、提交或发布，版本保持1.0.2。

## 2026-10-30：P0 本地分组实体与历史刷新（第十二轮）

- 新增实际List/Metadata实体及Item.list逆关系；识别三种旧模型，在现有文件锁内迁移并填充关系，保留历史内容与额外旧分组成员关系。
- 首项读取使用原默认排序、limit1/offset0/batch20；历史容量从真实List.rawAttributes读取，区分nil/损坏属性与成功解码后缺省30，用户周默认值不变。
- 恢复/删除链在条件保存前重新查找并刷新真实历史List；空恢复提前返回，历史删除空序列仍刷新，分组删除不刷新。
- 305项源码/静态检查通过；累计45/145（31.03%），P0 40/64（62.50%）、P1依赖5/81（6.17%）。仍余100条差异及2未知入口；原父事务/Sequence/可选timestamp与真实存储迁移继续待核。
- 未编译、运行、联网、提交或发布；版本保持1.0.2，官网、README和Actions下载链接修复仍仅保留本地。

## 2026-10-30：P0 编辑快捷键与系统写作工具（第十一轮）

- Command+E从已显示快照解析有序选区，整批筛选可编辑类型；空结果提示，否则按顺序打开独立编辑窗口。
- 复用已有内容编辑器并接真实registry/关闭回调；同步完成窗口呈现和级联定位后，仅文本项请求首响应者，其他类型保留原空焦点实现。
- Command+Shift+E先检查能力并筛文本，再打开编辑会话；ContinuousClock等待500毫秒，成功和取消/错误分支均继续发送nil target/sender的系统WritingTools动作。
- 新增显式窗口Transition和WritingTools两个实际接入组件，未声称泛型Router、编辑标题按钮或完整系统行为迁移完成。
- 285项源码/静态检查通过；本轮补已计父地址分支，不重复加分，累计仍42/145（28.97%）。未编译、运行、联网、提交或发布；版本保持1.0.2。

## 2026-10-30：P0 失焦与展开完成后的激活顺序（第十轮）

- 普通离线失焦回调同步检查sheet和全局modal后关闭，删除原先的排队及菜单、key window、预览窗口额外跳过条件；保留已有关闭重入保护。
- 将前台应用采样接到generation有效的panelDidShow完成回调，再调用NSApp.activate；正常展开不再提前激活，modal分支仍激活后返回。
- 原Handoff的一次性抑制及完整Published/协调器链继续排除或待证，不添加无消费者字段，不声称完整生命周期已验收。
- 261项源码/静态检查通过；累计42/145（28.97%），P0 37/64（57.81%）、P1依赖5/81（6.17%）。未编译、运行、联网、提交或发布；版本保持1.0.2，官网等仍仅留本地。

## 2026-10-30：P0 卡片内重命名（第九轮）

- 接入Command+R最后选中可见项；先单选和定位，再编辑实际卡片标题。空选择与不可见目标按原返回值处理，不弹出重命名窗口。
- 新增独立ItemCell标题字段：开始快照后排队聚焦；取消还原/abort后排队清焦点；提交先排队清焦点再回写指定itemID。旧预览标题组件不变。
- 补鼠标命中与活动标题Esc交付，保留配置数字快捷键例外；更新一条过期定位测试为排队应用后恢复焦点。
- 242项源码与静态数据检查通过；固定差异修复率仍40/145（27.59%），同父地址不重复计数。未编译、运行、联网、提交或发布。

## 2026-10-30：P0 打开选中内容与复制快照输入（第八轮）

- 补精确Command+O集合路由，按原预览类型和首个文件访问条件筛选；空候选提示，非空先停用应用再重解预览并打开。
- Command+C改从已显示快照解析有序选区，保留空选择提示和复制选项。
- 原固定history谓词、默认nil和七种卡片重命名槽已进一步闭合；实体关系/refresh和卡片内联编辑仍待接入。
- 本轮213项源码与二进制数据静态检查通过。固定差异修复率仍40/145（27.59%），同父地址分支不重复计数；未编译、运行、联网、提交或发布。

## 2026-10-30：P0 选区直接交付可见卡片（第七轮）

- 对齐228ee8→228f6c同步通知：有序选区及外部选区协调完成后，立即向当前弱owner匹配的可见cell写入isSelected；复用已有渲染缓存更新，不依赖后续快照或滚动，不强制布局或改变焦点。
- 更正搜索动画旧报告：00e74c在动画块内更新，completion为nil；同items仍可排pending，未将子审错误表述写入实现。
- 累计40/145（27.59%）有限差异修复，P0 35/64、P1依赖5/81；203项源码与ARM64静态检查通过。未编译、运行、联网、提交或发布，官网等修改仍仅保留本地。详见 `reports/replica/p0-p1-repair-round7.md`。

## 2026-10-30：P0 已应用快照与对象更新输入（第六轮）

- 连接当前context的Updated/Refreshed对象ID，经Store与UIState合并到待应用集合；最新items替换时保留changed-ID并集，相等差分跳过数据onUpdate，保留布局和显式focus。
- 数字快捷键读取已应用快照并重新读取首项，Command+V复用forceDirect服务及辅助功能权限处理；这些额外有限修复不重复计数。
- 累计39/145（26.90%）有限差异修复，P0 34/64、P1依赖5/81；197项源码与ARM64静态检查通过。未编译、运行、联网、提交或发布。官网、README与Actions修改按用户决定仅保留本地，应用版本不变。详见 `reports/replica/p0-p1-repair-round6.md`。

## 2026-10-30：P0 复制快捷键与预览引用（第五轮）

- 对齐普通Command+C与配置纯文本复制签名：预览引用非nil时延迟0.1秒，以强owner读取当前popover执行performClose并跳过复制；nil时立即复制，Space保持即时预览开关。
- 补预览onWillClose弱引用回调，关闭时清空owner字段，避免后续复制持续使用已关闭实例的nonnil状态。
- 累计38/145（26.21%）有限差异修复，P0 33/64、P1依赖5/81；185项源码与ARM64静态检查通过。另证原first-fetch为ListEntity及metadata.index升序，默认谓词/配置覆盖尚未闭合，未猜测实现。未编译、运行、联网、提交或发布，官网修改按用户选择仅留本地。详见 `reports/replica/p0-p1-repair-round5.md`。

## 2026-10-30：P0 事务边界与实例仓储（第四轮）

- 将业务修改闭包、增量实体写入与条件保存移入同一performAndWait；每次提交创建Transaction，显式交付给operation，实例内惰性缓存同context的ManagedRepository并连接实际写入，寿命覆盖整个perform。
- 新建Item先申请Core Data永久ID，成功后再写key、标识和内容；申请失败继续抛错并阻止保存与发布。保留初始化与旧数据兼容路径。
- 累计37/145（25.52%）有限差异修复，P0 32/64、P1依赖5/81；177项Python源码及ARM64数据静态检查通过。完整DI、repository witness、实体Sequence、Undo/保存失败状态及first-refresh条件仍待证，未编译、运行、联网、提交或发布。详见 `reports/replica/p0-p1-repair-round4.md`。

## 2026-10-30：同步官网与 README 的正式版下载

- 官网与中英文 README 下载更新到已发布的1.0.2 Universal DMG，保留Intel与Apple芯片共用一个安装包；移除过期的1.0.1待构建提示。
- Pages部署前从GitHub最新正式Release读取并校验唯一Universal DMG，同步下载按钮、版本文案和README下载区，再将这四个文件的生成更新保存到main；草稿、预发布、缺失或未完成附件不会作为正式下载。
- 发布工作流成功后显式触发Pages，兼容GITHUB_TOKEN创建Release不会自动触发后续工作流的限制；补充下载同步回归检查。
- 仓库About的官网字段设置为 https://yingyanzhitong.github.io/pasto/ 。不修改应用版本，不发布新安装包，不混入离线迁移代码。

## 2026-10-30：P0 快照排队与响应链（第三轮）

- 改为单槽main drain，在一轮交付内应用数据、布局、选区和弱owner邻项回调，修复连续快照可能丢失首次重置的问题。
- 补实际集合firstResponder门，非集合焦点只处理配置数字快捷键。延迟预览、changed-ID union及完整applier仍待对齐，本轮不计这些父函数已修。
- 累计35/145（24.14%）有限差异修复，P0 30/64、P1依赖5/81；162项源码/资源/ARM64静态检查通过，未编译、运行、联网、提交或发布。详见 `reports/replica/p0-p1-repair-round3.md`。

## 2026-10-30：P0 数据与删除源码修复（第二轮）

- 补齐有序删除、错误后的完成回调、执行时当前上下文和真实弱集合owner；记录String身份贯通采集、历史变更、查询及索引，保留旧记录与外部分组兼容，并接入已发布旧schema迁移。
- 补单次快照选区差异和17种快捷键本地化资源。连续快照排队、完整事务/Undo与归档身份仍待修复，不将局部修复计作全函数迁移。
- 累计P0 29/64、P1依赖5/81，合计34/145（23.45%）已证有限差异修复；150项Python源码、资源和ARM64数据静态检查通过，未编译、运行、联网、提交或发布。详见 `reports/replica/p0-p1-repair-round2.md`。

## 2026-10-30：恢复 P0 源码修复

- 按用户最新授权先修复P0，再处理P1，保留所有既有代码改动。修复恢复保存失败后的Undo/通知、空白重命名清标题、NSCoding归档键、焦点分支、图片目录/解码次序及属性错误继续、空选区复制提示、集合删除键响应链、来源延迟采样和删除后集合更新时的邻项选择。
- 18/64条P0有限差异已修复，P0/P1合计18/145（12.41%）；恢复unknown/无路径文件的checksum路由仅记部分修复，归档类身份/字节等价及完整持久层错误合同仍待证。未把局部修复升级为全函数迁移。
- 100项Python源码与原ARM64静态检查通过。7个生产文件相对本阶段备份有变化，另211个摘要一致；台账、版本和HEAD未变。未编译、构建、安装、运行应用、联网、提交或发布。详见 `reports/replica/p0-p1-repair-round1.md`。

## 2026-10-30：P0与P1合并复查

- 第二十八轮只读P0/P1固定654/656=99.70%不变，145差异、2unknown。搜索输入三文件43个显式f_地址=37 scope+6既有支持，7处SearchEditor消费字面及原片段/当前行摘要已核，无新业务或扩表；constructor/override不充地址数。已准备37a144恢复事务失败仍Undo/DidRestore的612字节补丁及说明，6项草案静态检查通过，git apply --check只检查未应用；原bfc708真实SDK绑定swift_errorRelease和汇合Undo链已重核。不改更早read/writer错误或当前rollback，不计功能已修。因AGENTS37/45-46当前只读，已异步请求是否切换P0→P1源码修复；未收到答复前不应用。沿用上轮386项通过记录并验证已绑定输入，未声称本轮重跑；生产218文件/台账/版本/HEAD不变，无编译运行联网提交。详见reports/replica/p0-p1-review-round28.md与p0-save-error-alignment-proposal.md。

- 第二十七轮只读P0/P1固定654/656=99.70%（500有限一致、145差异、9适配、2unknown），386项检查通过。383d90非plain image原BL383fe0→384824先处理images目录，38402c/3840e4→31b218再解码；current ordinaryRestoreRepresentations先decode后imageRestore.prepare/目录处理，确认有限阶段顺序差异。current确有ObjCExceptionBridge且reload有revision快路径，不称每次全量物化、不推相同fault复现或PNG内容不同。普通PNG隔离root适配、空表示、序列化失败回[]和28个plain位case有限合同保留。差异清单v3为145记录/132保守组，旧144记录保留，新阶段来源383d90自根，不与索引延迟仅凭词语并组。P0 266/266仅有限比较结论齐，非迁移完成；P1新增388/390，两个入口及全库存分类仍待证。生产218文件/台账/版本/HEAD不变，无编译运行联网提交。详见reports/replica/p0-p1-review-round27.md与p0-p1-difference-backlog-v3.md。

- 第二十六轮只读P0/P1固定653/656=99.54%不变（500有限一致、144差异、9适配、3未闭合），378项源码/静态检查通过。原31b218→2ffc68→31bc34→31b1bc真实stub c08760/selref f88de0=rawPasteboardItems已证；当前仅多项capture写原编码payload，单项orderedTypes/data回建，CloudGraph导出不是离线consumer，不用于闭合。History成功图片准备读旧timestamp、写板后37b620→37ade4→3614c0→361ec0与当前recordRestoredItems均更新时间；撤回子审漏事务closure造成的原不更新时间候选，未增canonical差异。payload子审image返回原实体说法继续按ARM尾跳纠正为返回数组。两个子合同不足以闭合383d90全类型/异常输入，仍unknown；P1两入口未变。生产218文件/台账/版本/HEAD不变，无编译运行联网提交。详见reports/replica/p0-p1-review-round26.md。

- 第二十五轮只读P0/P1批量复核traits文件10个范围外地址：6个独立值/回调合同有限一致，4个支持方法不计分母；另纳P0恢复383d90并保留unknown，scope v5为653/656=99.54%（500有限一致、144差异、9适配、3未闭合），370项检查通过。原649条保留，P0 265/266、P1新增388/390。ItemCollectionViewModel metadata方法槽fc2878→3b9490、analytics字段38→Injected<PasteAnalytics.Analytics>和witness+20调用已证，统计上报排除；40是context门，撤回旧回调receiver误述。213fe8为async续体flag存储，不能称普通Bool ABI；214704仅稳定owner无回调销毁重入域有限一致。383d90原输入非系统NSPasteboardItem，image分支ARM尾跳返回383df4数组，不是原实体；上游逐值映射仍待查。纠正子报告3614c0未纳范围的旧说法，它仍是既有差异。复制恢复P0优先，P1两入口排队；生产218文件/台账/版本/HEAD不变，无编译运行联网提交。详见reports/replica/p0-p1-review-round25.md。

- 第二十四轮只读P0/P1补核3个旧清单遗漏P1叶函数（3095bc属性检测、206b5c颜色hex、207648属性trait转换），scope v4为647/649=99.69%（494有限一致、144差异、9适配、2未闭合），360项源码/静态检查通过。原真实父BL/属性枚举selector/hex立即数与当前consumer已绑定，只核普通有限值域，不代表完整编辑/Stack迁移。682仅FUN语法候选，不是缺失业务数；纠正3614c0早已在scope并确认差异，368080/066570仅支持，3b9490日期/type投影消费模块待查（可能遥测但未证）暂不报缺失或扩分母。旧144差异/131组清单仍适用；生产218文件/台账/版本/HEAD不变，无编译运行联网提交。详见reports/replica/p0-p1-review-round24.md及scope-v4。

- 第二十三轮只读P0/P1：644/646=99.69%不变（491有限一致、144差异、9适配、2未闭合），350项源码/静态检查通过。两个nib与有限编码指针扫描均未补齐coder/Swift setter真实消费者；阴性不证明不可达，未采纳子报告一般fixup/间接引用推断，压缩的展示symbol不当字面源码。当前144差异按明确origin及已核别名整理为131保守组（P0 63条/58组，P1新增81条/73组），旧115条v1冻结保留，新增29记录；同关闭链两候选仅标关联不合并。634/538处原片段/当前字面引用和11/4处别名支持引用核验通过，不是完整父合同或运行回归。生产218文件/台账/版本/HEAD不变，无编译运行联网提交。详见reports/replica/p0-p1-review-round23.md与p0-p1-difference-backlog-v2.md。

- 第二十二轮固定646项重查3未闭合，644/646=99.69%（491有限一致、144差异记录、9适配、2未闭合），341项源码/静态检查通过。集合更新移除选中项时，原增量管线过滤kind1记录并保留空选区，当前默认回退首项；不泛称UI删除操作结果。纠正2f7d60全局来源为Swift空数组，mode0/1都清query，mode1跳过额外reset；清按钮原链保有旧query的undo，当前onClear(false)最终reset undo。query记录本身仍可改redo/pending/timer。原URL编辑setText别名真实consumer已证，Swift0f733c本身仍unknown，coder入口亦待证。不改生产/台账/版本/HEAD，不编译运行联网提交。


- 第二十一轮固定646项重查6未闭合，642/646=99.38%（491有限一致、142差异记录、9适配、4未闭合），329项源码/静态检查通过。ARM及真实SDK绑定解出删除/插入/移动/重载四集合；301新唯一ID前插且旧选中仍在的正常快照域，原>300重载选择首项，当前保留旧ID，223430/22be98共享同一差异来源。补ItemCollectionView metadata与DataSource count实际读applier新数组；Provider成功setup的正常source可用性有限一致，不证明候选值或完整生命周期。原NSTextView UIKit兼容类别已证但Swift setter生产调用仍unknown。不改生产/台账/版本/HEAD，不编译运行联网提交。


- 第二十轮固定646项、比较进度639/646=98.92%不变，314项Python源码/静态检查通过。原239候选集9个暂缓项归为8支持/1遥测排除，不增加迁移数；纠正04493c为coder失败初始化而非析构、370984仅Set.remove。新证搜索结果先经SnapshotApplier，首次或三组差分计数超过300才以nil请求全量reload，mutation先更新items；1b8a94为同步executor断言，真正异步在1b9214。剩7项继续待证，未改生产/台账/版本/HEAD，未编译运行联网提交。


- 第十九轮固定646项、复查11个旧未闭合地址，补5有限一致；当前639/646=98.92%（490有限一致、140差异记录、9用户适配），7未闭合，302项Python源码/静态检查通过。只读本机AppKit26.2/25C56缓存，以19个方法表、selector stub及libobjc导出trie证明usingTextLayoutManager入口动态到frame/textContainer override，coder仍unknown；补context-backed对象复用、canonical History消费及确为空候选的菜单清理窄域。P0当前265/265仅比较结论齐备，含未修差异，不是P0完整迁移。原capacity数值30单位未证，不断言条数。不改生产、台账、版本或HEAD，不编译运行联网提交发布。


- 第十八轮固定646项、复查12个未闭合地址，净增4有限结论；当前634/646=98.14%（485有限一致、140差异记录、9用户适配），12未闭合，292项Python源码/静态检查通过。原3724f0对多项纯文本用空格连接，当前索引只取首项，确认有效输入内容差异；原token固定偏好槽与当前按store身份分区策略不同。普通未软删除、最多一个有效组的清历史成功域及非空query成功零匹配结果补有限一致；不把当前SQLite timestamp与原timestamp物理字段说成相同。不改生产、台账、版本或HEAD，不编译运行联网提交发布。


- 第十七轮固定646项、复查12记录，净增5有限结论；当前630/646=97.52%（483有限一致、138差异记录、9用户适配），16未闭合，284项Python源码/静态检查通过。绑定搜索构造callback槽和规范化重绘/undo建议清理顺序差异，普通已规范化输入不误判；原v10模型纠正36fa2c的Item/key误述，37063c沿用已有MD5/UUID身份差异。2fc0ec真正copy witness保留延迟闭包，能力差异与371998同源；Stack正常短文本/URL/单文件补有限一致。P0软删除状态未映射仍保留unknown。不改生产、台账、版本或HEAD，不编译运行联网提交发布。


- 第十六轮固定646项、重审14条记录（含1条旧解释纠正），净增7个有限结论；当前625/646=96.75%（483有限一致、133差异记录、9用户适配），21未闭合。275项Python源码/静态检查通过。确认Stack类型图标与来源应用图标、完成索引的健康门与首次全重建策略不同；原040054激活分支实际请求恢复焦点，撤回旧“关闭搜索栏”解释。不把同步MainActor链臆测成跨await取消竞态。原bundle en/zh-Hans资源与同源Mach-O绑定，补首项预览、颜色打包与128px采样有限一致。本轮不改生产、台账、版本或HEAD，不编译运行联网提交发布。


- 第十五轮固定646项、复查31个未闭合地址，净增23个有限结论；当前618/646=95.67%（478有限一致、131差异记录、9用户适配），28未闭合。266项Python源码/静态检查通过。以metadata/ARM绑定pollTimer字段和paused返回，补录制器首值、搜索菜单/输入及本地history链；确认重命名父回调清空标题与textView焦点环模式差异。纠正2f7c14为undo/redo回调分发；清历史repository目标已定位但完整合同保留unknown。本轮未改生产、台账或HEAD，不编译运行、联网、提交或发布。

- 第十四轮补纳93项、重审5个旧项，新增57个有限结论；当前595/646=92.11%（457有限一致、129差异、9用户适配），51未闭合。239个边界候选均记录范围决策，9项暂缓；257项Python源码/静态检查通过。ARM撤回图标fallback与token归档错误传播误报，纠正本地RemoteChange误归联网；普通分组删除和有效列表上下文映射补有限结论，scroller焦点环模式差异保留。本轮未改生产、台账或HEAD，不编译运行、联网、提交或发布。

- 第十三轮补纳并比较64个本地地址，暂定分母扩至553，新增50项有限结论；当前538/553=97.29%（402有限一致、127差异、9用户适配），15未闭合。248项Python源码/静态检查通过；补删除许可返回、performFetch assertion和fetch错误恢复的ARM证据，撤回Published及相似架构的无证等价推断。239个剩余边界候选仍待分类，百分比不是迁移完成率；生产源码、台账和HEAD未改，不编译运行、联网或提交。

- 第十二轮进度仍488/489=99.80%，未增加已闭合函数。整理115条差异为109个保守分组，核实四条来源采样回调共享根因；全查1223处引用摘要，补齐两条旧描述性引用的真实焦点消费者。原函数入口表确认剩余setter的68字节范围，export/nlist负检索不当作不可达证明。238项Python源码/静态检查通过，生产源码、台账及HEAD未改；不编译运行、联网或提交。
- 第十一轮重审4项，新增3有限结论，总进度488/489=99.80%（365局部一致、115差异、8用户适配），1未闭合；P0当前243/243，P1新增245/246=99.59%。230项Python源码/静态检查通过。核实compactMap有效列表路由、两项偏好默认值与粘贴消费者；接通CoreDataSuggestionDataSource真实provider，确认父候选聚合沿用数据库/快照读取和fetch错误域差异。未接线setter继续保留，不用有界无引用冒充不可达。不改生产或台账，不编译运行、联网、提交或发布。
- 第十轮复查7项，新增3有限结论，总进度485/489=99.18%（363局部一致、114差异、8用户适配），4未闭合；P0当前243/243，P1新增242/246=98.37%。223项Python源码/静态检查通过。确认长期搜索模型复用和首次结果前空内容的窄合同；解开双层witness到原分组重排方法。未接线setter保留未知，Ghidra返回类型不代替ARM ABI证据。不改生产或台账，不编译运行、联网、提交或发布。
- 第九轮继续12项未闭合地址，新增5明确结论，总进度482/489=98.57%（360局部一致、114差异、8用户适配），7未闭合；P0当前243/243，P1新增239/246=97.15%。215项Python源码/静态检查通过。解析SearchableItemEntity字段与真实延迟content回调，当前提前物化文本；绑定2f7744公开状态/editor顺序及空历史菜单门控差异；补齐空结果nil经Map成空publisher的链，不将nil直连视图。不改生产或台账，不编译运行、联网、提交或发布。
- 第八轮继续16项未闭合地址，新增4明确结论，总进度477/489=97.55%（358局部一致、111差异、8用户适配），12未闭合；P0当前243/243均有有限结论（含差异，非迁移完成），P1新增234/246=95.12%。208项Python源码/静态检查通过。父入口miss传nil标识的ARM连接普通文本checksum与当前UUID差异；接通target worker descriptor及force更新标志；创建操作先后有差异，联网共享菜单排除且不推断外部回滚。不改生产或台账，不编译运行、联网、提交或发布。
- 第七轮继续32项未闭合地址，新增16明确有限结论，总进度473/489=96.73%（357局部一致、108差异、8用户适配），16未闭合；P0为242/243=99.59%，P1新增独立项231/246=93.90%。201项Python源码/静态检查通过。补闭包捕获/路由/清理证据并确认索引force、取消及持久恢复分支差异；ARM纠正provider缓存返回对象的误读，旧nil分组类型按2兼容，不将weak-owner边界冒称一致。不修改生产或台账，不编译运行、联网、提交或发布。
- 第六轮继续40项未闭合地址，新增8明确结论，总进度457/489=93.46%（345局部一致、104差异、8用户适配），32未闭合；P0为240/243=98.77%，P1新增独立项217/246=88.21%。194项Python源码/静态检查通过。新增清标题nil回写与搜索关闭显式动画差异；原恢复目标绑定history，原query跨await持有owner，排除无证据的零结果历史回退及失败后不回滚推断。不修改生产或台账，不编译运行、联网、提交或发布。
- 第五轮继续63个未闭合地址并纠正1旧结论，新增24明确结论、撤回1项至未闭合，净增23，总进度449/489=91.82%（339局部一致、102差异、8用户适配），40未闭合；P0为238/243=97.94%，P1新增独立项211/246=85.77%。186项Python源码/静态检查通过。ARM确证恢复保存失败原继续Undo/通知，纠正callback source字段别名误读；追清分组fetch目的数组/头插，空数字目标归免费门禁适配。不修改生产或台账，不编译运行、联网、提交或发布。
- 第四轮追踪此前全部100个未闭合地址，新增37项明确结论，总进度426/489=87.12%（330局部一致、89差异、7用户适配），63未闭合；P0为233/243=95.88%，P1新增独立项193/246=78.46%。178项Python源码/静态检查通过。以ARM寄存器流核实原缺省identifier来自校验和String、当前UUID；绑定来源仓库并消除原三项nil门槛疑点；撤回错误叶片/防抖误报，未接线setter继续待证。不修改生产或台账，不编译运行、联网、提交或发布。
- 第三轮重审89个未闭合地址，新增58项明确结论，总进度389/489=79.55%（313局部一致、69差异、7用户适配），100未闭合；P0为231/243=95.06%，P1新增独立项158/246=64.23%。169项Python源码/静态检查通过。确认索引更新标志、可选字段/闭包、fetch默认值与错误、domain/requested/ack边界差异；撤回未证实的分组反序及灰色误报。不修改生产或台账，不编译运行、联网、提交或发布。
- 第二轮重审105个地址并补齐全部55个待审记录，明确比较结论增至331/489=67.69%（273局部一致、51差异、7用户适配），158未闭合。P0为228/243=93.83%，P1新增独立项103/246=41.87%。159项Python源码/静态证据检查通过；确认分组owner类型过滤、重复monitor注册和异步owner持有差异，免费版省略原License门禁单列指定适配。未修改生产源码或迁移台账，不编译运行、联网或提交。
- 按用户最新范围将P1一并纳入只读复查，建立489个去重暂定地址清单；已有246项明确局部结论，进度50.31%，188未闭合、55待审。P0为226/243，P1新增独立项20/246，共享地址不重复计数。
- 146项Python源码/静态证据检查通过；核实Stack真实selector/实例化及反转接线，按原FRINTM/FRINTP指令撤回日期取整误报。原输入、父合同与编辑/迁移范围缺口保留，未修改应用功能、编译运行、联网或提交。

## 2026-10-30：仅 P0 复查（此前范围）

- 第三轮复查剩余 75 项：当前明确比较结论 216 / 243 = 88.89%（177 一致、38 差异、1 用户适配），27 未闭合。85 项 P0 Python 源码/静态证据检查通过；确认本地删除谓词、原 first-fetch/refresh、归档及 unknown 去重策略差异，纠正搜索上下文误判，保留未证明的实体输入/错误桥。生产源码、迁移台账和 HEAD 未改；不编译、运行、联网或提交。

- 第二轮补齐当前清单的 56 个待审地址，复核 4 个旧保存/异常桥叶子；明确比较结论增至 168 / 243 = 69.14%（145 一致、22 差异、1 用户适配），75 未闭合。76 项 P0 Python 源码/静态证据检查通过；原二进制核实 NSCoding data 键与图片清理错误跳过分支。只读复查，生产源码和迁移台账未改；不把清单记录覆盖率 100% 算作完成。

- 按用户最新范围停止继续迁移 P1/P2；仅复查五个 P0 模块。主智能体与三个 gpt-6-luna 子智能体并行只读核对，并抽查原片段、真实消费者和不变证据；本轮不修改应用功能或迁移台账。
- 建立可扩充的 P0 工作清单 v1：当前 243 个明确归属地址，117 项形成局部比较结论（104 一致、12 差异、1 用户适配），70 项未闭合、56 项待审。48.15% 仅为此暂定清单复查进度，原版全部 P0 分母仍待划分，不宣称 P0 完整迁移率，不再使用全产品 81,123 分母。
- 67 项 P0 Python 源码及证据检查通过；未编译、运行应用、联网、提交或推送。原片段按函数 header 提取校验，修正子智能体初稿将函数摘要与整个 C 文件比较的错误；未变化合同按全部输入摘要验证后复用。

## 开发中：离线源码迁移（历史范围）

- 第二十三轮解析原 work descriptor 至真实删除 SDK selector，确认删除服务有独立 100 条输入分批规则；历史删除和快照清理共用新服务，原始 String ID 保留顺序、重复及空值，SDK 提交前不再 UUID 过滤，仅成功批次更新自有内存 cache，错误停止后续批次并保留历史 token。215 项 Python 源码/静态来源/删除窗口投影检查通过，新增 17 条 partial；原任务链、weak owner/Bool 协议和完整状态仍待迁移。不编译、运行、联网、提交或推送。

- 第二十二轮将指定 ID 重建改为有序 String 输入数组，仅过滤空标识，按原输入区间每 100 条读取当前实体并等待 SDK；保留重复和非空未知 ID 的位置，空实体批仍进入下一输入区间，失败不继续，全部成功后提交自有内存并应答。全量/snapshot 保持独立策略，普通增量未冒用局部上限。209 项 Python 源码/来源/窗口投影检查通过；复核并重绑 16 条已有 partial，不增加完整标记，原 active/静默取消、isUpdate/OCR及actor队列仍待迁移。不编译、运行、联网或提交。

- 第二十一轮按原查询 provider 的取消/弱引用/交付链拆开查询 Task 与串行索引 worker；仅 query 节点变化替换 Task，旧任务取消保留结果，SDK 匹配在 nonisolated async 中进行，返回 MainActor 后再检查取消。索引应答和历史消费不再等待查询，也不由索引错误清空搜索结果。203 项 Python 源码/静态证据检查通过，新增 14 条 partial，未升级完整标记；原 actor、IndexingState、FRC/provider 和逐批 fetch 仍待迁移，不编译、运行、联网、提交或推送。

- 第二十轮依据原本地 Core Data 历史链开启历史/变更通知，保留删除标识，补事务读取、插入更新删除合并、初次追赶、观察终止清理及消费成功后推进安全归档 token；接串行 SDK 消费并阻止普通搜索旧快照重写增量索引，重建改读数据库当前记录。194 项 Python 源码/原证据/集合投影检查通过，新增 25 条 partial；自有模型、原 actor/查询任务分离、完整 IndexingState 和数据库升级兼容仍待核对。不编译、运行、联网、提交或推送。

- 第十九轮对照原 CDSearchIndexerDataSource，补第一持久存储 identifier 的只读提供者、生产搜索请求身份及两非空身份不同时的重建分支，nil 不抹掉旧身份，不再把保存 revision 当作来源身份。179 项 Python 源码/来源检查通过，新增 2 条 partial；持久索引状态、原 actor 协议和本地历史事件流仍待迁移，不编译、运行、联网或提交。

- 第十八轮绑定原 IndexingState 五字段、系统 26.4 前后 schema 5/6、游标恢复及索引健康探测；确认 Pasto 缺对应持久状态和数据源身份接口，返回 P0 持久层核对。本轮仅证据与依赖审阅，无生产 Swift 修改，不新增实现映射；173 项 Python 源码/来源检查通过，不等同功能回归，不编译、运行或提交。

- 第十七轮按原指定ID索引路径恢复100条分批，每批内才构造CSSearchableItem并await SDK完成，失败不继续、全请求成功才提交indexed和应答；全量/普通增量批次仍待证，未冒用局部上限。增强查询取消源码守卫，避免索引检查掩盖完成检查缺失。168项Python源码/静态证据检查通过，新增10条partial；原live fetch/OCR/active/IndexState及取消恢复仍待核对，不编译、运行或提交。

- 第十六轮沿原Spotlight委托和async工作指针区分全量与指定ID重建，指定项不再无条件清空整个domain，元数据未变仍按请求强制索引；本批ID/ack在await前快照，索引完成后即应答，错误也一次应答，不再等待后续搜索结束。159项Python源码/静态证据检查通过，新增34条partial；原IndexState、100条分批和actor/query任务分离仍待迁移，不编译、运行或提交。

- 第十五轮复核原网格导航和物理键分类，保留三列有效域已有方向算法；筛选弹层新增原生本地keyDown监听，Enter/Tab读取该次事件的修饰键，移除重复SwiftUI键处理，消失时移除监听。150项Python源码/静态证据检查通过，新增13条partial；泛用网格非法输入、原异步VM/实体生命周期仍待核对，不编译、运行或提交。

- 第十四轮对照筛选模型和真实provider：类型复用原六项顺序，分组候选统一按名称并过滤原rawType，旧归档nil保留兼容；筛选按完整节点增删，编辑器取消筛选前置重组。142项Python源码/静态证据检查通过，新增17条partial；异步DI/实体和键盘导航仍待核对，不编译、运行或提交。

- 第十三轮补Command+G定位到历史/所属分组、定位专用清搜索与pendingFocus生产链，按新列表恢复选中项和可选横向偏移，避免默认选项额外动画；134项Python源码/台账/原片段绑定检查通过，新增10条partial。原实体/applier/FRC边界继续待核对；不编译、运行或提交。

- 第十二轮依据原timestamp KVC、小串、Optional<Date>元数据和实际dyld witness，修复Spotlight索引日期由编辑时间改为可选历史时间；明确卡片定位回调才清query，保留普通tab及闭窗路由。127项Python源码/静态证据检查通过，新增1条partial；完整定位焦点/索引生命周期仍待迁移，不编译、查询、运行或提交。

- 第十一轮沿原双订阅链补RunLoop 120ms防抖与延迟后去重，索引和列表上下文分开投影，删除/拖拽/Esc跟随已生效列表；换query保留结果，取消不当普通错误，搜索按历史时间排序。117项Python源码/静态证据检查通过，新增5条partial；原对象/FRC/Task及索引日期边界仍待证，不编译、运行或提交。

- 第十轮按原搜索factory参数和迭代机器码补最多100个原始结果及发布前取消检查；直接复用查询归一化、谓词与输入Undo/Redo，严格校验后复用31条未变搜索合同。104项Python源码/台账检查通过，新增2条partial；完整索引生命周期/实体映射仍待核对，不编译、运行、提交或发布。

- 第九轮对照原面板/搜索取消链，修复有效搜索 Esc 直接收起面板，改为先清空搜索并归还面板响应者，空查询才关闭；复用现有动画代数保护和关闭清理，以原枚举元数据绑定 search/history/pinboard。89 项 Python 源码/台账检查通过，新增 2 条 partial；同步失焦/Published/响应链差异继续保留，不编译、运行或提交。

- 第八轮沿原创建/命中更新和 Stack 成功捕获通知链修复：重复内容保留原设备，真实采集在内容与来源更新后记录时间，生产 Stack 改为 DidCapture 驱动并取最新历史首项；空查询跳过内容/OCR 文本构建。77 项 Python 源码/台账检查通过，新增 6 条 partial 映射；原模型/归档与完整 Stack 生命周期仍待核对，不编译、运行或提交。

- 第七轮对照采集调度、许可、过滤、大小限制、通知和类型表，移除采集许可阶段两处额外保存，改为只读刷新并保留暂停到期保存。以可逆源码差异证明复用 38 个表示对象方法；67 项 Python 检查通过，完整创建/去重仓库及归档身份继续待核对。本轮不编译、运行、提交或推送。

- 第六轮复核事务保存和历史过期清理，直接复用已有规则；增加严格的未变化审阅校验，原文、合同和全部关联源码摘要一致时跳过重写，优先复用 70 条离线 P0 合同。58 项 Python 检查通过；原 applier 邻项消费等差异继续排队，应用代码无新改动，不编译或提交。

- 第五轮对照原删除链，补齐普通多选确认并修复空选区误删首条；确认捕获项目及列表作用域，取消无写入、失败原位显示，沿用用户指定的面板内操作。复用历史/分组/搜索三种删除规则，修正两条失效错误消费者引用。49 项源码/台账检查通过，新增 6 条 partial 映射；未编译、运行、提交或发布。

- 第四轮静态解析原 async descriptor，恢复复制成功后 MainActor Task 排队、deactivate、固定粘贴字符发送的链路，移除独立目标激活和限时轮询。41 项源码/台账检查通过，新增 4 条 partial 映射；多选删除确认差异进入下一批 P0，未编译、运行或提交。

- 第三轮补入通用 Character 发送入口，按原版允许空事件源并分别发送创建成功的按下/抬起事件，保留目标及剪贴板保护；批量复用复制事务方法体和表示处理代码。37 项源码/台账检查通过，未编译或发送按键，完整目标调度仍待核对。

- 第二轮将快捷键系统/菜单冲突错误改为由校验分支直接返回，服务不再重复包装；批量核对录制、监视、Carbon 注册与派发，30 项源码合同/台账工具测试通过。剩余待证边界保留，开始 P0 复制恢复链核对，仍不编译或提交。

- 按 P0/P1/P2 建立离线功能与模块核对目标。首轮修正快捷键事件读取顺序、系统冲突检查后的菜单惰性读取，以及菜单匹配的重复解析顺序；修复 8 个地址的 9 处旧源码引用，不增加完整迁移计数。25 项 Python 源码合同/台账工具测试通过；本阶段不编译、安装、提交或推送。

## 1.0.2 - 2026-10-29

- 对照 Paste 的分组删除条件，空分组直接删除，非空分组改为底部面板内确认；取消或 Esc 仅关闭确认，失败在原位提示并保留数据。保留历史和其他分组关联，清理仅属于被删分组的内容，移除“全部留在历史”的错误提示。隔离回归及本机取消操作验证通过，现有数据保留。

- 修复双击权限提示冻结、面板关闭后的输入焦点恢复、更多按钮边缘命中及搜索工具栏布局，补充分组颜色圆点和完整标签点击范围。
- 新建分组进入原位编辑并优先选择未用颜色，复用离屏卡片改善滚动，历史保留控件与缺省一周规则对齐。
- iCloud Drive 入口简化为通用页开关，保留既有目录兼容、默认关闭及用户数据保护；不宣称 CloudKit 或第二台 Mac 同步已通过。
- 继续通过 GitHub Actions 生成一个兼容 Intel 与 Apple 芯片的 Universal DMG。本次提交并触发发布，不等待构建结果；本机不重新编译。

## 1.0.1 - 2026-10-29

- 将复制保存改为 Core Data 增量事务，恢复保存、Undo 清理、恢复通知及收起顺序，兼容迁移旧 JSON 数据并保留备份。
- 合并可选 iCloud Drive 同步与 CloudKit 迁移代码。同步默认关闭，CloudKit 仍需自有 Apple 开发者签名及容器配置，真实跨设备场景未全面验收。
- 官网增加中英文、语言切换及彩色演示，README 提供中英两版；官网继续链接已发布的 1.0.0，构建状态与 1.0.1 下载见 GitHub Actions 和 Releases。
- 8 组本地定向验证通过，含 25 组核心测试、原生面板、分组迁移、隔离同步检查和合成性能测量；不代表全部原函数等价完成。
- 按用户要求提交并触发 GitHub Actions，不等待远端构建或发布结果。继续提供一个兼容 Intel 与 Apple 芯片的 Universal DMG。

## 文档更新 - 2026-10-29

- README 增加完整英文版，并在中英文首页顶部提供语言切换链接；两版保持功能对比、下载版本、构建命令与验证范围一致，不修改应用版本。

## 开发中

- 再次对齐右上角更多按钮：去掉为避开拖动层而增加的 2 点下移，恢复工具栏垂直居中；整个 44 点可见按钮区域优先接收事件，修复顶部拖动层及宿主透明留白造成的边缘漏点。圆周 64 点与原生面板回归通过，本机实际点击上下左右四个边缘均能展开菜单；已更新本机应用并保留数据与设置。

- 对照 Paste 搜索工具栏约束，移除右侧分组的固定偏移，搜索框居中并满足至少 400 点及工具栏四分之一宽度，分组从框尾后 8 点开始；恢复搜索态历史/颜色按钮的完整点击与选中底色，过多分组横向滚动并避开更多按钮。三种宽度与三种分组数量的九组布局、原生面板回归和本机搜索交互检查通过，已更新本机应用并保留数据与设置。

- 对照 Paste `ColorPickerCell` 的实际颜色指示，为分组“颜色”子菜单的八个颜色名称补充圆点图像，使用原八色提供器及非模板图像，悬停高亮时仍保留颜色。已构建、更新本机并实际检查菜单显示，保留分组、历史和设置。

- 修复用同一快捷键收起面板后输入光标丢失：对照 Paste 的 `onWillClose` 焦点交接，记住打开前应用，在关闭动画开始时恢复它；独立预览窗口存在时保留预览焦点。原生开关/重复关闭/预览分支回归通过，本机验证三次末尾续写和中间插入位置保留；已更新本机应用，历史、分组及设置保留。

- 修复双击时缺少辅助功能授权所触发的权限弹窗反复布局异常：按 Paste 证据调整玻璃窗口初始化顺序，消除全内容提示窗与标题栏安全区的尺寸反馈。新增真实模态循环和原生卡片双击回归；已更新本机应用，实际验证提示窗可操作、复制后收起和再次打开，保留现有数据与设置。当前系统仍检测为未授权，未将复制回退验证算作已授权跨应用直接粘贴验收。

- 右上角更多菜单改用原生按钮，扩大为 44×44 点矩形点击范围，保持图标水平位置并避开顶部拖动层，同步扩大悬停区域。新分组优先从原八色中随机选择未使用颜色，全部用尽后允许重复；显式指定颜色不变。原版已导出的创建链路为八色随机，本项去重为用户指定的行为调整。26 组核心及原生面板回归通过，已用 SDK 26.5 更新本机应用，保留历史、分组与设置。

- 对照 TabBarCell 补齐整块标签的悬停、按下、选中背景和边缘点击；修复 SwiftUI 宿主与原生标签宽度取整不一致，搜索与新建按钮采用已迁移的 32 点原生工具栏按钮，更多按钮增加完整悬停范围。
- “＋”直接创建未命名分组，按原版延迟 0.2 秒进入标签编辑并全选名称；创建期间保留当前分组内容，支持提交和取消，移除创建输入弹窗。
- 横向滚动复用离屏卡片；内容、尺寸、选择及外观未变时跳过重复设置 SwiftUI 根视图，保留原有滚轮轴转换与原生惯性滚动。复制仍采用先保存再通知和收起的既有 Core Data 链路，未缩短原版 0.2 秒动画。
- 保留历史改用原生 NSSlider，并迁移原版 1…5 的分段天/周/月/年/永久映射；删除按钮移到分隔线右下角。明确使用 macOS 26 SDK 构建以获得原生新设计，并为后续 Intel 与 Apple 芯片构建选择 Xcode 26.3；本轮不触发发布。

- iCloud 同步在“通用”中仅保留一个开关和简短状态；移除设置弹窗、文件夹选择与额外确认，首次开启自动使用 `iCloud Drive/Pasto`，兼容已有自定义目录配置。默认关闭，不自动上传用户历史。
- 新建偏好和旧归档缺省字段的历史保留时间改为一周（7 天）；已有明确保存的永久、月、年等设置继续保留，避免升级后意外清理历史。新增缺省、周边界及重开保留永久设置检查。

- 用户选择无需开发者年费的 iCloud Drive 文件同步作为主要入口：普通构建使用 iCloud Drive；CloudKit 迁移代码继续保留，通用页不再提供高级设置入口。
- 补齐开关自动建目录、重启恢复、双客户端合并、同名文件保护、云目录不可用与符号链接越界、旧目录兼容、取消排队任务和关闭状态持久化检查。
- 缓存未变化实体的原协议摘要，减少周期同步对图片、文件的重复编码；新增 payload 改动和冷启动一致性检查。
- 本轮后续同步改动尚未再次提交或发布；1.0.1 的已触发 Actions 对应提交 `5ac3695c`。

- 2026-10-29：按已核实的 Paste 复制事务顺序接入 Core Data / SQLite，增量保存选中记录的时间等变更；成功保存后清理 Undo、发出恢复通知，再显示复制反馈及收起面板，移除上一轮动画结束后的延迟保存与补存队列。
- 旧 `clipboard.json` 首次成功迁移后保留为备份；分组、来源、设置、原始内容及同步检查点在同一持锁事务中保存。同步文档与基线分开持久化，复制不重写未变附件，payload 编辑会使复用缓存失效。模型保持 Pasto 的 UUID 兼容，不冒称原版数据库格式或全函数等价。
- 增加迁移、增量持久化、真实 SQLite 保存失败回滚与恢复事件顺序测试，以及独立 Release 复制/关闭性能脚本；仍为本地源码改动，未更新安装包。

- 复核原版复制调用链与保存条件：确认 Core Data `performAndWait` / `hasChanges` / `save:` 在恢复通知及退出激活前执行；明确当前“关闭后保存全量 JSON”属于性能缓解，不是原版等价实现，补充 18 个原函数及二进制派发、selector 证据。

- 修复复制后底部面板收起前等待全量历史 JSON 保存的问题：先完成剪贴板写入并开始原 0.2 秒动画，关闭后保存恢复时间；快速重开及退出前补存，保留并发编辑和复制时间。约 72 MiB 合成历史的热态关闭中位数由约 426 ms 降到 203 ms，23 组核心及原生面板定向回归通过；未更新安装包。

- 按原版证据新增 CloudKit 同步迁移：private/shared CKSyncEngine、六类业务记录、CKAsset、系统字段、父子发送队列、冲突与恢复路径；本地仍为 JSON repository，未闭合的原函数不计完整迁移。
- 新增 CloudKit 定向隔离检查、真实合成数据探针及自有容器/描述文件签名校验；当前缺少有效 Apple 签名身份和自有容器配置，真实服务端与第二台 Mac 尚未验收。独立 iCloud Drive 的测试不计作 CloudKit 通过。
- 本轮 67 项 CloudKit 隔离合同、7 项签名配置检查和 22 组核心回归通过，设置与面板定向回归、Apple/Intel 编译通过；显式清空云字段可标记删除，未闭合的附件/图片冲突保留编辑并暂停。原函数证据及未完成项单独记录，不将上述检查冒计为完整函数迁移。
- 新增可选 iCloud Drive 同步：默认关闭，在设置中选择同一 iCloud Drive 文件夹后，合并多台 Mac 的历史与收藏分组；不连接 Paste 原厂云数据。
- 增加设备独立文档、离线冲突排序、永久删除标记、文件协调读写、缺失下载请求、损坏数据保护及本地偏好隔离；未改变现有数据目录或应用标识。
- 新增隔离同步回归与显式真实云目录探针。系统账户/上传状态和第二台物理 Mac 的云端传输验证单独记录，不以本地回读代替云端成功。
- 33 项隔离同步检查、22 组核心回归及面板定向回归通过，Apple 芯片和 Intel 目标均编译通过；合成同步文档已由 macOS File Provider 确认上传，尚未验证第二台物理 Mac 接收。
- 本项仍为本地源码改动，未发布安装包，也未自动开启用户同步。

## 官网视觉调整 - 2026-10-29

- 保留官网布局与深色下载按钮，为标题、链接、功能图标和演示卡片补充 Pasto 青色、浅绿、浅蓝与暖橙点缀，并调整模拟桌面背景的色彩。

- 更新官网真实面板演示图，补齐合成记录的来源应用图标及青、绿、蓝、黄、橙等实际颜色；保持网页布局与中性配色，未读取真实剪贴板或改动应用逻辑。

- 将语言入口调整为下载按钮右侧的轻量图标菜单，以分隔线区分；语言与“跟随系统”移入菜单，支持键盘、Escape、点击外部关闭及选择后恢复焦点，保留正文布局。

- 官网增加中英文 i18n：首次跟随系统首选语言，右上角提供语言切换并记忆选择，可恢复自动模式；页面文案、搜索结果、FAQ、元信息和无障碍标签一并翻译。
- 增加语言选择与存储失败、单复数、切换保留搜索状态的定向检查，接入 Pages 部署前检查；两种语言均验证手机、平板和桌面布局。
- 按用户要求只调整官网配色：采用中性灰白底色、深色下载按钮，原有渐变与插画改为低饱和灰色；真实图标和截图保持原色。
- 保留改版前的首屏、笔记本展示、漂浮标签、三列功能说明及各区块间距，继续提供多语言切换和跟随系统的深色配色。
- 保留现有下载版本、功能内容、搜索筛选及 FAQ。本次只调整官网源码，不修改应用版本。

## 官网更新 - 2026-10-28

- 新增 Pasto 宣传官网：参考 Paste 的简洁产品展示风格，提供 Mac 下载、真实面板示意、搜索筛选演示、功能对比、分组迁移与常见问题。
- 新增独立 GitHub Pages 工作流，仅部署官网静态资源；提供资源、链接及下载版本检查，不改变应用安装包发布规则。
- README 增加官网入口，并将功能对比精简为 12 项用户核心功能及 ✅ / ❌ 状态。

## 1.0.0 - 2026-10-28

- 发布免费、离线的 Pasto 1.0.0，仅提供一个 Universal DMG；主程序、Helper 和 MCP 均同时包含 arm64 与 x86_64，兼容 Apple 芯片和 Intel 芯片。
- 新增“从 Paste 迁移分组…”：只读导入本地分组与组内内容，保留名称、颜色、排列顺序和原始数据；支持空分组、WAL 与外部附件，重复迁移不覆盖已有编辑或设置。
- 修复分组标签的点击范围，图标、文字、间隙及留白统一响应；松开时在标签外不切换，保留双击标题重命名与编辑期间的操作隔离。
- 恢复原版授权提示的插图、280 点布局、原生内容包装层与玻璃背景容器，修复背景叠框、文案截断和辅助功能设置跳转。
- 合并已落盘的本地捕获、预览、搜索、快捷键和数据持久化迁移改进，修复重开后的分组顺序与回归测试链路。
- 本机 22 组核心回归、分组迁移隔离测试与面板定向回归通过；分组点击范围 22/22 个命中点通过。上述结果不代表全部原函数或所有跨应用粘贴场景已完成一比一验收。
- 发布流程保留 Intel 原生构建检查，再构建 Universal 应用并验证三项可执行文件的双架构、版本、签名、DMG 内容和上传回验；安装包仍采用临时签名，未经 Apple 公证。

## 0.8.0-dev.52 - 2026-10-27

- 剪贴板捕获的“是否新建”由持锁合并后的实际插入结果传递，避免并发重复内容被错误地通知为新建；保留现有公开 UUID 返回接口。
- 文件预览按原版恢复多文件图像视图的懒缓存与共享图像尺寸；选中卡片滚入视野时按原汇编恢复有限水平留白，动画及二维边界仍待迁移。
- 重新解析当前编译产物的系统转发跳板，并逐地址核对原始机器码、符号和链接绑定；只登记有完整证据的复用，不将静态编译视为功能验收。

## 0.8.0-dev.51 - 2026-10-26

- Release 改为分别提供 Apple Silicon（arm64）与 Intel（x86_64）两个独立 DMG，保留 Intel 原生构建门禁；每包检查三项可执行文件的精确架构、签名、版本及 Applications 快捷入口。
- 发布清单和 SHA-256 分别记录两包，草稿上传后下载回验再公开；发布说明顶部提供两种芯片下载入口，流程不上传源码压缩包，GitHub 自动生成的源码链接保留平台行为说明。
- 修正文件路径标签在 SwiftUI/AppKit 间反复更新约束导致的启动崩溃，使用独立容器和无副作用的尺寸测量；仅进行本次启动、快捷键与面板关闭问题的定向验证，不计为全量功能回归。

## 0.8.0-dev.50 - 2026-10-26

- Release 安装包统一为 Universal DMG，包含 Pasto.app 和 Applications 快捷入口；制作后挂载核验内容、双架构与签名，发布校验和及来源清单。
- 图标拆分为独立前景和标准背景，规范 1024px 画布、前景比例与透明边缘；系统 256px 渲染与原版外框均为 206px，重新生成全部 ICNS 表示并更新图标资源名。
- 更新 DMG 安装与发布说明；保持 Intel/Apple Silicon、macOS 14+ 和用户数据兼容范围。

## 0.8.0-dev.49 - 2026-10-26

- 增加 Intel（x86_64）与 Apple Silicon（arm64）的独立架构构建和 Universal 通用安装包，主程序、Helper 与 MCP 可执行文件均合并双架构后签名。
- GitHub Actions 增加 Intel 原生构建检查，通过后再构建和发布 Universal ZIP；发布清单记录两种架构，解压后复查版本、架构及签名。
- 更新支持范围和源码构建说明，系统要求仍为 macOS 14 及以上；本轮不运行应用、MCP 或全量功能回归。

## 0.8.0-dev.48 - 2026-10-26

- 使用标准 MIT 许可证正文，以便 GitHub 正确识别许可证；独立代码与原版研究材料的授权边界继续由 NOTICE.md 和 README 明确说明，未改变原始材料的权利范围。

## 0.8.0-dev.47 - 2026-10-26

- GitHub 仓库更名为 pasto，项目首页改为软件介绍、功能清单、界面示意、安装与贡献入口。
- 增加独立实现代码的 MIT 许可范围说明，保留原版研究材料及本地化资源的权利声明。
- 接入 GitHub Actions：版本号提交、版本标签或手动触发 macOS arm64 构建，验证签名后发布 Release ZIP 与 SHA-256。

## 0.8.0-dev.46 - 2026-10-26

- 删除更多菜单中的帮助和 Twitter 分享入口，移除多余分隔线。
- 自有 Swift 模块、类型、源码目录和构建产物统一为 Pasto；保留系统粘贴 API、原反编译证据及历史数据/权限兼容标识。
- 新增青绿色玻璃卡片 p 图标，接入 macOS 应用图标与安装包。
- build76 编译和严格签名通过；201项命名变换、182份原证据守卫核验，587条有限源码合同及912条SDK绑定复核，不增加完整迁移数。
- 两条旧差分通过记录保留为历史证据；新命名测试源码未重跑，当前状态降为静态迁移，完整总数仍为1499。未运行全量功能或MCP测试。
- 发布检查仅允许两项已知图标资产并保留凭据扫描，损坏图标、嵌入凭据和未登记二进制拒绝用例均通过；安装/打包/解压三份应用一致。

## 0.8.0-dev.45 - 2026-10-26

- 按用户授权进行实际GUI复现，确认旧授权记录显示开启但当前进程仍弹权限引导，刷新并重启后仍有发送/焦点问题。
- 直接粘贴请求在入口固定外部目标，隐藏后显式让出应用激活权并协作激活目标，避免授权弹窗或后续激活事件替换本次目标。
- 按原REA机器码恢复 annotated-session 事件通道及仅按下事件显式Command标记；保留物理键盘布局翻译、权限检查和有条件的原双击流程。
- 添加仅记录权限布尔、进程ID及阶段原因的本机诊断，不记录剪贴板内容。定向交互结果单独核验，不扩大为全量回归通过。
- 修复已安装应用音效资源Bundle定位，优先使用Contents/Resources，避免启动时访问开发构建目录；最终build73的184项输入前后摘要一致。
- 最新源码构建已安装并正常启动；权限运行检查通过，定向GUI仍未确认正确目标的光标插入，继续保留未通过状态。

## 0.8.0-dev.44 - 2026-10-26

- 按原版有限复制链修正关闭时机：卡片复制写入返回后显示既有反馈、退出激活态，并显式汇入现有面板关闭协调器，避免非激活面板漏掉失活通知。
- 为标准编辑菜单接入卡片 copy: 响应入口，保留文本编辑器自身的复制响应以及原版精确 ⌘C/纯文本修饰键规则。
- 双击/粘贴回调保留实际 Bool 结果，移除结果返回前的统一提前隐藏；恢复写入成功后按复制回退/直接粘贴路径收起，空选择或写入异常不由控制器预先关闭。
- 复核原双击 force=0 仍受直接粘贴配置及辅助功能权限控制；修正本机关闭的直接粘贴开关，保留原分支，不把双击硬改为无条件 force=1。
- 权限弹窗、失活、原付费门槛 Bool 与独立写入异常并非同一分支，继续列明有限边界；不将编译或启动算作一比一交互回归通过。

## 0.8.0-dev.43 - 2026-10-26

- 软件正式命名为 Pasto，在项目 AGENTS.md 固定用户可见品牌替换及技术兼容规则。
- 应用菜单、关于、窗口、Stack、快捷键说明、分享默认文字、归档名及新建内容来源统一为 Pasto；权限、诊断及暂停提示在展示层适配，保留原始本地化证据。
- 打包输出 Pasto.app / Pasto Helper.app，补开发版本到合法数字 Bundle 版本的转换；Helper 主应用定位随新包名更新，Bundle ID、存储目录和偏好键保持兼容。
- release build70通过，184输入前后摘要一致；打包签名验证通过，有限静态合同重审不增加完整函数数量，未运行功能/UI/MCP回归。

## 0.8.0-dev.42 - 2026-10-26

- 更多菜单中的关于、暂停、继续和退出统一显示当前软件名 Paste Replica；Twitter 编辑页默认文字同步更新。
- 仅修改五处品牌字符串，保留菜单动作、布局、玻璃及隐藏行为；编译与静态证据重新核验，完整函数覆盖数不增加。

## 0.8.0-dev.41 - 2026-10-26

- 按用户截图调整更多菜单的顺序、系统图标、分隔线与新文本/设置/退出快捷键，复用原有动作；帮助与 Twitter 编辑页仅在点击时打开。
- 去除面板固定纯色背景，macOS 26 使用公开 NSGlassEffectView；旧 SDK 通过 Objective-C 模块桥接，旧系统回退原生 behind-window 毛玻璃。
- 补齐可见期间的本地/全局外点和失活隐藏，搜索和列表中 Esc 一次隐藏；保护菜单、预览、子窗口及编辑模态，隐藏与析构时清理监听。
- 纳入已有卡片快捷键提示、真实焦点与选中背景灰度接线。release build68 通过，183 输入前后摘要一致；未运行产品、功能、UI 或 MCP 测试。
- 严格复核后将改变焦点优先级的一条原合同和失去当前二进制绑定的一条 SDK 转发降为部分实现；完整覆盖1499，部分304，不以界面修改增加函数完成数。

## 0.8.0-dev.40 - 2026-10-24

- Unknown紧凑卡片与完整预览分别接入独立原生视图，恢复公开SF图标、提示文字、原字体及各自布局，不混用两棵内容树。
- 17种语言资源仅追加两项原值；两个有限本地化访问器经完整原体、Foundation ABI、编译资源和实际UI调用核验后记静态迁移。
- 紧凑卡片复用现有Header与几何，以19点布局指南投影原提示锚点；实际快捷键指示功能、完整父对象及像素验收继续保留缺口。
- release编译build66通过，27.53秒，177输入前后摘要一致；39条旧源码证据集中复审，未运行产品、单元、功能、UI或MCP测试。

## 0.8.0-dev.39 - 2026-10-24

- 文本卡片改用原生渐隐底栏覆盖正文，恢复32点渐变、18点底色和紧凑类别隐藏计数；移除重复的通用文本摘要和Pin图标行。
- 背景与明暗外观直接复用已有文本元数据、纯文本判定及主色算法，真实供给文本框、底栏和Header动态颜色；不重写计数与格式处理。
- 有效本地拖入与落点目标分离，补30点边缘、15步长的横向滚动及完整间距的命中范围，继续复用现有排序。
- 最终release编译build65通过，14.29秒，174输入前后摘要一致；新增4条有限partial不增完整数，未运行产品、单元、功能、UI或MCP测试。

## 0.8.0-dev.38 - 2026-10-24

- 集中修正三条确证差异：紧凑文本改原生无限行文本框及尺寸类别顶部间距，列表补原竖向滚轮转横向逻辑和弹性配置。
- 监听器首次token为0时立即写回系统token，两计时器改弱代理以消除持有循环；析构先清delegate再停止并通知，原执行器等价仍保留缺口。
- 直接复用元数据、500字符样本、字体/颜色、格式处理和既有拖动核心链；原Footer、边缘自动滚动及动画不作无证改写。
- release编译build63通过，24.07秒，173输入前后摘要一致；44条旧源码证据复审，新增3条partial而非完整计数，未运行产品、单元、功能、UI或MCP测试。

## 0.8.0-dev.37 - 2026-10-24

- 按完整功能链集中复用既有实现，真实卡片列表改接原生输入与多项目拖拽；仅创建可见卡片，保留已有渲染、菜单、辅助功能和预览锚点。
- 接入0.45秒按压、严格3点拖动阈值、真实卡片局部去选择快照、有序二维格式写入及同源Pinboard重排；修正交叉审阅发现的访问级与修饰键采样问题。
- 旧剪贴板逻辑逐字保持，44条既有源码证据集中复审刷新；完整地址数不增加，新原生父仍保留partial。
- release编译build62通过，耗时23.39秒，172输入前后摘要一致；仅做静态对照，未运行产品、单元、功能、UI或MCP测试。

## 0.8.0-dev.36 - 2026-10-24

- 恢复来源标记和临时图片命名改为读取显式共享应用记录；缺记录沿原helper写空标记、使用Paste名称，不从旧快照字符串伪造实体。
- 仅修改一次关系查询与两个字段，独立静态反向还原确认时间戳、plain/OCR、格式处理与恢复副作用其余字节不变。
- 逐地址核定三条拖拽结束付费门槛与提示入口，排除总数变为9；完整实现数不增加，保留通用拖拽、窗口及依赖逻辑。
- 最终release编译build61通过，169输入前后摘要一致；36条既有源码证据刷新不计新增实现，未运行产品、单元、功能、UI或MCP测试。

## 0.8.0-dev.35 - 2026-10-24

- 链接卡片接入原生渐变背景与独立动态底栏底色；恢复42点图标圆角和紧凑尺寸偏移。
- 根据完整原ObjC继承与方法表复用已有层背景父类；主图绘制、标题/URL规则保持现实现，未猜加主图裁剪。
- 原渐变颜色常量逐位匹配；原native拖拽写入与session证据继续核对，未将未测默认行为冒充实测缺陷。
- 最终release编译build60通过，169输入前后摘要一致；只做静态校验，完整函数迁移计数未增加，未执行产品、单元、功能、UI或MCP测试。

## 0.8.0-dev.34 - 2026-10-24

- 链接卡片主图复用已有原生自适应绘制器，按真实尺寸类别使用0/0.7阈值；图片卡片默认0.8，独立预览保留既有布局。
- 来源Header复用已实现重采样函数，按原84/80/76/20尺寸绘制；只公开既有函数访问级，不新增重复实现。
- 集中核清按压与拖拽事件合同并保留完整原生委托缺口；不将未测试的SwiftUI默认行为冒充已确认错误。
- release编译build58通过，168输入前后摘要一致；完整迁移计数未增加，未运行产品、单元、功能、UI或MCP测试。

## 0.8.0-dev.33 - 2026-10-24

- 集中补齐Pinboard显式归属、原始属性、八色选择与卡片Header数据链；保留旧归档而不猜测唯一归属。
- 恢复新建随机八色、精确色码映射、系统版本provider、12点路径图标以及独立的应用图标隐藏条件。
- 静态交叉核对后保留无确证缺陷的合并策略；复用已有实现，新增SDK候选不计迁移进度。
- release编译build57通过，168输入前后摘要一致；未执行产品、单元、功能、UI或MCP测试，完整迁移计数未增加。

## 0.8.0-dev.32 - 2026-10-24

- 来源背景色改用原47项覆盖表和精确像素计数取色，保留原饱和度/亮度、读取顺序、同票顺序与浮点边界，不再使用实时应用图标的分桶近似。
- 采集、共享记录、归档与三方合并接通持久rawColor，图标和颜色成组更新；旧缺色只在后续显式写入补值，不在渲染时伪造历史值。
- Header读取持久色，恢复完整ARGB查表及无来源动态灰回退；原列表专属优先和图标隐藏仍留明确缺口，不从多板集合随机推断。
- 新增只读二进制/源码颜色常量校验：39真实重定位与8内联字符串均与47条源码常量一致。
- 最终release编译build56通过，165输入前后摘要一致；新增完整ARGB编码与原固有128目标图标取色的两条静态源码迁移证据，非运行验收。未执行产品、单元、功能、UI或MCP测试。

## 0.8.0-dev.31 - 2026-10-24

- 补齐来源应用图标共享持久链：采集时验证应用元数据并保存128逻辑尺寸PNG，同bundle项目关联同一记录，后续图标更新无需修改旧项目时间。
- Header、独立预览与Stack读取持久图标；已有应用记录的空/损坏图标显示空图，取消卡片逐次查询已安装应用图标。
- 旧归档缺少新增字段仍可读取，显式坏图标数据原样保留；记录与项目关系同锁写入，接通归档、关系验证和字段级三方合并。
- 原rawColor、未知应用占位像素及完整CoreData/事务仍保留缺口；未把JSON适配计完整原函数。
- release编译build54通过，163输入前后摘要一致，复用50条现有源码绑定；未执行产品、单元、功能、UI或MCP测试。

## 0.8.0-dev.30 - 2026-10-24

- 集中修正删除后的选择定位：优先旧选区右邻、其次左邻，按身份在新可见数据重找；无候选不回首项，保留现有删除关系和纯值选择实现。
- 仅实际可见数据变化时应用同步JSON适配；原异步applier、确认/权限与事务错误回调边界仍保留缺口。
- 补充Header持久来源图标与CodingKey描述的确证差异，未将已存在代码误作等价通过；不为地址数重复开发。
- release编译build53通过，162输入前后摘要一致；未执行产品、单元、功能、UI或MCP测试，完整实现计数未增加。

## 0.8.0-dev.29 - 2026-10-24

- 全选更新范围锚点为最后一项，保留原滚动端；已证数据集增量与全量重置生命周期另留缺口，未将每次保存或显示误作原changeset。
- 复制与数字快贴复用原物理键表和0xff5f0000事件签名，按精确匹配、normal-copy优先、plain-quick优先、条件XOR和零配置恢复行为；保留输入编辑器接收边界。
- 数字快贴按原次序先恢复目标单项，再选当前首项；匹配但无实体时仍消费快捷键，不写剪贴板、不伪造关闭。
- 完整审阅确认高层allSatisfy的空集合路由为Paywall提示，新增一个付费presenter的逐地址范围排除及原完整机器码、factory和类元数据校验；不排除本地恢复父或任何通用辅助函数，不计已实现、不减总分母。
- 统一release编译build52通过，162输入前后摘要一致；现有纯值选择与颜色卡片复用。未运行产品、单元/功能/UI/MCP测试，未宣称一比一通过。

## 0.8.0-dev.28 - 2026-10-23

- 按原有序选择模型恢复Shift缩回、连续分组替换、向左定向选择和Cmd移除后的锚点；真实点击、已证左右键及粘贴承接选择数组顺序，滚动终点与范围锚点分离。
- 普通Enter和双击使用实际修饰键偏好及完整raw flags子集，保留零掩码行为；全局纯文本仅设置原位2，显式纯文本继续两位，复用已有格式处理器。
- 文件卡片补底部10点留白、原生NSImageView底部对齐及等比例放大缩小；多文件128是源逻辑尺寸，保原共享具名图像设置，不固定显示尺寸。
- 已证粘贴顺序保留原有序数组；Pinboard分配上游顺序未证，保既有可见序边界，拖排仍按板内IndexSet顺序处理。
- 统一release最终build51通过，161个输入摘要前后一致；新增一个完整纯值算法的静态迁移记录。未运行产品、单元/功能/UI/MCP测试，原生事件、数据集映射和最终验收仍未完成。

## 0.8.0-dev.27 - 2026-10-23

- 集中修正卡片选择：Cmd不清空最后一项，双击只粘贴点击卡片，右键或Control-left在菜单打开前同步选区并保留已选多项。
- 用不夺取命中的被动原生视图接入菜单前事件，过滤隐藏祖先及可见区域，并在拆卸时移除本地监听；复用既有菜单、预览、拖排与多选格式组合。
- 空恢复输入在保存之前直接返回；按原有限体取消writer布尔值对token、recency、Undo和通知的额外门控，不把事件发送视作目标接受。
- 文件路径字体、动态文字色及NSTextField父类补充静态证据，已有满足部分不重复实现。
- 统一release编译build49通过，159个输入摘要前后一致。仅静态核对；原Shift分组、按压拖动时序、完整菜单和最终运行回归仍待完成，未宣称一比一通过。

## 0.8.0-dev.26 - 2026-10-23

- 按已有功能链集中修正差异，复用采集、搜索、Pinboard、Stack、OCR与快捷键，不为地址数量重复实现。
- 补齐主面板失焦关闭、模态豁免、内容过渡动画及代次保护，修正关闭动画中再次切换不能重新显示的问题；空历史跳过多余确认。
- 历史默认保留30天且保留用户显式永久选项；移除无证据支持的隐式1000条删除，将年龄清理收窄到采集、恢复和保留策略实际变化，避免删除板或普通保存附带删历史。
- 图片卡片接入0.8阈值自适应绘制；单文件路径接入两行显式截断、布局重算及完整路径提示。原父类、富文样式与运行行为仍有待验收项。
- 统一release编译build48通过，158个输入摘要前后一致；只做静态检查，未运行应用、功能回归、单元测试或MCP测试，未宣称一比一通过。

## 0.8.0-dev.25 - 2026-10-23

- 三类compact卡片改读已保存元数据：图片stored preview/原尺寸/既有棋盘，颜色canonical UInt64整卡背景/HEX和亮度字色，文件canonical paths/count/preview与multipleDocuments128。独立全文/图片编辑预览保持其原链；旧image rawnil允许已存typed兼容，未批量重建数据。
- 拆开bodyTop/headerHeight/lockOffset三个几何值，raw0/1/2仍56/52/48；raw3 fullsize时bodyTop0、Header仍新36/旧34，ZStack叠加而不删Header。纯值f3d8588绑定完整100B当前body后新增完整1；cell/Config/VM父保partial。
- 短Headerstyle1字色恢复whiteα.85/.55；色卡style0按原brightness>0.55选Aqua否则DarkAqua，在对应AppKit appearance中解析动态字色。gradient/锁图标/原生绘制与完整对象层次仍未等同。
- Privacy真实加入链接预览本地偏好控件，接既有coding/merge和卡片消费者。展示自有“链接预览/显示已保存的链接预览”文案，其他非中文locale英文回退；原Generate/download两key17语言仅保审计资源，不误称支持网络下载。
- Pinboard新增Int64?项目排序字段，缺值兼容旧可见顺序；真实items(in:)/Store.search统一板内序，explicit assign按输入逐项insert0、重排按选中索引集合和移动前边界执行，再写dense0..。关系与order耦合merge，旧归档/导入/采集不误抹既有序值。
- 卡片保留外拖多格式表示，另用ownProcess/session/board/有序IDs标记实际板内拖排，drop映射移动前边界并异步复核上下文。中点命中/未还原autoscroll仍明示适配partial，不与tab重排混淆。原非空query独立searchVM优先，移除选中board额外结果过滤，显式Pinboard token保留。
- 最终build46 release成功，155输入SHA前后一致，日志19.33秒/包装21.18秒；既有编译器、缓存、异常桥、纯AXgetter、权限map/modal/sounds和有限新几何/拖排/appearance当前体与绑定静态复核。未运行产品、单测、功能、原版动态、UI/MCP、重启或异常注入。
- 逐地址证据1,493 / 81,134（源码583、SDK910），排除5，范围内剩余79,636，其中256部分实现。本轮源码完整新增1、SDK新增1无撤回，净增2；24合并记录不是24新增完整。73行为条目绑定99源码，状态32已有列明行为/38差异或缺证据/1缺失/2未审，不是产品完成率。
- 新增同版本官方MIT SDK复用可行性证据：Sentry9.24.0 release与官方Package校验值相同，85个Scope方法长度与非重定位指令完全一致；每个重定位目标和实际产品接入尚未验证，新增完成0，未向副本加入第三方库或网络能力。
- 源码与公开报告同步；未打包安装，安装仍0.7.0，完整一比一验收未完成。面板关闭/失焦动画链仅完成静态取证，尚未落地。

## 0.8.0-dev.24 - 2026-10-23

- 集中恢复窗口高度完整可见链：顶部10高原生handle记录mousedown位置/初始尺寸，拖动按原sqrt+round越界阻尼，mouseup限制252...412并动画/保存，doubleClick2重置332。live只改frame不每帧写偏好，防偏好观察回写覆盖拖动。
- 原生frame保存采用副本应用域与独立数据目录规范路径SHA256的名字，不读写原Paste偏好。无独立记录时兼容用户既有JSON高度，后续实际同步保存；位置改用已证NSScreen.main与存储高度，原min300/screen-80近似移除。完整窗口actor/cursor/过渡与保存错误同一性仍partial。
- 普通离线Pinboard分配改为单owner移动，保留历史关联；旧多板数据不批量降归属，显式移动才替换。关系三方merge不再把并发增加合为双owner。
- 删除按真实上下文执行：history只清历史、board只解除匹配板，没剩余关系物理移除；非空query优先board并全局物理删除。旧CLI全局trash接口与最近删除永久删除路径兼容保留。原新UUID复制实际由CKShare协作状态触发，纠正此前过宽copy-on-write推断，不将普通离线一律克隆或整父排除。
- 年龄保留按原listnil谓词仅清理无board旧history，避免年龄到期把已归板项目历史关联清掉；historyLimit数量策略仍独立适配partial。
- 链接显示偏好缺省true并接完整init/缺key解码/编码/merge及卡片、独立只读、辅助预览三条真实路径。URL简化恢复host移除所有www.、path、非http前缀、pasteapp.io前缀抑制query、仅trim两端/；nil/query空串/Character前缀语义静态核实。
- 链接图片区随偏好隐藏，标题body字号semibold与1/3行、URLcallout与1/2/不限行、footer间距3和上下10左右12恢复。完整原构造树确认仅title/url两label，删除额外host摘要及重复外内距；原绘制/字体换行优先级/compactHeader/OS裁剪与DI/VM仍partial。
- 最终build45 release成功，153输入SHA前后一致，日志20.26秒/包装21.99秒。URL纯值完整当前body与6同SDK绑定、原resize有限body、既有focus/两资格getter、8编译器函数、缓存、异常桥及权限/声音真实当前绑定静态复核；未运行产品、单测、功能、原版动态、UI/MCP、重启或异常注入。
- 逐地址证据1,491 / 81,134（源码582、SDK909），范围排除5，范围内剩余79,638，其中249部分实现。本轮源码新增完整1、SDK新增2/撤回0，净增3；34合并记录不是34新增完整。73行为条目绑定97源码，状态仍32已有列明行为/38差异或缺证据/1缺失/2未审，不是产品完成率。
- 源码与公开静态报告同步，未打包安装，安装仍0.7.0；一比一验收未完成。

## 0.8.0-dev.23 - 2026-10-23

- 按完整已有功能链集中修确认差异，继续复用捕获、多选、Stack、颜色/文件与全文编辑路径；73行为项绑定95源码，状态仍32已有列明行为/38差异或缺证据/1缺失/2未审，不算产品完成率。
- 主面板以真实根bounds动态计算卡片：toolbar60，OS26底距8/旧0，collection上8下24、gap24；移除固定242scroll/232card/offset11/额外透明24及外top8。默认332时旧卡片240、新232，sizeclass真实联动Header56/52/48及icon84/80/76；通用compact已接，内容特化与完整布局/动画仍partial。
- 主窗口恢复canBecomeMain值、hasShadowfalse/isMovablefalse、nil焦点回退initialFirstResponder再contentView并返回super结果。两个资格getter当前ObjC入口缺原actor执行器检查，明确保留partial，不把返回true当完整；焦点完整小body及双方NSPanel父类已核后新增迁移1。
- 链接本地首item URL与trim后的可选name实际进入Stored四字段、Models、add/capture/编辑及卡片/预览。缺URL解码用原example.com；编辑保旧canonical name nil与空串，缺metadata用空串。旧archive缺raw不补生成；不加入HTTP/同步。
- 链接卡片按canonical name/url与storedimage优先级显示：imageData非方主图、方图标；image解码失败才iconData，再safari点42/secondary。图标42×42约束与原raw3等比放大/缩小独立证实后接入；原fullsizeformatter/config/外布局与niltrap适配仍partial。
- 声音从过早capture writer内移到真实DidCapture通知，恢复DidRestore播放链，通知时读取当前playSounds。仅使用副本自身bundle资源；缺资源/创建失败继续实际Pop fallback，未复制原声音，音色差异明确保留，4声音父无完整计数。
- 最终build44 release成功，151输入SHA前后一致，日志9.08秒/包装9.87秒。前置43编译成功后，因发现已证图标尺寸差异修两行再编译；8既有编译器体、缓存、异常桥、权限getter/map/modal及声音有限当前体全部静态复审。未运行产品、单测、功能、原版动态、UI/MCP、重启或异常注入。
- 当前逐地址证据1,488 / 81,134（源码581、SDK907），排除5，范围内剩余79,641，其中232部分实现；SDK新增7/撤回1、源码新增1，净增7。37合并记录不是37新增完整。
- 源码与公开对照报告同步，未打包安装，安装仍0.7.0；整体一比一验收未完成。

## 0.8.0-dev.22 - 2026-10-23

- 按已有功能与完整调用链集中检查，符合原证据的实现直接复用；73项行为清单绑定92份源码，状态仍32项已有列明行为、38项有差异或缺证据、1项缺失、2项未审，不当产品完成率。
- 卡片232输入按原尺寸级别恢复Header48、来源icon76/右溢14、标签内距与裁剪，删除虚构白底切片。选中背景四边扩4，按macOS26与旧系统恢复不同圆角；原面板动态高度及完整原生布局保留partial。
- text/rich复制时元数据接入既有富文本解码、Stored wire和实际新增/编辑/卡片消费者：保存完整UTF16长度、只截前500UTF16作卡片AttributedString样本。旧缺失/坏raw不从全文回填；全文预览、编辑和Character/词/行统计继续完整payload。
- Enable未成功状态补应用图标80及底距8，成功切checkmark.circle/64/green；旧OS沿真实宿主配置visualEffect材质、混合与状态，窗口标题栏/动画分支同步。OS26完整Glass宿主与图像/VM父不冒完整。
- 最终build42 release编译通过，148输入前后SHA一致，编译日志18.89秒/包装20.63秒。text generator完整当前体、真实SDK绑定、既有编译器/析构、异常桥、权限getter/map与modal有限体均静态复核；未运行产品、单测、功能、原版动态、UI/MCP、重启或异常注入。
- 逐地址证据累计1,481 / 81,134（源码580、SDK901）；范围排除5、范围内剩余79,648，其中215部分实现。本轮Source新增完整1、SDK新增3/撤回1，净增3；27合并记录不是27新增完整。
- 公开源码与对照报告同步，未打包安装，安装仍0.7.0；一比一验收未完成。

## 0.8.0-dev.21 - 2026-10-23

- 权限决策移到真实writer之前：direct偏好/forceDirect且AX未授权才显示原三态询问；raw0/1后续仅复制，raw1持久关闭直接粘贴，raw2进入Enable常规模态后结束当次，不先写剪贴板。Stack forceDirect使用同一分支，保留先消费及返回后empty-close；独立命名pasteboard适配不弹系统权限窗口。
- 新增两个实际SwiftUI权限模态并接AppMain与设置明确权限按钮：首模态初始2/default授权2/cancel拷贝checkbox0或1；Enable初始1、regular无假skip按钮，窗口关闭1，真实AX观察成功后1秒0。请求按钮才执行原IOHID系统动作，requested在main任务立即置位；原3秒另属联网help状态，未错当requested延迟。未证Settings Picker setter gate不擅加，原图像/私有host/完整VM仍partial。
- 卡片Header按原非compact共用合同修title3字号/system medium、date callout、spacing=-1及来源icon垂直居中，并使用真实改名/默认标题。卡片与独立预览标题的文件计数都来自Stored.files.paths.count：空数组0、metadata缺失/非files原fallback1。不猜未证style对应的232/radius16/icon48等几何值，整卡片仍未像素验收。
- 颜色预览改读canonical color UInt64 raw metadata，缺失/坏/非color为黑色；生成按首item字符串全局去#、Scanner.scanHexInt64成功条件，不要求到尾。原NSColor构造用完整UInt64高位判断缺alpha，低32位alpha/RGB通道Double除255，使用colorWithRed:green:blue:alpha:，非deviceRGB构造。
- color wire投影/Models/add-capture/文字转color/updateColorItem真实配对接入同一raw与payload，旧归档缺raw不强制回填。image/files已恢复分支继续复用；完整多类型工厂、CoreData/DI及剩余投影不冒完整。
- 最终build41 release编译通过，147输入前后SHA一致，日志17.93秒/包装19.78秒；纯颜色完整体及真实selector、8既有编译器/析构与2辅助体、异常桥、缓存、权限getter/map和新modal有限完整当前体均已静态复审。未运行产品、单测、功能、原版动态、UI/MCP、重启或异常注入。
- 当前逐地址证据1,478 / 81,134（源码579、SDK899），范围排除5，范围内剩余79,651，其中211部分实现。本轮Source新增完整1，SDK新增16/撤回1（当前产物不再导入VerticalAlignment.top），净增16；30合并记录不是30新增完整。新增独立主面板/卡片样式检查项，集中清单73项、91源码绑定，状态32已有列明行为/38差异或缺证据/1缺失/2未审，不作产品完成率。
- 公开源码及静态对照报告同步；未打包安装，安装仍0.7.0，整体一比一验收尚未完成。

## 0.8.0-dev.20 - 2026-10-23

- 按已有功能集中核对设置页：28个精确原资源键、17语言476值一次复用到现有标签，覆盖通用/隐私/声音/登录/后台/粘贴/历史/快捷键及重置确认。只恢复3个已完整对照的资源helper，不为每个替换标签生成地址包装；完整设置布局和未知单位刻度仍partial。
- 明确用户点击的权限按钮恢复IOHID PostEvent状态分支：unknown(raw2)时deactivate、AX只读检查、IOHIDRequestAccess；其余状态打开原Accessibility设置URL并激活首个设置进程。Settings和粘贴alert第二按钮接实际动作，无启动或Boolsetter自动prompt；完整三态模态/延迟成功状态仍partial。
- 音效init及缺key解码默认改为原true，保留用户已保存false；Copy/Paste原声音资源与播放全链仍未一比一恢复。
- 文件预览从持久rawPreview读取复制时paths/count、首项totalFileSize、Quick Look标题及原byteCount格式；不再以实时payload近似原metadata或无条件省略尺寸。原多个文件图仍用固定MultipleDocuments160。
- 新捕获/add文件元数据按有序public.file-url保序不去重，尺寸只取首个URL的totalFileSize，失败0；预览按原QL128 iconMode/PNG，QL无图或禁用才文件图标128/PNG。空输入保留[]/0/nil，生成nil预览编码省略，解码缺预览按原emptyData。原QL开关默认true以独立偏好持久化/合并并接真实writer；旧归档缺file raw不重算当时尺寸，getter不补算，其他类型raw保持。
- 最终build40 release编译通过，145输入前后摘要一致，日志18.78秒/包装20.47秒；8既有编译器/析构与2辅助体、缓存、ObjC异常桥、纯权限getter及map/系统action完整当前机器码/真实绑定已复审。无产品、功能、单测、原版动态、UI/MCP、重启或异常注入。
- 累计逐地址证据1,462 / 81,134（源码578、SDK884），范围排除5，范围内剩余79,667，其中201部分实现。本批新增源码完整3、SDK11，无撤回；28合并记录不是新增28个完整函数。72行为单元绑定89份源码，状态仍32已有列明行为/37差异或缺证据/1缺失/2未审，不作产品完成率。
- 源码及公开静态报告更新，未打包安装，安装仍0.7.0；完整CoreData/DI、其余内容metadata和全功能回归仍未一比一验收。

## 0.8.0-dev.19 - 2026-10-23

- 按已有功能与完整调用链集中核对，保留已满足的生产路径，只修有原证据的差异；一页报告重写为现有功能、确认差异与待核项，72行为条目不作为产品完成率。
- 普通捕获不再把首行、链接title或类型默认名固化为显式标题。新标记区分nil与显式空串，去重保留旧title，合并成对写回，不清洗旧非空值；Index仅nil回退固定英文kind，Header另按本地化empty fallback。原CoreData身份及旧空值兼容仍partial。
- 移除本地Header按内容Editable额外禁用编辑的条件，真实内容入口负责能力；不伪造共享权限对象。
- 图片rawPreview接入原Stored的13可选字段、PropertyList优先/JSON后备解码与binary/JSON编码选择；实际add/去重/导入/编辑/merge/尺寸consumer读取同一raw链。非image通用wire保留，坏raw不回退typed；其他内容投影、原配置及CoreData父仍partial。
- 初始AX快照与main/common模式1秒Timer合并去重，实际驱动Stack快捷键注册，两处权限检查复用同一getter，终止取消。完整机器码发现中间38闭包持有顺序差异后精确修正，最终39确认先释放临时owner再读AX；未自动弹授权。原28字节纯getter继续复用，不因整个权限服务未完工撤回已有满足项。
- 最终build39 release编译通过，日志7.85秒、包装8.63秒，142输入前后摘要一致。既有8项编译器/析构及2辅助体、缓存和异常桥完整边界/元数据/真实绑定重新核实；无新增源码完整计数，实际SDK新增10、无撤回。
- 当前逐地址证据1,448 / 81,134（源码575、SDK873），范围排除5，范围内未完成79,681，其中194部分实现。21条合并记录不是新增21个完整函数；72行为条目绑定85份源码。
- 只做编译、源码/REA/机器码及静态记录校验；未运行产品、单测、功能回归、原版动态、UI/MCP、重启或异常注入。未打包安装，安装仍0.7.0；尚未一比一验收。

## 0.8.0-dev.18 - 2026-10-23

- Stack 热键恢复原顺序：保存首项值，移除一项并同步更新界面，再尝试恢复/发送；返回后队列空才关窗。删除全部同UUID和按发送Bool决定消费的近似行为已移除，不将事件投递当目标接受。
- 主窗关闭后真实订阅创建/恢复事件并安排10秒单次计时；提前重开取消任务并保留搜索，到期仅非空查询清全部节点/筛选。恢复事件在writer→token→历史事务→共享Undo后实际发出，闭窗消费者按原history条件使用，show/deinit取消订阅及timer。
- 默认标题与空title的重命名初值改用原本地化默认值，非空及纯空白title原样保留；17语言的类型、文件数量及Enable Direct Paste共119个值逐项对照原资源。
- 仅复制模式显示原Copied/Enable Direct Paste OSD，点击在主队列0.1秒后实际启用直接粘贴偏好并保存；没有替换成任意打开设置。完整Accessibility订阅、pressgesture状态和错误边界仍部分实现。
- 新图片预览元数据生成真实接入add/capture/去重/导入/编辑保存并与payload配对持久化；使用原280×230 bestRepresentation/FRINTA缩放、32×32 alpha<250比例至少5%的PNG判定、JPEG0.6编码及源NSImage逻辑尺寸，编码失败无metadata。JPEG保存0.5复用同一既有helper。预览尺寸读取已存optional，旧缺失数据保持nil/零尺寸，未强制迁移，typed格式不冒原rawPreview字节兼容。
- 最终build37 release编译通过，日志18.17秒、包装19.84秒，140输入前后摘要一致。8项既有编译器/析构、缓存及异常桥完整当前体与真实绑定重审；Store subject新增字段的释放另存证据，不冒原析构等价。
- 累计迁移或复用1,438 / 81,134（源码575、SDK863），范围排除5，范围内剩余79,691，其中186部分实现。本轮源码新增11项、SDK新增6项，合并33条记录不代表新增33个完整函数；72行为单元绑定84份源码，状态不作产品完成率。
- 未执行新单测、功能、原版动态、UI、MCP、重启或异常注入；未打包安装，安装仍0.7.0。完整对象图、旧数据迁移、原rawPreview格式、异步/DI及行为回归尚未一比一验收。

## 0.8.0-dev.17 - 2026-10-23

- 真实粘贴发送改为按当前 ASCII-capable 键盘布局扫描0..<128的首个原始字符 v，复原 UCKeyActionDisplay、零修饰键、4个 UTF16 单元缓冲及首字符规则；AppMain 两个键盘事件使用解析后的键码，无匹配不发事件，不再固定virtualKey9。缺布局数据安全返回边界及原通用 sender/tap 仍部分实现，不把投递当目标接受。
- 分享按钮恢复原内容可用条件：未知或空内容禁用；文件必须有有效URL且全部为本地可达文件，错误即禁用。Header enabled 与 picker 共用同一表示转换，不联网探测HTTP资源；原实体/权限父仍部分实现。
- 解出原 ClosedState 的 history-only 条件，保留已满足的历史/Pinboard路由，不添加无条件关闭或清空搜索。图片尺寸正常来源已证为原NSImage逻辑尺寸；剩余缩略生成/编码成功、rawPreview持久化及缺失返回零边界继续明确列出，不改成像素尺寸。
- 五个 CloudKit 纯联网入口逐地址登记范围排除：sendChanges、fetchChanges、远程记录修改/查询、接受共享。每项绑定完整12字节跳板、真实dyld符号/库及原片段摘要；新增scope_exclusions静态核验并接入台账检查。类型、metadata、取消任务、本地状态与任何调用方均未批量排除；排除不计实现、不减总分母。
- 最终 build36 release 编译通过，日志18.75秒、包装20.48秒，138输入前后摘要一致。8项既有编译器/析构、缓存及异常桥完整当前体和绑定重审；源码无新增完整计数，SDK新增1无撤回。
- 累计实现或复用1,421 / 81,134（源码564、SDK857），范围排除5，范围内待完成79,708，其中177项部分实现。72项集中审阅绑定83份源码，状态保持32已有列明行为、37部分/缺证据、1缺失、2未审。数量不是产品完成率。
- 未执行新单测、功能、原版动态、UI、MCP、重启或异常注入；未打包安装，安装仍0.7.0，尚未一比一验收。

## 0.8.0-dev.16 - 2026-10-23

- 继续沿集中检查的真实消费者链修复：剪贴板恢复写入成功后，读取实际 captureState 已更新的 changeCount，保存至 monitor 注入的同一 defaults，再执行历史事务及共享 Undo；失败不写 token，无 monitor 时不伪造 manager。
- 颜色提交删除原版路径不存在的无条件旧模型色重载，保留取消重载和模型观察；原 nonthrowing 外层结束编辑顺序不改，完整 VM/事务仍部分实现。
- 暂停和恢复在成功保存、提交 OSD 后，同步通知 AppMain 停启监控并重排单次 timer；外部偏好异步观察保留，状态未变时直接退出，避免成功路径延迟一轮主线程。
- 撤回旧 EXIF 异常值差异误判：当前编译器优化 SIL 显示方向 UInt32 恒等传递，原版及当前产品的完整调用段和真实 VisionKit 绑定一致；不添加 unsafe 转换或改变图片语义来消除现有跨 actor 警告。
- 最终 build35 release 编译通过，日志17.74秒、包装19.14秒，137份输入前后摘要一致；8项既有编译器/析构、共享缓存和异常桥按当前完整体及绑定复审。CaptureState新增闭包的析构变化另保留证据，未冒称原析构等价。
- 本轮无新增完整地址计数，累计仍1,420 / 81,134（源码564、SDK856），173项部分实现；72行为单元集中审阅不等同产品完成率。未运行新单测、功能、原版动态、UI、MCP、重启或异常注入，未打包安装；安装仍0.7.0，尚未一比一验收。

## 0.8.0-dev.15 - 2026-10-23

- 按功能调用链集中检查，保留并复用已有实现，只修确认差异；更正过期检查项，减少逐地址重复开发。
- 应用建议、普通筛选及 Spotlight pasteApp 统一原 display name 值；bundleID 保留元数据及现有排除策略用途。完整 CoreData 实体名字生命周期、缺 metadata 返回 nil 和 stored rawIcon 仍有差异。
- 搜索建议键盘改为真实 local monitor，先于主面板处理；恢复初始无选中、端点停留、完整原按键和 modifier 规则、Tab/Right 接受。100ms 冷却改为弱引用 DispatchWorkItem，刷新列表不提前清除；接受仅真变并发布后关闭，避免程序性选区重入。
- 建议行复用原字体、动态主色和词匹配范围，恢复单标题、尾部省略、图标尺寸、间距、内距、圆角、高亮及首行标题 minX 对齐；完整 Scroller 和通用 query/addMode1 仍部分实现。
- 最终 build34 release 编译通过，日志9.56秒、包装10.57秒，137输入前后摘要一致；build33为中间成功，复审后修冷却再编译。既有编译器/析构、缓存和异常桥完整体及真实绑定重审，源码新增完整计数0，SDK新增5/撤回1。
- 累计迁移或复用1,420 / 81,134（源码564、SDK856），剩余79,714，其中173部分实现，2项有效历史验证。逐地址证据数不是产品完成率。
- 本轮只编译和静态检查，未运行新的单测、功能、原版动态、UI、MCP、重启或异常注入；未打包安装，当前安装仍0.7.0，尚未一比一验收。

## 0.8.0-dev.14 - 2026-10-23

- 搜索建议接通真实调用链：选区通知生成原 context、取消旧 task、查询候选、TextKit2 layoutViewport 和原 anchor 几何，转坐标后交独立原生 child NSWindow；编辑器保留 firstResponder，实际键盘/鼠标接受、Escape/失焦/销毁清理已接。
- 恢复原候选规则：app/type/device/pinboard 顺序，各组先排除精确已应用值再取前 30、单组异常继续，末尾按输入词匹配原英文五日期。类型六项及原 TitleCase 值保留，普通筛选也改相同值，现有索引 cd 匹配仍适用；字符空白分段、词边界转义正则、顺序匹配 helper 直接消费。
- 接受使用生成候选时捕获的节点与 index，替换整个 node，不按最新 caret 插入，不补尾空格；重复/越界保留 captured 节点后仍走统一 set，normalize0、末尾选区、即时历史和清建议上下文。完整 case0 整 query/addMode1、原 DI 和菜单全部视觉/生命周期仍部分实现。
- JSON source 适配明确保留差异：应用 bundleID/首条 sourceName、device distinct/排序及 Pinboard rawType/同名 tie 不等同原 CoreData。窗口已接 level101/clear/shadow、原最小宽 120 与屏幕下边界、滚动及关闭监测；完整行高亮、标题 minX 对齐和 Scroller 细节仍缺，未用全部 FilterBrowser choices 冒原建议。
- build31 编译发现 AppKit Swift 名称 parentWindow 已改 parent；修为 self.parent，并把 monitor 的 NSEvent 返回移到 MainActor.assumeIsolated 外。最终 build32 release 编译通过，日志 10.02 秒、包装 11.20 秒，137 份输入前后摘要一致；仅既有 NSImage 跨 MainActor 警告仍存在。既有 8 项编译器/析构、缓存与异常桥重审无重复计数。
- 累计迁移或复用 1,416 / 81,134（源码 564、真实 SDK 转发 852），剩余 79,718，其中 166 项部分实现、2 项有效历史验证。快审仍 72 个行为单元，绑定 82 份源码，状态仍 32 项列明行为存在、37 项部分实现或缺证据、1 项缺失、2 项未核对；数量不是产品完成率。
- 本轮仅编译和静态对照，未执行新的单测、功能、原版动态、UI、MCP、重启或异常注入测试；未打包或安装，当前安装仍 0.7.0，尚未一比一验收。

## 0.8.0-dev.13 - 2026-10-23

- 搜索编辑提案实际接入属性投影和原归一化。添加原独立搜索历史：节点与 UTF-16 选区同时保存，筛选数量变化立即分组，否则按 0.4 秒单次 Timer 分组；弱 owner 的 MainActor 异步任务再 flush。撤销先 flush，重做不 flush，清空历史不改 current，保留原不对称行为。
- 真实 Undo/Redo 恢复筛选附件、原节点边界和选区，离开当前模型的附件 metadata 仍可回放；程序性输入改为末尾选区、立即分组，清空按钮的 false 标记同时清历史。普通提案由 AppKit 编辑，需归一化时直接更新属性文本并拒绝重复编辑。完整建议/原渲染工厂及生命周期仍部分实现，未把普通文本 Undo 当完整协调器。
- 实际成功写回剪贴板后，新增同一存储事务内的历史更新：按选中项逆序逐项刷新时间并恢复历史成员身份，复用历史清理和原子保存，然后清同一共享 UndoManager；图片和搜索独立 Undo 不受影响。原多实体复制/权属、持久 token、通知与 ClosedState 消费者仍有缺口。
- 输入上下文纯值已恢复，原回调经完整汇编纠正为 anchor 矩形提供者，尚未接入真实建议消费者。建议源已核四个 CoreData 协议 witness、查询谓词、排序、正则构造、每组先去已应用再取 30 项及日期顺序；没有将 JSON 全部 choices 冒充原建议列表，尚不计完整迁移。
- 最终 release 编译通过，日志 17.60 秒、包装 19.65 秒，133 份输入前后摘要一致；8 项既有编译器/析构、共享缓存及异常桥按当前完整机器码、元数据与绑定重审。既有 NSImage 跨 MainActor 警告仍存在。
- 累计迁移或复用 1,405 / 81,134（源码 558、真实 SDK 转发 847），剩余 79,729，其中 155 项部分实现、2 项有效历史验证。快审仍 72 个行为单元，绑定 77 份源码，状态仍 32 项列明行为存在、37 项部分实现或缺证据、1 项缺失、2 项未核对；数量不是产品完成率。
- 本轮仅编译与静态对照，未执行新的单测、功能、原版动态、UI、MCP、重启或异常注入测试，未打包或安装；当前安装仍 0.7.0，尚未一比一验收。

## 0.8.0-dev.12 - 2026-10-23

- 集中核对暂停链，修正到期恢复依赖后续剪贴板采集的问题：按实际 pauseUntil 创建独立单次 Timer，变化时取消重排，弱 owner 回调清状态并显示恢复 OSD，终止时取消；暂停和恢复接真实 monitor.stop/start。无 resumeDate 的暂停字幕读取实际 pollTimer 状态，并恢复 17 种语言的两个原词条值。原 DI、Published 身份及精确持久化顺序仍部分实现。
- 恢复后调用链已核出三个真实消费者：关闭状态、提示音及 rateApp 提示；没有用无消费者通知冒充原事务与 Undo，也没有把 Stack 现有显式队列消费说成异步粘贴已成功。原音效共用默认开启的 isSoundEffectsEnabled 与 Copy.aiff/Paste.aiff，当前实现不同，未找到可公开复用的声音许可，保留差异，不用 Pop 冒原声。
- 搜索集中审阅定位到编辑提案与 UTF-16 选区回调、上下文描述及异步建议任务的完整入口，当前协调器缺少这些消费者；纠正快审中关于无 metadata 附件字符的表述，未为凑地址改写现有搜索。图片现有对象传递符合已核原证据，保留源码与已知 MainActor 警告；快速旋转完整触发入口仍缺，未添加猜测按钮。
- 最终 release 编译通过，日志 15.97 秒、包装 17.81 秒，131 份输入前后摘要一致；8 项既有编译器/析构、共享缓存析构和异常桥按当前完整机器码、元数据与绑定重审，无重复计数。
- 累计迁移或复用 1,399 / 81,134（源码 552、真实 SDK 转发 847），剩余 79,735，其中 150 项部分实现、2 项有效历史验证。快审仍 72 个行为单元、76 份源码绑定，状态仍 32 项列明行为存在、37 项部分实现或缺证据、1 项缺失、2 项未核对；这些数量不是产品完成率。
- 本轮仅编译和静态源码/二进制对照，未执行新的单测、功能、原版动态、UI、MCP、重启或异常注入测试，未打包或安装；当前安装仍 0.7.0，尚未一比一验收。

## 0.8.0-dev.11 - 2026-10-23

- 继续按功能调用链集中检查，满足原契约直接复用。搜索编辑器从真实属性文本与筛选附件提取节点，接入原筛选判空、按 tag/raw 值去重及前后文本排序；保留节点边界并一次发布查询状态，避免先拼接字符串丢失信息。完整建议 provider、双向协调器和回调生命周期仍部分实现。
- 原剪贴板恢复双位 options 接入真实写回链，保留 Bool 兼容入口；按文本/链接与其他类型分别投影，保留不含文本/链接的多选表示分组。空结果继续 clear/write，不再提前拦截；解码错误按原路径传播。静态确认默认过滤项为 com.microsoft.ole.source。完整实体、仓库 Undo 和 DidRestore 链仍部分实现。
- 复用现有 OSD 补手动暂停/恢复提示与可选标题、副标题；暂停字幕使用实际已保存 pauseUntil 和原 HH:mm/文案，17 种语言追加 51 个原值。完整定时器、自动恢复反馈及 action 控制条件仍有缺口；未用筛选弹窗冒充原搜索建议窗口。
- 最终 release 编译通过，日志 16.85 秒、包装 18.61 秒，131 份输入（含 Objective-C .m/.h）前后摘要一致。8 项既有编译器/析构、共享缓存析构和异常捕获生命周期按当前完整机器码与元数据重审，无重复计数；既有 NSImage 跨 MainActor 警告仍存在。
- 累计迁移或复用 1,396 / 81,134（源码 550、真实 SDK 转发 846），剩余 79,738，其中 145 项部分实现，2 项保留有效历史验证。集中快审仍为 72 个行为单元，绑定 76 份源码，32 项列明行为存在、37 项部分实现或缺证据、1 项缺失、2 项未核对；数量不代表产品完成率。
- 本轮仅编译及静态对照，没有运行新的单测、功能、原版动态、UI、MCP、重启或异常注入测试；没有打包、安装或实际写入剪贴板，当前安装仍是 0.7.0，尚未一比一验收。

## 0.8.0-dev.10 - 2026-10-23

- 搜索输入接入原 Unicode Character.isWhitespace 连续分段，空白片段由原查询构造器再 trim/drop；无 metadata 的 U+FFFC 投影为空格，保留编辑器原始文本。修正多个连续空格被整段带入查询的差异，查询空状态、显示与 Escape/resign 共用原 trim(.whitespaces) 判断；完整建议及双向协调器仍部分实现。
- 修正混合多选恢复分支：存在文本或链接时，对所有表示提取可解析文本并聚合，移除全部同类及全部可解析的额外限制；纯文本输出补来源 bundle 元表示。原 options 双位、全空写入、仓库 Undo 和 DidRestore 链仍有差异。
- 普通复制与停止诊断成功后接原生 copied-only OSD：200×200 视觉效果窗口、86 点 checkmark、原复制文案、底部 140 点定位，延迟 1 秒后用 0.5 秒 easeOut 淡出。仅写入成功/实际日志条目非空才显示；通用副标题/action/完整 OSD 控制器仍部分实现。
- 核对完整预览 Header 仅包含 Pin/Share/Edit，尚未找到快速旋转的实际入口；保留 400 毫秒链缺口，不添加无证据按钮，不将没有静态引用当作不可达或范围排除。
- 最终 release 编译通过，日志 16.63 秒、包装用时 18.30 秒，130 份输入前后摘要一致。8 项既有编译器/析构复用与 Objective-C 异常捕获生命周期均按当前产物重新静态核准，未重复计数；既有 NSImage 跨 MainActor 警告仍存在。
- 累计迁移或复用 1,390 / 81,134（源码 545、真实 SDK 转发 845），剩余 79,744，其中 140 项部分实现，2 项保留有效历史验证。集中快审仍为 72 个行为单元，绑定 75 份源码，32 项列明行为存在、37 项部分实现或缺证据、1 项缺失、2 项未核对；这些数量不是产品完成率。
- 本轮仅编译和静态对照，没有运行新的单测、功能、原版动态、UI、MCP、重启或异常注入测试，没有打包、安装或实际写入剪贴板；尚未一比一验收。

## 0.8.0-dev.9 - 2026-10-23

- 接入真实 Objective-C 异常捕获 target，保留 NSException 的 name/reason 与原 Swift Error，未写 Result 的分支按原行为 trap；实际覆盖仓库锁内操作、归档读写与导出。完整 CoreData 事务仍部分实现，未将 Swift do/catch 冒充 Objective-C 捕获。
- 静态重解原 LSDA 与实际异常类型绑定，并核对新桥实际 ARC 编译参数、完整机器码及异常 retain/autorelease 生命周期；新增 .m/.h 均纳入构建与 SDK 来源摘要。
- 诊断菜单接入主菜单和右键菜单，按当前状态显示原启动/停止确认框。确认启动后持久化并复用原重启动作；停止后从当前日志创建历史文件条目，再经既有恢复路径写回剪贴板。直接复用六个已有本地化 helper，17 语言共 119 个词条值静态一致；原成功 toast 和完整实体/仓库链仍缺。
- 按原协议 witness 修正文件/链接为半屏优选尺寸，颜色为四分之一屏；图片按半屏阈值保留比例缩小，移除无原依据的最小值和无屏后备。补共用内容的动态 0.1 边框、0.5 宽及 5 点圆角。图片原尺寸 provider 与完整父级生命周期仍部分实现。
- 核对确认 400 毫秒延迟只属于外部快速旋转路径，未错误加入编辑工具栏保存。四个智能体集中检查并复用现有代码；快审仍 72 个行为单元，现绑定 73 份源码，32 项列明行为存在、37 项部分实现或缺证据、1 项缺失、2 项未核对。
- 最终 release 编译通过，日志 19.09 秒、包装用时 20.82 秒，128 份输入前后摘要一致；累计迁移或复用 1,378 / 81,134（源码 538、真实 SDK 转发 840），剩余 79,756，其中 132 项部分实现，2 项保留有效历史验证。地址数量不是产品完成率。
- 本轮只编译及静态核对，未运行单测、功能、原版动态、UI、MCP、重启或异常注入测试；未打包、安装或实际改写剪贴板。既有 NSImage 跨 MainActor 警告仍存在，尚未一比一验收。

## 0.8.0-dev.8 - 2026-10-23

- 按功能调用链继续集中检查，保留既有实现；快审仍为 72 个行为单元，现绑定 70 份源码，未重复增加条目或把静态存在记为功能验收。
- 日期范围编码依据完整原汇编恢复下界向下、上界向上取整，修正伪代码掩盖的整数截断差异。日期标签重新匹配当前五个预设，避免跨日继续显示旧 Today；否则使用原 medium 日期格式和 start to end 文本，不擅改排他上界。
- 图片预览补原透明棋盘背景：8×8 格组成 16×16 图案，复用既有 0.05 动态颜色与 LayerBackedView，背景和缩放内容均按原四边约束装配；完整图片 ViewModel 和异步生命周期仍部分实现。
- 文件预览接入独立 Quick Look 内容、真实底栏及在 Finder 中显示按钮；复用现有预览外壳，保留非抢焦点子类、单文件延迟装配与多文件图标。17 种语言的两个词条共 34 值与原资源一致；原复制时文件大小缺失，未拿当前磁盘大小冒充。
- 图像粘贴恢复增加 PNG/JPEG/HEIC/TIFF 首个表示的临时文件 URL、错误后继续下一项及 24 小时清理；使用独立复刻临时目录。原目录判断和同名碰撞行为按汇编保留，原实体投影、完整 processor/options 与恢复副作用继续 partial。
- 最终 release 编译通过，日志 18.83 秒，完整构建包装用时 20.85 秒，124 份输入前后摘要一致。8 项既有编译器/析构复用与共享缓存析构重新核对当前完整边界和绑定，未重复计数；既有 NSImage 跨 MainActor 异步分析警告仍存在。
- 累计迁移或复用 1,363 / 81,134（源码 527、真实 SDK 转发 836），剩余 79,771，其中 128 项部分实现，2 项保留有效历史验证；地址计数不是产品功能完成率。本轮未运行单测、功能、原版动态、UI 或 MCP 测试，未打包或安装新应用，尚未一比一验收。

## 0.8.0-dev.7 - 2026-10-23

- 延续按功能和调用链集中检查、已有实现直接复用的方法，72 个行为单元现绑定 66 份源码；不将行为单元数或地址计数当作产品完成率。
- 主界面搜索接入实际 CoreSpotlight 索引及查询，恢复原查询转义、匹配选项、筛选分组与日期谓词；更新时取消旧查询，只发布最新结果，缓存未变化的索引内容。原 Indexable provider、后台 actor、schema 和批量恢复仍部分实现。
- 图片补旋转、保存/取消、撤销/重做和尺寸信息，PNG 编码直接复用已有实现；颜色及链接补本地编辑和 metadata，链接显示默认打开应用。图片、颜色、链接保存接入类型明确的原子写入，不以普通文本重分类。
- 修复纯文本恢复漏掉单条记录后续多项表示的问题；同质文本、富文本和链接多选恢复接入原属性文本聚合与 RTF 编码，混合格式 processor、完整恢复副作用仍保留缺口。
- 最终 release 编译通过，用时 10.15 秒，120 份输入前后摘要一致。既有图片文字识别的 NSImage 跨 MainActor 异步边界警告仍存在，未宣称完整异步契约已恢复。
- 累计迁移或复用 1,342 / 81,134（源码 514、真实 SDK 转发 828），剩余 79,792，其中 117 项部分实现，保留 2 项摘要有效的历史验证；本轮撤回当前产物不再匹配的 1 项 SDK 转发，未重复计算已有 PNG 地址。
- 仅编译与静态代码/二进制对照，未运行新的单测、功能、原版动态、UI 或 MCP 测试；完整回归门禁仍未满足。未打包或安装新应用，当前安装版仍为 0.7.0，尚未一比一验收。

## 0.8.0-dev.6 - 2026-10-23

- 延续集中检查与直接复用，额外核对剪贴板 12 条真实数据链和 26 项偏好合并，无新证实问题的实现保持不动；快审仍为 72 个行为单元，现绑定 60 份源码，不重复计数。
- 日期筛选恢复原五项及固定范围：今天、昨天、本周、上周、过去 30 天。周起点按当前日历的周和周年组件计算，选中后保存绝对半开范围；过去 30 天保留原版从当天前 30 日起至明日起的实际边界，不用原先滚动 1/7/30 天近似。
- 普通预览与 Popover 脱离重建改走同一原生预览工厂，非文本不再返回空内容或套额外整套 Header。图片直接复用现有 LiveText 缩放，文件区分单 URL Quick Look 与多文件文档图；原 metadata、优选尺寸和图片/颜色/链接编辑仍部分实现。
- 修复重复快捷键被设置层拒绝后，录制按钮显示新组合而实际仍使用旧组合的问题；适配层回读实际 Binding，保留原录制状态机、事件顺序及 Carbon 实现。
- 稳定 release 编译通过，114 份输入前后摘要一致。累计迁移或复用 1,299 / 81,134（源码 499、真实 SDK 转发 800），剩余 79,835，其中 89 项部分实现；旧产物已不存在的两项 SDK 转发撤回计数。地址证据数量与产品功能完成率分开。
- 台账、快审引用、凭据扫描与差异格式静态检查通过；仅编译和静态对照，未运行新的单测、功能、原版动态、UI 或 MCP 测试。完整回归门禁仍未满足，未打包或安装新应用。

## 0.8.0-dev.5 - 2026-10-23

- 按已有功能和完整调用链集中复核，72 个行为单元绑定 58 份源码：31 项列明行为已有代码、36 项仍有差异或缺证据、3 项缺实现、2 项未核对。检查结果用于定位真实缺口，不按行为单元数计算产品完成率。
- 搜索筛选改为真实原生 Popover 和三列浏览器；恢复多选同组 OR、跨组 AND、分组折叠、键盘移动、关闭后焦点返回及原胶囊条目样式。完整原索引、日期选项和事件边界继续保留缺口。
- 图片预览接入 VisionKit 文字拖选、系统复制，以及原生滚动缩放、居中、边界夹取和像素对齐；识别缓存更新不再重建活动选择。异常 EXIF、异步桥接及图片编辑上层仍未完成。
- 预览新增 Pin、分享入口和原字符/词/行计数、17 语言复数资源；恢复原 ItemData 的 JSON/zlib、二进制 plist/LZFSE 编解码和导入。非文本完整 factory、仓库事务和原实体模型未冒称完成。
- 本轮检查发现并修复三个偏好保存时被合并丢弃，以及多项剪贴板后续图片无法进入 OCR 两处真实问题；静态核对确认 26 项偏好字段均有合并分支。保留已有 OCR 算法。
- 稳定 release 编译通过，112 份输入前后摘要一致。迁移或复用累计 1,290 / 81,134（源码 493、真实 SDK 转发 797），剩余 79,844，其中 82 项部分实现；这些是地址证据数量，不是产品功能完成率。OCR 外围读取改动使四项旧整文件验证转为历史，当前保留两项有效历史验证。
- 台账、快审引用、公开内容凭据和差异格式静态校验通过；功能回归门禁仍未满足。没有运行新的单测、功能、原版动态、UI 或 MCP 测试，没有打包或安装新应用，当前安装版仍为 0.7.0。

## 0.8.0-dev.4 - 2026-10-23

- 按用户最新要求，四智能体先集中核对已有功能与完整调用链，满足契约的实现直接复用，仅补真实缺口；不按二进制地址逐个重写，不将静态检查冒称一比一通过。新增集中快审报告，68 个行为单元绑定 52 份现有源码引用及原版证据，并提供摘要一致性检查；行为单元数量不作为产品完成率。
- 接入声明位置共享依赖缓存、一次性配置、剪贴板 MD5 校验和去重、共享撤销管理、真实日志后端与默认关闭的诊断启动偏好；完整仓库事务和诊断停止拷贝链仍保留部分实现。
- 搜索筛选改用原版系统符号；快捷键校验、共享监控服务及配置构造进一步恢复，Sentry 本地副作用及 actor 析构缺口未被批量排除。
- 预览改走原生工具按钮、选区全部属性段的格式状态、异步文本通知和富文本主色；17 个语言的已恢复词条接入实际按钮，增加标准应用资源目录装配。
- 稳定构建通过，前后 88 份源码、配置和资源摘要一致。累计迁移或复用 1,190 / 81,134（源码 453、真实 SDK 转发 737），剩余 79,944，其中 62 项部分实现；这不是产品功能完成率。
- 本批只编译和静态核对，没有运行新的单测、功能回归、原版动态差分、UI 或 MCP 测试；没有打包或安装新应用，当前安装版仍为 0.7.0。

## 0.8.0-dev.3 - 2026-10-23

- 持续四智能体推进整体离线复刻目标，新增任务局部依赖覆盖、typed keypath 解析、锁内首次缓存及实际剪贴板/快捷键依赖接入；保留 Optional 值与解析失败的区别，不把未知 provider 和共享服务容器标为完成。
- 搜索筛选接入真实 TextKit 2 附件、原生 FilterView 间距和基线、点击选中、编辑后筛选状态桥接及按钮弹跳动画；原版完整 token 模型、建议菜单和输入协调器仍保留 partial。
- 补剪贴板 URL/Any 值写入、图片格式优先级与 PNG 转换、原版类型分类及颜色规则、监控状态通知和本地捕获通知；事务、checksum/repository 等后继链继续恢复。
- 快捷键设置直接使用 SwiftUI StateObject/Binding、状态身份、录制提示和错误 alert，接入真实惰性校验依赖，修正已知析构顺序；原版 provider 与 actor 析构线程缺口继续保留。
- 恢复预览固定编辑字体、属性规范化、纯文本判定、文本存储 setter、原生标题输入与原位重命名；Header 其他按钮、异步格式状态及部分 TextField 行为仍待完成。后台服务错误的本地副作用未被当作纯网络能力排除。
- 迁移或复用累计 1,019 / 81,134：源码 320、真实 SDK 转发 699，剩余 80,115；其中 42 项 partial。新增代码/复用净增 117 项，未将批次完成当作目标完成。
- 本次稳定构建前后 59 份源码摘要一致；编译、逐地址台账、原版导出摘要、凭据扫描及差异格式核对通过。迁移门禁仍阻止功能回归；没有运行新的单测、功能、原版动态差分、UI 或 MCP 测试，没有打包或安装新应用。

## 0.8.0-dev.2 - 2026-10-23

- 建立整体离线复刻持续目标，继续四智能体并行；开发快照不代表目标完成，全部范围内函数迁移结束前仍只编译及静态核对。
- 搜索改走原生 SearchField/InputView：补清除按钮约束、焦点恢复、0.12 秒动画、原生编辑菜单筛选、动态字体颜色、焦点框坐标和撤销/重做入口。
- 补剪贴板延迟同步、格式政策、有序多项表示与归档解码；兼容新旧归档的去重和多文件预览，显式导入不读取或修改系统剪贴板。补快捷键宽 Int/UInt 编码、三态录制、共享注册管理与原生设置控件样式。
- 接入原生卡片预览 Popover、独立 NSPanel 窗口登记及文本原窗内编辑；恢复配置写入后同步通知、Helper 的 pasteIsRunning 协议键。复杂文本规范化、其他类型预览及通用依赖解析仍明确保留缺口。
- 当前迁移或复用 902 / 81,134：源码 233、实际系统转发 669；剩余 80,232。撤回当前产物不再匹配的四项旧 SDK 复用；四项旧验证因关联源码变动降为迁移，历史结果保留。快捷键管理器析构的释放顺序差异保留 partial。
- 稳定编译前后 49 份源码摘要一致；台账、原版导出摘要、公开内容凭据扫描及差异格式检查通过。未运行新的功能回归、单测、原版动态差分、UI 或 MCP 测试，未打包或安装新应用，当前安装版仍为 0.7.0。

## 0.8.0-dev.1 - 2026-10-23

- 按四个智能体并行推进离线函数恢复，补充搜索 TextKit、占位与颜色存储、剪贴板格式读写、快捷键校验及辅助进程启动重试等源码和逐地址静态证据。
- 对已有实现逐项核对后复用满足契约的薄适配函数；新增 Mach-O 导入核对器，校验完整跳板指令、真实链式绑定、符号与动态库身份，登记 632 个系统转发函数复用，不将系统内部或调用方行为算作完成。
- 当前迁移或复用累计 730 / 81,134：源码实现或复用 98 项、系统转发复用 632 项；剩余 80,404 项。明确保留部分实现缺口，不将同码区间或默认返回批量计入进度。
- 发布构建编译与静态台账、原版导出摘要及公开内容凭据检查通过；本批没有执行新的功能回归或 MCP 测试。完整迁移门禁仍拒绝进入统一功能回归，未达到一比一验收。
- 此版本仅为源码开发快照，不生成或安装新应用；当前安装版仍为 0.7.0。

## 0.7.0 - 2026-10-23

- 根据原版真实交互恢复搜索取消的三个阶段：清空查询、收起搜索、关闭面板；修复此前按一次 Escape 就关闭的问题。
- 增加应用重复打开时显示主面板的行为，调整卡片标题/正文留白和摘要字号，移除原版普通状态没有的项目数底栏；键盘选中项目时按需滚动，避免强制将每个项目居中。
- 补充原版观察到的 ChatGPT 来源深色标题带，仍明确其他来源的后备取色算法和全部像素状态尚未证明等价。
- 按用户要求停止验证管线中的 MCP 测试，仅继续代码及本地功能对比；保留现有 MCP 实现。
- 合并此前已落盘的原生 Stack 表格恢复和测试成果；全函数迁移继续按调用链成批推进，不将剩余地址自动记为完成。

## 0.6.0 - 2026-10-23

- 继续逐函数恢复 Stack：增加高度约束惰性缓存、按行数更新动画约束、表格数据源行数及拒绝选行四个真实入口，并接入原生 NSTableView 路径。
- 原版直接执行揭示零时长动画仍延后提交高度，复刻使用相同 animator 行为；差分覆盖空/单项、十行上下边界、257 项、多种行高、约束复用及无效行号。
- 原版双端差分累计 13 个函数、336 个有限用例通过；仍有 81,121 个地址待处理，不宣称全函数完成。
- 核心测试扩展为 22 组；补充隐藏原生 Stack 表格的实际视图、数据源与拒绝选择验证；不代表跨应用或逐像素动画验收。

## 0.5.0 - 2026-10-23

- 新增原版机器码直接差分工具：校验原始 arm64 SHA-256，在临时副本改加载头并签名，确认代码段不变；禁止网络和原版用户数据访问，不运行原版主入口。
- 九个函数完成所列契约的 168 个双端用例，保存真实两端结果、参数及源码/二进制摘要；仍有 81,125 个本地地址待处理，不宣称完整一比一通过。
- 根据实际差异修复 OCR 尺寸上限为零的处理，恢复空输入错误域和代码；对照缩略图 PNG 字节、EXIF 方向、图像尺寸边界、重复词与置信度/位置框。
- 恢复 Stack 两个窗口选择器入口及窗口控制器加载函数，实际应用使用对应入口；验证数组身份、写时复制与隐藏窗口配置。
- 强化逐函数证据校验，源码或测试变化、原版哈希不匹配或任一比较失败均拒绝验证通过；台账校验测试扩展为 14 组，差分测试纳入完整验证管线。
- 完整回归发现采集测试过早写入的启动竞态，改为等待真实计时器预热采集后再断言；修复后实际应用采集、过滤测试通过。

## 0.4.0 - 2026-10-23

- 改为按原版函数地址逐项实现与审核，建立覆盖 81,134 个本地地址的台账；保留跳板和两个反编译失败地址，不把伪代码导出、默认返回或批量排除算作实现完成。
- 首批拆分并接入六个函数的执行路径：Stack 窗口布尔策略、数组反转，以及 OCR 输入检查、Vision 请求、图像预处理、候选词位置框提取。三项为已有实现及契约测试，三项仍明确记录部分实现缺口，逐函数原版差分通过数仍为零。
- OCR 增加置信度、归一化词位置框及持久化；按原版补充图像大于十像素的边界、显式最大尺寸缩略图及 PNG 编码。空输入与非空坏图像分支分开处理；文字选择界面尚未补齐。
- 增加函数映射、源码摘要绑定、契约测试记录和台账完整性校验；禁止用普通功能测试冒充逐函数双端等价验证。
- 核心测试扩展至 21 组；新增九组台账校验测试，并纳入真实启动失败退避重试测试。
- 明确免费、无需原厂账号及不实现联网同步的范围；仍未完成全部本地函数或完整一比一验收。

## 0.3.1 - 2026-10-23

- 真实崩溃恢复测试发现进程终止通知未稳定触发重启，改为与 REA 一致的运行应用列表 KVO 观察；强制结束后重新拉起、正常退出不重启均已验证。
- 按 REA 恢复辅助进程每次尝试前等待三秒、失败次数乘十秒后重试的时序。
- 增加隔离应用与独立偏好的真实辅助进程生命周期测试，纳入完整回归；不注册系统服务，不修改原版或用户数据。
- 补充异步加载拖拽原始格式、多文件路径及内部 OCR 数据隔离验证。

## 0.3.0 - 2026-10-23

- 按 REA 的 Vision、多项目剪贴板、窗口共享及 Stack 伪代码补充离线 OCR、多选原始格式写回和队列面板行为。
- 实现四组快捷键录制、清除、重置与持久化；快速粘贴和纯文本修饰键可配置，录制时挂起全局注册。
- 补充分组顺序、项目副本、重命名、按应用/设备/日期筛选、永久清理历史且保留固定项目。
- 按原版实际界面调整居中导航、搜索状态、卡片布局及通用设置，增加五档暂停时段。
- 增加独立 LoginItems 辅助进程及真实后台运行开关；服务注册、崩溃恢复与系统录屏遮蔽仍待独立动态验收。
- 完成 19 组核心、12 组 MCP、Carbon 热键、快捷键模型、隐藏原生界面、窗口共享状态与真实采集计时器回归；补充合成内容界面操作及快捷键录制验证。
- 新增本地功能 REA 证据清单及明确剩余差异；当前仍未达到完整一比一或逐像素验收。

## 0.2.0 - 2026-10-22

- 新增可构建运行的 macOS 原生 Paste Replica 菜单栏应用，包含底部卡片、搜索筛选、Pinboard、预览编辑、删除恢复、Stack 和设置。
- 实现多 representation 剪贴板采集与写回、隐私类型过滤、暂停及排除来源，独立数据目录、原子持久化、跨进程锁及字段合并。
- 根据 REA 恢复的工具名称、参数与分支实现 11 项 MCP 业务工具，并提供两个明确命名的复刻扩展。
- 增加全局快捷键占用处理、目标应用恢复及辅助功能权限检查、真实登录启动和可隔离运行参数。
- 增加不依赖 XCTest 的原生核心测试和真实 stdio 多进程端到端测试，并记录原版界面对照范围及未完成差异。
- 提供无第三方 Swift 依赖的构建、App 打包与临时签名脚本。
- 增加真实富文本格式编辑与 RTF 持久化、文件 Quick Look、原始格式拖拽和按时间保留历史。
- 完成 14 组核心、12 组 MCP、Carbon 热键回归及真实后台计时器测试，保留空搜索窗口像素差异测量，不将其误记为完整一比一通过。
- 公开产物校验改为按 Git 实际可发布文件检查，排除本地 Swift 构建缓存。

## 0.1.0 - 2026-10-22

- 初始化 Paste 6.6.6（29766850）原生程序静态反编译研究目录。
- 使用 REA 6.7.0 和 Ghidra 12.1.4 尝试反编译 81,134 个本地 arm64 函数，成功导出主程序 80,703 个、MCP stdio 桥接程序 221 个、登录助手 208 个函数的伪代码，计数包含跳板。
- 保留主程序 2 个伪代码生成失败记录，并为对应地址补充按下一 Ghidra 函数入口切片的 LLVM 汇编片段；失败数仍为 2。
- 增加超出 REA MCP 消息上限时的完整 Evidence 落盘恢复机制，并完成该恢复路径的实际验证。
- 增加函数地址索引、覆盖率、Objective-C 元数据、目标哈希及工具版本记录。
- 增加本地提取、批量反编译及公开产物校验脚本，记录分析局限和复现方式。
- 区分原始源码、反编译伪代码、已识别函数覆盖和机器码覆盖，保留元数据恢复不完整的说明。
- 排除原始二进制、引擎、用户数据、凭据和本地 Evidence。
