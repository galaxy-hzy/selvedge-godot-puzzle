# 环境与复现

## 已测组合

- macOS 26.6.2、Apple Silicon arm64，Godot 标准版 `4.7.2.stable.official.ed1daf0bf`。两个独立工程均以 GDScript 编写，兼容渲染器设置为 GL Compatibility。
- 原生画布 1600 × 1000，默认窗口请求 1280 × 800。视口保持宽高比，鼠标使用场景坐标。桌面需有 Godot 支持的图形环境。
- 游戏本身只依赖上述本地 Godot。无 .NET、外部字体、插件、音乐文件、联网服务或安装脚本。综合复核另用 Python 3.9.6 标准库。无需 pip。
- 准备与当前系统匹配的标准版 Godot 可执行程序。下文以 `godot` 为命令名，实际可替换为可执行程序的绝对路径。先检查 `godot --version`。随包不分发引擎。

## 用桌面窗口试玩

以交付目录为当前目录执行下列任一命令。也可分别导入对应的 `project.godot` 后按 F5。

```sh
godot --path starter
godot --path reference
```

起始工程用左右键翻阅，用数字键选纹板，不能落梭。参考成品用 Enter 开始，I 读图解。M 选已解锁关卡，进入所选关会从该关初始状态开始。标题页的进入按钮也会重新开始所记录的关。关卡册和图解在关闭时保留未结算状态。

参考工程只在 Godot 的 `user://selvedge-v1.json` 记录数据版本、12 个最高星数与关号。未保存中途线序。已有坏档或读写失败时会提示仅本次会话有效，并保留已检测到的坏档原文。预设测试使用内存档。如需独立新档，请用单独的测试账户或隔离的 Godot 用户数据目录，避免更改现有进度。

## 运行验收

在包根目录执行。第一条适合重复复核。第二条另将真实场景生成的静态纹理、每步状态、合成成绩档输出到新的 `my-run` 目录。

```sh
python3 -B checks/verify.py --engine godot
python3 -B checks/verify.py --engine godot --capture my-run --bench
```

程序先独立计算可达状态，再运行两个主场景各 120 帧、题面浏览、全图验证和视口事件回放。遇到不一致、版本不符、未分类的错误或警告、非零退出码、脚本缺少终态标记时退出非零。最后一行应为 `PASS selvedge | unclassified_engine_diagnostics=0`。采集目录需未存在，防止覆盖以前的证据。默认复核若有随附帧则复查这些帧与状态清单。只有 `--capture` 另做真实文件写入和重开测试。`--bench` 计时 48 幅画面生成，不作帧率承诺。

也可以逐项执行。单项退出码之外还要看终态文字和引擎诊断。跨语言比对由综合脚本负责。

```sh
godot --headless --path starter --quit-after 120
godot --headless --path reference --quit-after 120
godot --headless --path starter --script res://inspect.gd
godot --headless --path reference --script res://exhaustive.gd
godot --headless --path reference --script res://replay.gd
godot --headless --path reference --script res://performance.gd
python3 -B checks/oracle.py
python3 -B checks/compose.py
```

最后一条按固定种子重演选关过程，使用已测 Python 版本最稳妥。算法核验读取固定关卡数据，对重新生成候选的随机序列没有依赖。

## 实测边界

本地使用校验过的 Godot 启动器，固定 headless，按项目隔离运行目录。测试脚本把真实的键盘、鼠标事件对象送到游戏主场景的根视口。项目以 `Image.load_svg_from_string` 生成画面，再将同一张 Image 上传为 ImageTexture。证据 PNG 保存的是这张 Image，保留 1600 × 1000 原始尺寸。临时粒子、操作系统指针、窗口合成、GPU 显示和实体输入设备未被截图覆盖。未进行真人评分、窗口人工试玩或其他系统的兼容性认证。

当前 macOS 沙箱每次引擎启动记录一次以下两行。综合脚本仅将这对完全匹配的诊断分列计数，原文保留在 [validation.log](../evidence/validation.log)。其他引擎诊断不按此例处理。游戏和测试均不发起网络请求。

```text
ERROR: Condition "ret != noErr" is true. Returning: ""
   at: get_system_ca_certificates (platform/macos/os_macos.mm:1035)
```
