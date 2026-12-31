**中文** · [English](README.en.md)

# 织序 · Selvedge

**一台机械织机，十二幅纹样。** 每一梭选择一张纹板，让彩线交叉或翻面。末册要求玩家在指定时刻同时穿过定位针。即使收边排得完全正确，漏掉一枚针也会卡住。

![终关织到第八步，下一梭需同时命中两枚定位针](evidence/frames/weave.png)

## 开始

使用 Godot 标准版 4.7.2 打开 [参考工程](reference/project.godot) 后按 F5，或在本目录运行 `godot --path reference`。Enter 开始，I 看图解，悬停预览，数字键 1–5 或点击纹板落梭。Z 撤销，R 重试，H 提示，M 看关卡册。界面为英文，操作卡与验收说明为中文。

首次体验可以先看 [标题](evidence/frames/cover.png)、[起手预览](evidence/frames/preview.png) 和 [错针示例](evidence/frames/miss.png)。同一关可反复尝试，成绩只保留最高星数。

## 用于出题

| 用途 | 打开 |
|---|---|
| 核对委托、发题 | [委托要求摘要](docs/ORIGINAL.md)、[原始开发题面](docs/BRIEF.md)、[独立起始工程](starter/project.godot)、[运行环境](docs/ENVIRONMENT.md) |
| 独立试玩 | [操作、目标与 100 分评分表](docs/PLAYTEST.md) |
| 验收比对 | [五条标准及 R1–R9 追溯](docs/ACCEPTANCE.md)、[参考解与最短性](docs/SOLUTIONS.md)、[运行日志](evidence/validation.log) |
| 核对交付边界 | [设计与实测改版](docs/ITERATIONS.md)、[来源与客户许可](docs/RIGHTS.md)、[文件摘要](SHA256SUMS) |

起始工程和参考工程可分别运行，均不依赖同级目录。起始工程能浏览 12 关全部 46 张纹板，选择只读出原始行号。向解题者发放起始工程和题面时，请将成品、测试答案和证据分开。

## 复核

```sh
python3 -B checks/verify.py --engine godot
python3 -B trace/trace.py
```

本地无窗口实测两个主场景各 120 帧，起始工程 76 项、参考场景 366 项断言通过。逐关最短路线合计 71 步，全部 36 星。两种实现核对 50,592 个分层状态和 78,772 条尝试转移。[全星关卡册](evidence/frames/all_patterns.png) 与 [每步线序](evidence/frames/turns.json) 可交叉检查。

证据为真实场景送入纹理前的 24 幅静态图与视口事件回放。已知 macOS 沙箱证书诊断在日志中单列。桌面窗口、外部硬件、真人评分和客户验收未实测。客户许可范围见 [RIGHTS.md](docs/RIGHTS.md)。


[独立轨迹复验](trace/README.md) 对照九个验收点重算 71 步，检查四种错误能否被拒绝。主清单为 60 项，另有复验附录清单三项。
