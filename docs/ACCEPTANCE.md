# 验收与证据对照

## 先按委托五条核对

| 委托条款 | 交付位置与复核方法 | 达标条件与当前证据 |
|---|---|---|
| A1 完整题目 | [委托要求摘要](ORIGINAL.md)、[开发题面](BRIEF.md)、[环境](ENVIRONMENT.md)、`starter/`、`reference/`。分别运行两个工程。 | 1 道困难解谜题。起始工程独立显示 12 关、46 张纹板，不能游玩整局。参考工程可独立通关。两个目录中关卡和绘图基础文件逐字节一致。 |
| A2 运行与可玩 | `godot --path reference`。新档依次 Enter、1、2。在关卡册选第 1 关可重试。 | 初始 1/4 匹配，第一梭 2/4，第二梭 4/4，2 步 3 星解锁下一关。自动场景回放覆盖全部 12 关。参看 [起手](../evidence/frames/first_move.png)、[结算](../evidence/frames/sealed.png)。图形窗口仍需接收端实机核验。 |
| A3 两种验收材料 | 运行 `python3 -B checks/verify.py --engine godot`，另按 [PLAYTEST.md](PLAYTEST.md) 独立操作。 | 自动项退出码 0、有 PASS 行、无未分类诊断。实测起始工程 76 项、参考场景 366 项通过。另附 100 分试玩量表，建议 85 分且无阻断项，未预填人工分数。 |
| A4 可追溯条件 | 依下表核对 R1–R9 和 [路线证明](SOLUTIONS.md)。 | 每条都有输入、可观察结果和证据。终关 8 步假捷径第 3 步即停，真正最短解 12 步。 |
| A5 来源与权利 | [RIGHTS.md](RIGHTS.md) 对照文件和 `SHA256SUMS`。 | 核对来源清单、运行工具及排除项。本单客户获非独占的训练、评测和改写加工许可。 |

## 从题面追到实现与可观察结果

所有 CASE 标签见 [validation.log](../evidence/validation.log)。路径相对包根目录。数字串表示按键顺序，每一位一键。各关默认从该关初始局面起算。

| 规格 | 代码与回放 | 可重复操作及通过值 | 对应证据 |
|---|---|---|---|
| R1 入口与读图 | 两个 `main.tscn`，`starter/inspect.gd`，CASE navigation | 均启动 120 帧，返回 0。起始工程右方向键循环 12 关后回到首关，点上一关到 12，选 3 仅切换解读。参考工程 I、右方向、3、Enter 返回标题。 | [工作台](../evidence/frames/starter.png)、[图解](../evidence/frames/guide03.png) |
| R2 输入与翻面 | `reference/main.gd`、`loom.gd`。CASE inputs、signed_rows、campaign | 悬停第 1 张不落梭，左右键能换预览，Enter 执行。第 5 关按 3 得 [1,2,4,-3]，退格恢复。71 次最短回放结果皆等于预览，另与独立程序逐行比较。 | [预览](../evidence/frames/preview.png)、[翻面](../evidence/frames/flips.png)、[逐步记录](../evidence/frames/turns.json) |
| R3a 用尽与胜利 | CASE limits_hint_and_rewind、two_stars | 第 1 关按 333 卡在上限 3，继续输入不增加。第 4 关按 121323 在第 6 步恰好达标，2 星。 | [耗尽](../evidence/frames/spent.png)、[压线过关](../evidence/frames/over_par.png) |
| R3b 身份与朝向 | CASE face_guard | 第 6 关按 132123，绝对值与目标相同，仍有 3 根线朝向错误。显示 2/5 且不得解锁。 | [错面](../evidence/frames/wrong_faces.png) |
| R3c 定位针优先 | CASE first_pin、terminal_trap | 第 9 关 113 卡住，Z 退回两步已织状态。终关 14125423 实际只接受 141，因第 3 步第 5 行应为 +6，实际为 -3。终关正解第 6 步同时满足第 2、5 行。 | [预警](../evidence/frames/pin_preview.png)、[卡住](../evidence/frames/miss.png)、[双针](../evidence/frames/paired_pins.png) |
| R4 撤销与回看 | CASE inputs、limits_hint_and_rewind、campaign | 右键、Z、退格各撤回一梭。333 后点第 1 个已织步骤，回到零步。结算点 VIEW WEAVE，按数字不变，Enter 返回。 | [回看终关](../evidence/frames/brocade.png) |
| R5 难度和有解 | `checks/oracle.py`、`reference/exhaustive.gd`、`checks/compose.py` | 两种实现的分层状态数量、尝试转移数、最短后缀摘要逐关一致。12 条唯一最短解合计 71 步。固定种子重建关卡 12/12 一致。 | [搜索](../evidence/search.json)、[选关](../evidence/composition.log) |
| R6 提示 | `reference/loom.gd` 中 route、hint。CASE terminal_trap、limits_hint_and_rewind | 首关 333 后 H 建议回退 3 步并按 1。终关开局 H 显示 3，剩 12 步，线序未变。对 50,592 个合法分层状态比较最短后缀或无解标志。 | [死路提示](../evidence/frames/rewind_hint.png)、[终关提示](../evidence/frames/final_hint.png) |
| R7 成绩和保存 | `reference/folio.gd`，CASE navigation、progress | 新档点第 2 关不可进，提示后通关得 1 星。第 4 关 6 步得 2 星，5 步得 3 星。打满后第 7 关提示重玩只得 1 星，最高仍为 3。11 条坏档输入被拒，合成档重开后一致。 | [锁定](../evidence/frames/locked.png)、[全星](../evidence/frames/all_patterns.png)、[合成存档](../evidence/frames/progress-fixture.json) |
| R8 可复验 | `checks/verify.py`、`reference/replay.gd` 与 [试玩表](PLAYTEST.md) | 10 组场景行为，127 个按键、43 个指针事件。加 `--capture` 产出 24 幅 1600 × 1000 PNG、71 条主线记录及合成成绩档。 | [复核日志](../evidence/validation.log)、[改版记录](ITERATIONS.md) |
| R9 来源 | [来源说明](RIGHTS.md)、`SHA256SUMS` | 文件逐一匹配，核对原文、原创部分与独立工具边界。核对授权对象与用途。 | 工程内无引擎包、外部素材、真实玩家档或外部服务配置。 |

## 判读限制

50,592 是在未错针且尚未提前停局的前提下，按关号、已走步数、带正反的线序去重所得的状态数，含合法终态。78,772 是从可操作状态尝试的纹板转移，含 3,791 条立即错针的转移。回放里的 71 步只统计标准通关路线，预览、错误用例、低分重试、菜单输入另计。

日志中单列已知的 macOS 证书诊断，详情见 [环境说明](ENVIRONMENT.md)。录像、真人反馈、GPU 截图、客户签收与授权生效均不在这些测试结果之内。
