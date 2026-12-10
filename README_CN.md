# ZurgPassive 安装说明（中文）

**Stray 菌克无害化模组 v3.1.0 · 作者：WorkBuddy AI**

效果：菌克照常生成、照常站在地上、照常被紫外线灯杀死，但**再也无法锁定、碰撞或抓住主角猫**。
不改任何游戏文件，全部在运行时生效。

---

## 一、先搞清楚两个路径

```
<Stray>  = 你的游戏根目录，例如 D:\SteamLibrary\steamapps\common\Stray
<Win64>  = <Stray>\Hk_project\Binaries\Win64
Mods目录 = <Win64>\ue4ss\Mods
```

---

## 二、前置条件（缺一不可）

### 1. UE4SS 4.0.0-39（experimental 版）

从 GitHub 官方仓库 `UE4SS-RE/RE-UE4SS` 的 `experimental-latest` 发行版下载，解压后把这几样放进 `<Win64>`：

```
<Win64>\dwmapi.dll
<Win64>\ue4ss\UE4SS.dll
<Win64>\ue4ss\UE4SS-settings.ini
<Win64>\ue4ss\Mods\
```

> 用「完整包」的话这一步可跳过，里面已经带好了 UE4SS。

### 2. 主程序必须是脱壳版本（关键）

Steam 零售版 Stray 的主程序被 **SteamStub 加密**（`.text` 段熵值 = 8.000，纯密文，且存在 `.bind` 节）。
UE4SS 靠扫描可执行文件里的引擎特征码来定位 `GUObjectArray`，代码段是密文时**所有扫描全部失败**，Lua 虚拟机压根起不来。

这不是本 mod 的问题，也不是换个 UE4SS 版本能解决的——v3.0.1 和 v4.0.0-39 本机都实测过，加密版全失败、脱壳版全成功。

所以：**请自行准备脱壳的 `Stray-Win64-Shipping.exe`**。本 mod 不附带任何游戏文件。
请先备份原文件；`steam_api64.dll` 千万别动，成就走的是它。

### 3. 强制引擎版本

打开 `<Win64>\ue4ss\UE4SS-settings.ini`，改成：

```ini
[EngineVersionOverride]
MajorVersion = 4
MinorVersion = 27
```

留空是「模组完全不工作」的第一大原因。

---

## 三、安装（三步）

### 第 1 步：放模组

把压缩包里的 `ZurgPassive` 文件夹整个复制到 `Mods目录` 下，最终结构：

```
<Win64>\ue4ss\Mods\ZurgPassive\scripts\main.lua
```

### 第 2 步：登记

在 `<Win64>\ue4ss\Mods\mods.txt` 末尾加一行（或直接用压缩包里的 `mods.txt` 覆盖）：

```
ZurgPassive : 1
```

### 第 3 步：进游戏验证

启动游戏，打开 `<Win64>\ue4ss\UE4SS.log`，应当出现：

```
[ZurgPassive] ==================================================
[ZurgPassive]  ZurgPassive v3.1.0 loaded
```

进入有菌克的关卡后，还会出现：

```
[ZurgPassive] Zurg class detected: BP_ZurgPawnSlave_C
[ZurgPassive] ACTIVE -- the cat can no longer be grabbed
```

看不到 `loaded` → 模组没起来。回去查第 1 条（`dwmapi.dll` 真在 `<Win64>` 里吗）和第 3 条（引擎版本覆盖填了吗）。

---

## 四、游戏内快捷键

| 按键 | 作用 |
|---|---|
| `F7` | 实时开关模组 |
| `F9` | 额外冻结菌克 Tick（更强；部分追逐桥段依赖菌克继续移动，默认别开） |

---

## 五、成就说明

- **躲猫猫（Catch Me If You Can）**：追逐战全程不被打到。抓取链路已被碰撞层切断，条件自然成立。
- **和平主义者（Pacifist）**：不击杀任何菌克。本 mod 不碰生命值、不碰伤害、不碰死亡逻辑、不销毁 Actor，紫外线灯照常能杀菌克。

`steam_api64.dll` 完全未动，成就提交不受影响。

---

## 六、卸载

1. 删除 `<Win64>\ue4ss\Mods\ZurgPassive\`
2. 从 `mods.txt` 里去掉 `ZurgPassive : 1`
3. 要连 UE4SS 一起清掉：删掉 `<Win64>\ue4ss\` 和 `<Win64>\dwmapi.dll`，再用备份还原 `Stray-Win64-Shipping.exe`

---

## 七、技术摘要（为什么这么写）

每个菌克每 3 秒做两件事：

1. `RootComponent:SetCollisionResponseToChannel(ECC_Pawn, Ignore)` —— 切断与任何 Pawn 的接触事件，抓取/攻击判定失去触发源；世界几何碰撞保留，所以菌克不会坠图被引擎销毁。
2. `m_initialSwarmState = 14`（`EZurgState::ZurgState_None`）—— 枚举字段，底层 uint8，写入安全，抑制蜂群自行进入 `Chasing` / `Attacking`。

**刻意不做的**：写 `LockedOnThisTarget`(@0x0520) 或 `AttackTargetActor`(@0x06D8)。
这两个在 UE4.27 上是 `TObjectPtr`（`FObjectPtrProperty`），UE4SS 4.0.0-39 支持不完整，通过 Lua 读写会**直接崩溃进程**（开发期间复现两次，崩溃转储留档）。
因此本 mod 里对象指针字段的访问是 **0 次**。

以上字段名与偏移全部来自运行中的真实属性转储，不是推测。
