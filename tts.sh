#!/usr/bin/env bash
# 简易 edge-tts 转语音脚本
# 用法:
#   ./tts.sh "要转的文字"
#   ./tts.sh "文字" -o 名字.mp3 -v zh-CN-YunxiNeural -r +20%
#   ./tts.sh -f input.txt              # 从文件读文字
#   ./tts.sh -l                        # 列出所有中文音色
#
# 选项:
#   -v 音色   默认 zh-CN-XiaoxiaoNeural
#   -o 文件名 默认 out-时间戳.mp3
#   -r 语速   例如 +20% / -10%（默认不变）
#   -f 文件   从文本文件读取内容
#   -s        同时生成同名字幕 .srt（剪映/CapCut/PR 可直接导入）
#   -l        列出中文音色后退出
#   -h        显示帮助

set -euo pipefail

# 脚本所在目录，保证在任何地方调用都能找到 .venv
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EDGE="$DIR/.venv/bin/edge-tts"

VOICE="zh-CN-XiaoxiaoNeural"
OUT=""
RATE=""
TEXT=""
FROM_FILE=""
SUBS=""

usage() { sed -n '2,20p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0; }

# 第一个非选项参数当作文字
if [[ "${1:-}" != "" && "${1:0:1}" != "-" ]]; then
  TEXT="$1"; shift
fi

while [[ $# -gt 0 ]]; do
  case "$1" in
    -v) VOICE="$2"; shift 2;;
    -o) OUT="$2"; shift 2;;
    -r) RATE="$2"; shift 2;;
    -f) FROM_FILE="$2"; shift 2;;
    -s) SUBS="yes"; shift;;
    -l) "$EDGE" --list-voices | grep zh-CN; exit 0;;
    -h|--help) usage;;
    *) echo "未知选项: $1" >&2; exit 1;;
  esac
done

# 从文件读文字
if [[ -n "$FROM_FILE" ]]; then
  TEXT="$(cat "$FROM_FILE")"
fi

if [[ -z "$TEXT" ]]; then
  echo "错误: 没有提供文字。用法: ./tts.sh \"要转的文字\"  （-h 看帮助）" >&2
  exit 1
fi

# 默认输出名带时间戳，避免覆盖
if [[ -z "$OUT" ]]; then
  OUT="out-$(date +%Y%m%d-%H%M%S).mp3"
fi

# 组装参数
ARGS=(--voice "$VOICE" --text "$TEXT" --write-media "$OUT")
[[ -n "$RATE" ]] && ARGS+=(--rate="$RATE")
[[ -n "$SUBS" ]] && ARGS+=(--write-subtitles "${OUT%.mp3}.srt")

"$EDGE" "${ARGS[@]}"

echo "✅ 已生成: $DIR/$OUT"
[[ -n "$SUBS" ]] && echo "📝 字幕:   $DIR/${OUT%.mp3}.srt"
