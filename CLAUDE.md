# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 这是什么

一个本地的 edge-tts 配音工作台，把文案批量转成「音频 + SRT 字幕」，按项目组织，专给短视频配音用。**纯命令行、纯本地**。

不要被 `edge-tts`（Python 包）误导成 Python 项目——这里**没有 Python 源码**，核心是两个 Bash 脚本，它们调用 `.venv/bin/edge-tts` 这个 CLI。没有 build / lint / 测试框架。

## 架构

```
tts          # 项目化管理命令（Bash），子命令 new / build / list
tts.sh       # 临时转单句的独立脚本（Bash），不涉及项目
.venv/       # uv 建的虚拟环境，edge-tts 装在这；脚本直接调 .venv/bin/edge-tts，不激活
projects/    # 每个子目录 = 一条视频；scripts/(输入 .txt) → output/(mp3 + srt)
```

数据流：`projects/<名>/scripts/*.txt` --(edge-tts)--> `projects/<名>/output/<同名>.mp3` + `.srt`。
文案文件名的数字前缀（`01-`、`02-`）决定顺序，靠文件名排序，没有别的顺序记录。

## 常用命令

```bash
./tts new <项目名>              # 建 projects/<名>/{scripts,output}
./tts build <项目名>            # 转该项目所有 scripts/*.txt
./tts build <项目名> -v <音色> -r +10%   # 指定音色 / 语速
./tts build <项目名> -f         # 强制重做（绕过跳过逻辑）
./tts build                     # 构建所有项目
./tts list                      # 列项目 + 进度
./tts.sh "文字" -o a.mp3 -s     # 临时单句，-s 出字幕
./tts.sh -l                     # 列中文音色

# 重建环境（换机器时）
uv venv && uv pip install edge-tts
```

验证改动：跑一遍 `./tts build <某项目> -f` 看是否正常出 mp3+srt 即可，没有自动化测试。

## 关键约定与坑（改代码前必读）

- **增量靠「mp3 是否存在」，不是内容哈希。** `build` 会跳过已有同名 mp3 的段——所以**改了文案不会自动重做**，必须 `-f`。这是**有意为之的简化**（见下方设计取舍），不是 bug，别"修"成哈希增量。
- **edge-tts 7.x 的 `--write-subtitles` 输出的就是 SRT 格式内容**（逗号毫秒、带编号、无 WEBVTT 头），所以脚本里字幕文件直接命名为 `.srt`。字幕按**句子标点**自动切分，每句一个 cue，时间轴与音频对齐。
- **Bash + 中文标点的雷:** `set -euo pipefail` 下，`$VAR，`（变量后紧跟全角标点）会被当成变量名 `VAR，` 报 unbound。**变量后接中文标点一律用 `${VAR}`**。这个坑已经踩过一次。
- **脚本靠 `BASH_SOURCE` 定位自身目录**再找 `.venv` 和 `projects/`，所以从任何 cwd 调用都能工作；移动脚本位置时 `.venv` 和 `projects/` 要跟着一起。
- 项目名、文案文件名**含中文是常态**，写循环和路径处理时注意空格/中文安全（用引号包裹）。

## 设计取舍（别违背用户的"先简单"原则）

这个项目是从复杂设计**主动砍简**到现在的形态。用户明确**不要**：元数据/manifest、内容哈希增量、音频时长记录、自动清理/生命周期、GUI/Web、把核心改写成 Python。当前只保留**项目化组织**这一个核心诉求。

加功能前先确认是否违背这个方向——倾向于**保持极简**，不要主动引入上面这些被砍掉的东西。

## 参考

更完整的上手说明、音色表、剪映导入步骤见 `README.md`（面向用户，本文件面向改代码的 AI）。
