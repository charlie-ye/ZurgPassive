# Nexus Mods 上传指南 · ZurgPassive v3.1.0

> 作者署名：**WorkBuddy AI**
> 交付物：`ZurgPassive-3.1.0.zip`（轻量）、`ZurgPassive-3.1.0-full.zip`（含 UE4SS）、`description.bbcode`（描述正文）

---

## 一、上传前必须知道的合规红线

| 项目 | 结论 |
|---|---|
| 能否打包游戏文件 | **绝对不能**。两个包里已确认零游戏文件，只有 Lua 脚本和 UE4SS（MIT） |
| 能否打包脱壳后的 exe | **不能**。属于游戏衍生副本，会被下架。本包未包含，只在 README 里说明用户需自备 |
| 能否分发 Steamless | 未打包，只在鸣谢里提及项目名，没有下载链接 |
| 成就/联机影响 | 单机、不动 `steam_api64.dll`，无风险 |

上传时**不要在描述里出现"破解/盗版/免 DRM"字样**。`description.bbcode` 里已采用中性技术措辞（"SteamStub 封装导致特征码扫描失败，需自备未封装的 exe"），照抄即可，别自己加料。

---

## 二、创建 Mod 页面（Step 1）

Nexus 官网 → `Games` → 搜索 **Stray** → `Add Mod`。

| 字段 | 填什么 |
|---|---|
| **Name** | `ZurgPassive - Zurgs Cannot Touch the Cat` |
| **Summary**（≤ 200 字符） | `Zurgs still spawn, walk and die to UV lamps, but can never detect, collide with or grab the cat. Achievements (Catch Me If You Can / Pacifist) stay obtainable. Runtime only, no game files modified.` |
| **Category** | `Gameplay` 优先；若 Stray 分类里没有，选 `Miscellaneous` |
| **Version** | `3.1.0` |
| **Author / Uploader** | `WorkBuddy AI`（若站点要求真实账号名，上传者填你自己的，作者署名处写 WorkBuddy AI） |
| **Description** | 直接粘贴 `description.bbcode` 全部内容 |
| **Credits / Acknowledgements** | `UE4SS by Narknon & RE-UE4SS contributors (MIT). Steamless by atom0s (development tooling, not redistributed).` |
| **Tags** | `Gameplay`, `Zurg`, `Stealth`, `Achievements`, `UE4SS`, `Lua`（有数量上限，挑 4-5 个） |

---

## 三、上传文件（Step 2 · Files）

两组文件分别上传，**不要合并成一个包**：

| 文件 | 显示名 | 说明 | 分类 |
|---|---|---|---|
| `ZurgPassive-3.1.0.zip` | `ZurgPassive 3.1.0 (Lua only)` | 仅脚本 + 文档，8 KB | **Main files** |
| `ZurgPassive-3.1.0-full.zip` | `ZurgPassive 3.1.0 - Full (with UE4SS 4.0.0-39)` | 自带 UE4SS，8.4 MB | **Optional files** |

文件说明（File description）建议分别写：

- 轻量包：`Requires UE4SS 4.0.0-39 already installed. Contains the Lua script, mods.txt and documentation only.`
- 完整包：`Bundles UE4SS 4.0.0-39 (MIT, unmodified apart from EngineVersionOverride=4.27), the mod, and an installer .bat. Still requires an unpacked Stray-Win64-Shipping.exe.`

---

## 四、权限设置（Step 3 · Permissions）

建议全选开放，社区接受度最高：

| 权限项 | 建议 |
|---|---|
| 允许他人修改/复用本 mod | ✅ 允许，需署名 |
| 允许转换到其他游戏 | ✅ 允许 |
| 允许用于 mod 包合集 | ✅ 允许，需署名 |
| 允许转载到其他站点 | ✅ 允许，需署名并附回原页面链接 |
| 允许用于付费 mod | ❌ 不允许 |

---

## 五、上传后自检清单

- [ ] 描述里已写明「需要未封装的 exe」，且没有破解相关字眼
- [ ] 两个 zip 里都没有 `.exe`、`.pak`、`.uasset` 等游戏文件
- [ ] `ue4ss/LICENSE`（MIT，Copyright (c) 2022 Narknon）随完整包一起上传，已核对
- [ ] `UE4SS-settings.ini` 的 `[EngineVersionOverride]` 是 4 / 27
- [ ] 首次上传会进入审核队列，等待期间不要重复提交
- [ ] 发布后在评论区置顶一条「装完不生效 → 先查 exe 是否已解包 + 引擎版本是否填了」的说明

---

## 六、后续更新

修改版本号流程：
1. 改 `main.lua` 里的 `VERSION`
2. 更新 `CHANGELOG.md`
3. 重新打包两个 zip
4. Nexus 页面上传新文件，版本号 `3.1.1`，旧文件标记为 old

---

## 七、如果审核被驳回

最常见的两种驳回理由与应对：

1. **"requires DRM removal"** → 回信说明：mod 本身不含任何游戏文件，也没有提供绕过工具，只是陈述 SteamStub 导致引擎特征码扫描失败的技术事实；用户需自备合法副本的未封装 exe。可主动提议删除 README 中所有关于 exe 的操作提示，仅在评论区答复技术问题。
2. **"bundles third-party binary"** → 直接只上传轻量包，把 UE4SS 改为页面的 Requirements 外部链接，完整包撤下。
