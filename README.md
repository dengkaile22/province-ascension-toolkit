# Province Ascension Toolkit / 省份飞升工具集

EU4 1.37.x 插件：**发展 + 建设**。省份面板两个按钮把税收 / 生产 / 人力各 +100，或直接拉满 **9999**；国家决议可对本国核心省份全国提升。另有每月自动建设，把本国核心省份的建筑链一路建到顶。

发展按钮与决议只处理**你自己的省份**；自动建设与全国决议只处理**本国核心省份**，属国、非核心领地、未殖民省份跳过。

---

## 1. 装了什么

| 文件 | 作用 |
|---|---|
| `interface/provinceview.gui` | 原版省份面板的副本，在 `province_window` 里插了 2 个脚本按钮 |
| `common/custom_gui/province_ascension.txt` | 2 个省份按钮的逻辑：发展 +100 / 拉满 9999 |
| `decisions/province_ascension_dev.txt` | 2 个国家发展决议：全国核心省份 +100 / 拉满 9999 |
| `decisions/province_ascension_decisions.txt` | 2 个国家建设决议：全国核心省份建设（单轮 / 彻底，目前等价） |
| `decisions/province_ascension_build.txt` | 手动催一轮建设的决议 |
| `events/province_ascension_build.txt` | 隐藏事件 `.1`（建设，只遍历核心省份）；可见事件 `.2`（「建设结束」弹窗）；隐藏事件 `.3` / `.4`（全国发展 +100 / 拉满 9999） |
| `common/scripted_effects/zz_province_ascension_effects.txt` | 单个省份的建造逻辑模块 `province_ascension_build_province`（371 条语句，每月/建设决议调用） |
| `common/on_actions/zz_province_ascension.txt` | 每月钩子：`on_monthly_pulse` 触发上面的隐藏事件 |
| `localisation/province_ascension_l_english.yml` | 文本（汉化包编码的中文，见下方语言说明） |
| `localisation/province_ascension_l_simp_chinese.yml` | 同上，仅头部语言键不同 |
| `thumbnail.png` | 创意工坊缩略图（512×512），启动器上传时必填 |
| `workshop/publish.ps1` | SteamCMD 一键私有上传脚本 |
| `workshop/workshop_build_item.vdf` | 上传配置模板（appid 236850 / visibility 2 = 私有） |

> 语言说明：两份 localisation 里存的都是**汉化包字节编码的中文**（由
> `tools/cn_encode.ps1` 生成）。游戏设置是 `language="l_english"`，必须启用
> 中文语言 mod（例如 `Chinese Language Mod for 1.37`）才能正常显示；没装
> 中文语言 mod 时会显示乱码。改文案只改
> `tools/loc_source/province_ascension_l_english.source.yml`，再跑编码脚本。
>
> 汉化包编码禁用 `0x5B / 0x5C / 0x5D` 等字节（会变成 `[` `\` `]`，破坏文本），
> 所以游戏内部分用语用了同义替代，含义对应：
> 制造所 = 工坊、会计所 = 会计室、神庙 = 寺庙、书院 = 大学、地区议会 = 州议会、
> **提升 = 发展**（「展」的编码含 0x5C，无法直接使用）。
>
> 目录名/模组名想改：同时改 `descriptor.mod` 和
> `Documents\Paradox Interactive\Europa Universalis IV\mod\province_ascension_toolkit.mod` 里的
> `name=`，以及 `.mod` 里的 `path=`（路径跟着文件夹走）。

---

## 2. 安装

mod 已经放进启动器标准的 mod 目录（外置路径启动器不会真正应用，这是上一版没生效的原因）：

- 真实文件：`C:\Users\dengkaile\Documents\Paradox Interactive\Europa Universalis IV\mod\province_ascension_toolkit\`
- 启动器识别文件：`...\Europa Universalis IV\mod\province_ascension_toolkit.mod`（`path="mod/province_ascension_toolkit"`）
- `C:\Users\dengkaile\Desktop\Province Ascension Toolkit` 是指向上面真实目录的**目录联接**，你在桌面路径改文件，
  效果等同于改 mod 本体，不要删它，也不要把它复制走当备份。

**唯一还需要你手动做的一步**：启动器 → **Mods / 模组** → 当前播放集里勾上 `Province Ascension Toolkit`
→ 启动游戏。`dlc_load.json` 里已经有 `mod/province_ascension_toolkit.mod` 就说明启用成功；
如果没勾，游戏里不会有决议，`logs\error.log` 也不会出现任何相关报错。

---

## 3. 怎么用

### A. 省份面板（点某个省就能看到）

打开任意**你自己拥有的省份**，面板中下部会多出两个发展按钮（属国领土、未殖民省份上不显示）：

- **提升该省 +100**：税收、生产、人力各 +100，三项到 9999 为止。花费 `1000 金币 + 行政/外交/军事各 100`
- **该省拉满 9999**：税收、生产、人力直接设为 9999。花费 `25000 金币 + 三项点数各 400`

按钮位置在省份面板中部（`x≈150/306, y≈272`）。金币或点数不够、或三项都已 9999 时按钮变灰、点不动。

> 这两个按钮和「招募部队 / 建造」子页面同区域，打开那些子页面时会被盖住，属于正常现象，关掉子页面就能看到。

### B. 国家决议（决议面板，一键全国）

发展类：

- **全国核心省份提升（+100）**：本国所有核心省份三项各 +100，花费 `50000 金币 + 三项点数各 900`
- **全国核心省份提升（拉满 9999）**：本国所有核心省份三项 = 9999，花费 `1000000 金币 + 三项点数各 900`

建设类：

- **全国核心省份建设（单轮）**：本国所有核心省份跑一轮建设
- **全国核心省份建设（彻底）**：目前与上一条**完全相同**
- **立即建设核心省份**：同上，保留这个入口方便随时点

所有决议的**处理范围一致**：只处理本国核心省份；附庸国、非核心领地、未殖民省份一律跳过。发展决议扣金币和点数；建设决议按每栋建筑的原版造价扣国库、不花点数。三个建设决议点完会弹 **「建设结束」**；**如果弹窗出现但省份没变化，说明已经没有可建的建筑了**（每月自动建设已经建满，见 3C）。

所有决议都写了 `potential = { ai = no }` 和 `ai_will_do = { factor = 0 }`，AI 永远不会用。

### C. 自动建设（默认开启，能建就全建完）

**不需要任何开关，也不弹窗**。每月开局游戏会自动检查一次，每次检查**把能建的全部建完**：

- 本国**每个核心省份**，按优先级把每条建筑链一路往上建（属国和非核心省份跳过）
- 每座建筑**按它自己的价格扣钱**（取 `common/buildings/00_buildings.txt` 的 `cost`）：
  一级建筑 100，二级 200~400，州议会与工场类 500
- 国库付不起下一座就停手，够就继续建

平时不用管；想立刻触发一次完整建设，用决议 **「立即建设核心省份」**（会弹「建设结束」确认）。

建造优先级（空槽不够时，前面的先建；整链从低到高，最终停在最高级）：

```
1. 州议会 state_house                       （工场槽，+1 建筑槽）
2. 工坊 workshop → 会计室 counting_house     （生产链）
3. 集市 marketplace → 贸易站 trade_depot → 证券交易所 stock_exchange
4. 神庙 temple → 大教堂 cathedral
5. 法院 courthouse → 市政厅 town_hall
6. 军营 barracks → 训练场 training_fields
7. 团营 regimental_camp → 征兵中心 conscription_center
8. 港口 dock → 干船坞 drydock                （仅沿海）
9. 造船厂 shipyard → 大造船厂 grand_shipyard （仅沿海）
10. 海岸防御 coastal_defence → 海防炮台 naval_battery （仅沿海）
11. 大学 university                          （+1 建筑槽）
12. 要塞 **4 → 3 → 2 → 1 优先**：fort_18th(800) → fort_17th(600) → fort_16th(400) → fort_15th(200)
    能上 4 级就直接上 4 级；已有低级要塞会直接升到 4 级
13. 按贸易品匹配的工场（制造厂）
```

细节：

- **属国不建**，非核心（领地）省份也不建；只处理 `is_core = ROOT` 的省份。
- 一次检查会把每个省能建的链全部建完（受建筑槽与国库限制），不再是一座一座等月份。
- 判定用显式条件（`has_building` / `num_free_building_slots` / `has_port` / `trade_goods`），
  **不会把已升级的省份降级**；只有州议会仍用 `can_build` 以保留"每区域一座"规则。
- 州议会与大学优先，因为它们的 `allowed_num_of_buildings = 1` 会多给一个槽。
- 州议会占的是工场槽，所以建了州议会的省份通常不会再建制造厂；没有州议会的省份额外补一座工场。
- 工场按贸易品匹配：`wharf`(海军补给/鱼/盐)、`weapons`(铜/铁)、`textile`(羊毛/布/丝绸/染料)、
  `plantations`(咖啡/棉花/糖/烟草/茶/可可)、`tradecompany`(象牙/奴隶/香料/丁香/毛皮/熏香)、
  `farm_estate`(谷物/牲畜/葡萄酒)、`mills`(纸/宝石/热带木材/玻璃/瓷器)、`furnace`(煤)。

### D. 想快一点

调试控制台（`~`，需在启动器/设置里允许）配合使用：

```
cash 1000000
adm 900
dip 900
mil 900
```

（控制台命令会禁用成就，本 mod 本身也不兼容铁人成就。）

---

## 4. 成本表（改数字就改平衡）

| 操作 | 金币 | ADM / DIP / MIL | 效果 |
|---|---|---|
| 单省 +100 | 1000 | 各 100 | 税收 / 生产 / 人力各 +100，封顶 9999 |
| 单省拉满 | 25000 | 各 400 | 三项 = 9999 |
| 全国核心 +100 | 50000 | 各 900 | 本国核心省份三项各 +100，封顶 9999 |
| 全国核心拉满 | 1000000 | 各 900 | 本国核心省份三项 = 9999 |
| 自动 / 手动建设 | 每栋建筑按原版造价 | 不花点数 | 一级 100，升级 200~400，书院 300，地区议会与制造厂 500，要塞 200~800 |

改法：发展类数字在 `common/custom_gui/province_ascension.txt`（单省）和
`decisions/province_ascension_dev.txt`（全国）里成对出现：`trigger` / `allow` 判定一次，
`effect` 扣一次，**必须成对改**。

建设费用在 `common/scripted_effects/zz_province_ascension_effects.txt` 里，**每座建筑对应两行**：

```
owner = { treasury = 100 }        # 余额判定，低于这个数就跳过
...
owner = { add_treasury = -100 }   # 实际扣款，必须和上面同一个数字
```

要调价就成对改这两行（同一个建筑块内上下相邻）。**事件与面板按钮共用同一份模块，改一次两处同时生效**。
当前取值来自 `common/buildings/00_buildings.txt` 的 `cost`：一级 100，二级 200~400，州议会/工场类 500。

`owner = { ... }` 表示**省份所有者**付钱。现在自动/决议只处理你自己的核心省份，所以扣的就是你的国库；
省份面板按钮按你点开的省份所有者扣钱。

---

## 5. 9999 上限与手动 / 自动的关系

- 税收 / 生产 / 人力用 `add_base_*` 增加，封顶 9999：离上限不到 100 时直接
  `set_base_* = 9999`，否则 +100，数学上不会超过 9999。
- 「该省拉满 / 全国核心拉满」用 `set_base_*` 直接赋值 9999。
- `on_monthly_pulse` 每月触发 `province_ascension.1`，把核心省份还能建的建筑一次建完；
  建设决议是同一轮的手动入口。自动建设跑久后，手动建设通常没有东西可建，这是正常现象。
- 面板按钮与全国发展决议**不改建筑**；自动建设与建设决议**不改发展度**，两套互不影响。
- 想看到手动建设真的建出东西：找还有空建筑槽的核心省份（新核心化、新直辖），
  或在月初自动建设之前点；国库不足时只会建付得起的那部分。

---

## 6. 验证是否生效

1. 启动器里 mod 显示为 `Province Ascension Toolkit`，勾选后进游戏。
2. 打开首都省份面板 → 中下部应能看到 `提升该省 +100` / `该省拉满 9999` 两个按钮。
3. 控制台 `cash 100000`、`adm 900`、`dip 900`、`mil 900`，点 `提升该省 +100` → 三项各 +100。
4. 打开决议面板 → `全国核心省份提升（+100）` / `全国核心省份提升（拉满 9999）` /
   `全国核心省份建设（单轮）` / `全国核心省份建设（彻底）` / `立即建设核心省份` 应可见。
5. 点发展决议 → 核心省份三项提升；点建设决议 → 弹出 `建设结束`（没变化说明已建满）。
6. 不点任何东西，过一个月 → 新核心化的省份会自动开始建设（属国和非核心省份不会）。

看不到按钮 = `interface/provinceview.gui` 没被加载（检查 mod 是否真的启用），
或按钮被别的位置盖住了（改 `province_ascension_prov_100` 的 `position` 即可）。

---

## 7. 兼容性 / 风险

- **冲突**：任何同样修改 `interface/provinceview.gui` 的 mod 会与本 mod 互相覆盖（后加载者赢）。
  你现有的 `zz_cheat_panel` 改的是 `countrycourtview.gui`，**不冲突**。
- **平衡**：9999 发展度会让经济、人力、思潮、政府容量相关计算全部爆表；自动建设又会把全国铺满要塞与建筑，维护费和计算量都会明显上升。这是数值插件，不是平衡 mod。
- **成就**：使用 mod 后该存档不能拿成就。
- **存档**：大规模建设前先备份存档；极端建筑数量可能让 AI 评估和渲染变慢。
- **多人**：每个玩家只处理自己的核心省份，各自扣自己的钱；属国与非核心省份不参与。

---

## 8. 卸载

启动器取消勾选即可。彻底删除：

```powershell
Remove-Item -Recurse -Force "C:\Users\dengkaile\Desktop\Province Ascension Toolkit"
Remove-Item -Force "C:\Users\dengkaile\Documents\Paradox Interactive\Europa Universalis IV\mod\province_ascension.mod"
```

---

## 9. 上传到创意工坊（私有 / 不公开）

先说结论：**可以上传，而且私有物品是能自己订阅自己用的**。但这一步必须用你自己的
Steam 账号完成——登录和 Steam Guard 我没法代做，账号密码不要发给我。

### 路 A：SteamCMD 直接私有上传（推荐，"从一开始就不公开"）

前置：Steam 客户端已登录、账号拥有 EU4（appid 236850）。

```powershell
powershell -ExecutionPolicy Bypass -File `
  "C:\Users\dengkaile\Desktop\Province Ascension Toolkit\workshop\publish.ps1"
```

脚本会：下载官方 `steamcmd` → 生成带本机绝对路径的 VDF → 调用
`steamcmd +login <账号> +workshop_build_item <vdf> +quit` → 打印 published file id。
账号密码和 Steam Guard 在控制台里手输，只输一次，之后 steamcmd 会缓存登录。

可见性对照（`publish.ps1` 的 `-Visibility` 参数）：

| 值 | 含义 | 适合 |
|---|---|---|
| 2 | 私有，只有自己可见 | **默认，符合"自己用不公开"** |
| 3 | 不公开列出，拿到链接可访问 | 想在另一台电脑上用，又不想出现在搜索里 |
| 1 | 仅好友可见 | 给朋友共享 |
| 0 | 公开 | 不建议 |

首次成功后把返回的 id 存下来，后续更新打同一个物品而不是新建：

```powershell
'<publishedfileid>' | Set-Content `
  "C:\Users\dengkaile\Desktop\Province Ascension Toolkit\workshop\publishedfileid.txt"
```

### 路 B：启动器自带上传（最省事，但默认公开）

启动器 → **Mods / 模组** → 选中 `Province Ascension Toolkit` → 右下 **Upload mod**（上传模组）
→ 选择 **Steam Workshop** → 填标题/简介/缩略图（`thumbnail.png` 已经放在 mod 根目录）
→ 上传。

启动器没有可见性选项，上传完是公开状态。**上传后立刻**去
`steamcommunity.com/sharedfiles/filedetails/?id=<id>` → 右侧 **Change visibility** → 改成
`Private`（或 `Unlisted`），这一步别拖。

### 上传后怎么用

工坊物品会在 `...\Steam\steamapps\workshop\content\236850\<id>`，启动器会生成
`mod/ugc_<id>.mod`。播放集里**只勾一个**：工坊版和本地版内容相同，同时启用会重复加载
同一份 `provinceview.gui` 和同名决议，`error.log` 会刷重复定义。

### 我这边已经验证过的部分

- mod 能被游戏正确加载：`logs\setup.log` 里
  `[decision.cpp:313]: Decisions loaded decisions/province_ascension_decisions.txt' #2`
  （#2 = 读到 2 条决议）
- `logs\error.log` 搜 `province_ascension` / `provinceview` / `custom_gui` 均 0 命中
- 启动器数据库里 mod 状态为 `ready_to_play`，说明 descriptor 字段合法

**没验证的部分**：上传本身（需要你的 Steam 登录）、以及工坊下载后的实际加载效果。

---

## 10. 踩坑记录（改这个 mod 之前先看）

这几条都是实测出来的，改代码时踩到会直接导致"功能不显示"或"error.log 刷屏"：

1. **EU4 脚本没有 `<` / `>` 比较运算符**
   原版 `events/decisions/missions/common` 里 `<` `>` 只出现在注释中。
   正确写法：`base_tax = 9999` 表示 `>= 9999`，`NOT = { base_tax = 9999 }` 表示 `< 9999`。
   写成 `base_tax < 9999` 不会报错，但 trigger 静默判假 —— 决议/按钮会直接消失。

2. **`common/custom_gui` 的顶层键是"类型"，不是名字**
   必须是 `custom_button = { name = 我的按钮 ... }`。
   写成 `我的按钮 = { name = 我的按钮 }` 会被静默忽略，
   `error.log` 里表现为 `Scripted button xxx hasn't been defined in common/custom_gui!`。

3. **省份级触发器不要直接写在决策的 effect 里（哪怕是内联 + hidden_effect）**
   引擎会给决策 effect 做 tooltip 预览，预览时作用域不是省份，`can_build` / `trade_goods`
   这类严格校验作用域的 trigger 会刷
   `Trigger condition set on the wrong scope: Scope.GetProvince()`（实测单次启动能刷 1~2 万条）。
   最终做法：**决策 effect 只负责触发一个隐藏事件**，
   真正的省份循环放在 `events/xxx.txt` 的 `hidden = yes` 事件的 `immediate` 里。
   隐藏事件没有 tooltip 窗口，作用域正常，实测 0 条报错。

4. **事件 namespace 必须和事件 id 前缀一致**
   `namespace = province_ascension` 时，事件 id 必须是 `province_ascension.1`；
   写成 `province_ascension_build.1` 会报
   `unknown namespace 'province_ascension_build' defined in event files`。

5. **`common/on_actions` 的文件不写 `on_actions = { }` 外壳**
   原版 `00_on_actions.txt` 顶层直接就是 `on_startup = { ... }`。
   包一层外壳会报 `Unknown effect type. Key: on_monthly_pulse`，整个钩子失效。
   正确写法：

   ```
   on_monthly_pulse = {
       events = { province_ascension.1 }
   }
   ```

   另外 `on_monthly_pulse` 是**国家作用域**、每月开局对每个国家跑一次，
   `events = { }` 里的国家事件会先检查自己的 `trigger` 再决定是否触发。

6. **汉化编码的字节陷阱（决议显示英文/键名/提示被截断的元凶）**
   汉化包的编码是 `0x10 + 低字节 + 高字节`（按 cp1252 映射）。如果某个汉字的低/高字节是：
   - `0x00`：NUL，字符串从这里截断
   - `0x0A` / `0x0D`：插入裸换行，整行被劈开
   - `0x22`：提前结束引号
   - `0x5B` / `0x5D`：`[` / `]`，文本系统当成 `[命令]` 分隔符，报
     `Malformatted string ... missmatch of []`，整条提示不显示或只显示到 `[` 之前
   - `0x5C`：反斜杠，`作`（`\O`）、`停`（`\P`）会触发
     `Illegal break character`，后面的本地化键可能整段丢失

   `tools/cn_encode.ps1` 现在会在写盘**之前**拒绝这七类字节并列出位置。改文案时用同义改写绕开：
   `工作坊→制造厂/制造所`、`会计室→会计所`、`寺庙→神庙`、`大学→书院`、`州议会→地区议会`、
   `发展→提升`、`最高级→顶级`、`无需→零消耗`、`完毕→结束`、`一轮→单轮`、`一路→全程`、`一律→全部`。

7. **点了决议没有任何反应**
   先用「建设结束」弹窗区分两种情况：
   - **有弹窗、省份没变化**：自动建设已经把能建的建满了，这是正常现象。手动决议只是补建剩下的，
     每月月初已经先跑过一轮。找一个有空建筑槽的省份、在月初之前点，或用 `cash` 补钱再看。
   - **连弹窗都没有**：决议的 `effect` 没执行。依次检查：mod 是否真的启用（`setup.log` 搜
     `Decisions loaded`）、`allow` 是否满足（`treasury = 100`）、决议是否被别的 mod 同名覆盖。
   - 注意 `country_event` 会检查目标事件的 `trigger`：`treasury` 低于 100 时
     `province_ascension.1` 不会触发，但确认弹窗仍然会出来。

- 诊断入口：`Documents\Paradox Interactive\Europa Universalis IV\logs\setup.log`
  搜 `Decisions loaded`；`logs\error.log` 搜自己的文件/关键字。

