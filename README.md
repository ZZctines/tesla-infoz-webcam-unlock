# Tesla INFOZ 摄像头全放开（车端字节补丁）

Tesla Model 3 / Y **Intel MCU（INFOZ 2026.26.200.11，x86_64）** 上任说中国区账号被禁用的
远程摄像头相关能力，全部通过 **二进制字节补丁** 解锁：

- 实时摄像头 / 车内自拍 / 远程拍照
- 行车记录仪查看器（手机看短片）
- 哨兵预览
- 召唤画面

**没有改任何 DataValue / ConfigValue**，只改 3 个 ELF 的判定函数入口，让它们恒返回 `true`。

---

## 适用范围

| 项 | 值 |
|---|---|
| 固件 | `2026.26.200.11`（INFOZ / Intel MCU / x86_64） |
| 车型 | Model 3 / Y 前排蓝牙 BTQC6595（Intel MCU） |
| 车端修改 | 3 个文件，34 处 5 字节补丁 + 2 个状态文件 |

> 其它固件的文件名相同但**偏移不同**，不要直接套用；每个文件的基线 SHA 见下。

---

## 改什么

| 文件 | 处数 | 新字节 |
|---|---|---|
| `/usr/tesla/UI/lib/libQtCarGUI.so.1.0.0` | 12（11 true + 1 false） | `b0 01 c3 90 90` / `b0 00 c3 90 90` |
| `/usr/tesla/UI/lib/libQtCarVAPI.so.1.0.0` | 11（10 true + 1 false） | `b0 01 c3 90 90` / `b0 00 c3 90 90` |
| `/usr/tesla/UI/bin/QtCarServer` | 11（10 true + 1 false） | `b0 01 c3 90 90` / `b0 00 c3 90 90` |

- `b0 01 c3 90 90` = `mov al,1 ; ret ; nop ; nop` → **恒 true**（能力放开，共 31 处）
- `b0 00 c3 90 90` = `mov al,0 ; ret ; nop ; nop` → **恒 false**（取消限制，共 3 处）

### ⚠ `webcamInteriorOnlyMode` 必须恒 false（不是 true）

原版是「**仅内舱**」限制开关，只在 **JP 返回 true**（`cmp dword, 0x4a50` = `"JP"`），
CN 等其它地区原版就是 false（= 不限区域）。

三处都改成 **`b0 00 c3 90 90` 恒 false**：
- GUI `63914576` (VA `0x3CF5250`)
- VAPI `7613008` (VA `0x743A50`)
- QCS `12733712` (VA `0xC25D10`)

（若误写成 `b0 01`，等于把车机当成日本区「只准看车内」，多视角/哨兵预览全没了。）

**为什么是 3 个库**：摄像头能力判断在 3 个文件里各有一份独立实现，互不共用：

- `libQtCarGUI.so` — 车机界面：设置页开关、文案、哨兵预览
- `QtCarServer` — 手机请求的放行判定（`WebcamCommandHandler::checkWebcamAllowed`）
- `libQtCarVAPI.so` — 上报给手机的能力值（`webcam_supported` 等）

只改 GUI 的话车机界面放行，但手机点进去仍是「车辆禁用了远程摄像头访问」。

**还有第二层**：`dashcam-server` 每次请求都用 `os.Stat` 检查
`/tmp/dashcam/remote_dashcam_enabled`，不建这个文件短片仍会被判禁用。

### 基线 SHA-256（打补丁前的原厂文件）

| 文件 | SHA-256 |
|---|---|
| `libQtCarGUI.so.1.0.0` | `dc5f69d569ba7d574d623d064c58607cde6e4dbe88482c1c5c64b9a9e6cc03d8` |
| `libQtCarVAPI.so.1.0.0` | `9a2649c50874d6e27fdcc5686c0e4788ba2556fd5c3a86588eec34493545f299` |
| `QtCarServer` | `aeea4df4e908aed0c539cfdf6fa5e1b7f9ca78fbe54fd9483b806cd5b555dce2` |

---

## 目录

```
car/cam-patch-points.csv    34 个补丁点（file_offset, library, function, va, orig_bytes, batch）
car/cam-patch-dd.sh         车端 dd 脚本（设置 G/CG S/CS V/CV 后 bash 执行）
docs/摄像头车端改动总整理-2026.26.200.11.txt   完整说明（含每个函数、偏移、拒绝原因等）
```

---

## 用法（车端 root shell）

前提：车机已有 root shell（例如 USB 启动的反向隧道）。

```sh
# 1) 确认挂载（bind 到 /var/car-menu 的副本）还在
awk '$5=="/usr/tesla/UI/lib/libQtCarGUI.so.1.0.0" || $5=="/usr/tesla/UI/bin/QtCarServer" || $5=="/usr/tesla/UI/lib/libQtCarVAPI.so.1.0.0"' /proc/self/mountinfo

# 2) 设置 3 个目标文件路径，然后执行 dd 脚本（34 处）
G=/usr/tesla/UI/lib/libQtCarGUI.so.1.0.0
V=/usr/tesla/UI/lib/libQtCarVAPI.so.1.0.0
S=/usr/tesla/UI/bin/QtCarServer
# 注意：dd 要打到「挂载点上」的那份（即 /var/car-menu 下的副本），不是只读原厂文件
CG=/var/car-menu/libGUI.patch
CV=/var/car-menu/libVAPI.patch
CS=/var/car-menu/QtCarServer.patch
bash car/cam-patch-dd.sh

# 3) 建两个状态文件（/tmp 重启清空，每次开机要重建）
mkdir -p /tmp/dashcam
printf '\n' > /tmp/dashcam/remote_dashcam_enabled
printf '\n' > /tmp/dashcam/remote_photobooth_enabled
chmod 770 /tmp/dashcam/remote_dashcam_enabled /tmp/dashcam/remote_photobooth_enabled
chown tesla:tesla /tmp/dashcam/remote_dashcam_enabled /tmp/dashcam/remote_photobooth_enabled

# 4) 重启相关服务
sv restart qtcar / qtcar-carserver / qtcar-vehicle
#  ⚠ QtCarServer 的服务名是 qtcar-carserver（不是 qtcar-server）
```

### 回读校验

```sh
# 31 处 true 应为 b001c39090；3 处 interiorOnly 应为 b000c39090
sh car/cam-verify.sh      # 输出 OK=34 BAD=0
```

或手工抽查：

```sh
for off in 63913936 63964320 63964368 63912960 63867408 63869424; do
  printf 'GUI %s: ' "$off"; od -An -tx1 -j "$off" -N 5 "$CG" | tr -d ' \n'; echo
done
# 期望 b001c39090
printf 'GUI 63914576 (interiorOnly): '; od -An -tx1 -j 63914576 -N 5 "$CG" | tr -d ' \n'; echo
# 期望 b000c39090
```

---

## 解锁了什么

- **实时摄像头**（`webcamSupportsSummon` / `webcamInteriorOnlyMode`=false 取消仅内舱 / `webcamSupportsSelfie`）
- **车内自拍**（`isCabinCameraEnabled` 等）
- **远程拍照**（`remotePhotoboothEnabled`）
- **哨兵预览**（`hasSentryPreviewsFeature` / `hasSentryPreviewsEnabled`）
- **行车记录仪查看器**（`hasMobileDashcamViewer` / `mobileDashcamViewerEnabled`）

完整 34 点逐项说明（函数名 / VA / 原字节 / 批次）见 `car/cam-patch-points.csv` 与
`docs/摄像头车端改动总整理-2026.26.200.11.txt`。

---

## 已知限制

- **`webcamEnabled` 没改**：保留 `GUI_mobileAccessEnabled` 和 `GUI_mobileCameraAccessEnabled`
  两个真实开关，用户在车机上仍可真正关闭。
- **`CD_displayState` / `GUI_sentryModeState` 仍会影响实时直播**（不影响短片）：
  `checkWebcamAllowed` 会检查非 P 挡、哨兵状态、displayState 允许集、serviceMode。
- **`/tmp/dashcam` 两个状态文件重启后消失**，需开机脚本重建（脚本放在 `/var/car-menu` 下，不改系统文件）。
- **车端补丁只解决车端**：手机 App 端中国区账号仍被 `getIsCNUser` 门控，需要另做 App 侧补丁。

---

## 说明

- 仅适用于 `2026.26.200.11` INFOZ x86_64。
- 所有改动都在 `/var` 布局 + bind，**不改只读根分区**，重启即失效。
- 不提供任何服务端、第三方固件修改或联网功能。
