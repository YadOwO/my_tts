# edge-tts 配音工作台

用微软 Edge 的在线 TTS，把文案批量转成**音频 + SRT 字幕**，按项目组织，专为短视频配音设计。

## 是什么

- 🎙️ 文字转语音，中文音色自然
- 📝 同步生成 SRT 字幕，**时间轴和音频完全对齐**（不是事后识别，不会错字）
- 📁 按「项目」组织，一条视频一个项目，文案和产物各归各位
- 🖥️ 纯命令行、纯本地，不联网账号、不要 API key

## 环境

已用 [uv](https://github.com/astral-sh/uv) 建好独立虚拟环境（`.venv/`），edge-tts 装在里面，**不污染系统 Python**。脚本会自动调用 `.venv`，无需手动激活。

如果在新机器上重建环境：

```bash
uv venv
uv pip install edge-tts
```

## 目录结构

```
edge_tts/
├── tts                 # 项目化管理命令（主力）
├── tts.sh              # 临时转单句的快捷脚本
├── .venv/              # 虚拟环境（edge-tts 装在这）
└── projects/           # 所有视频项目
    └── 项目名/
        ├── scripts/    # 文案输入：一段一个 .txt，文件名带数字前缀定顺序
        └── output/     # 产物：mp3 + srt 成对，文件名与文案同名
```

## 快速上手（3 步）

```bash
cd /Users/yado/aaa-gogogo/edge_tts

# ① 新视频开个项目
./tts new 我的视频

# ② 把文案存进 projects/我的视频/scripts/，数字前缀决定顺序：
#    01-开场.txt   02-正文.txt   03-结尾.txt

# ③ 构建（音频 + 字幕一起出）
./tts build 我的视频
```

产物在 `projects/我的视频/output/`，拖进剪映即可。

> 💡 **写文案多用句号断句**——edge-tts 按句子标点切分字幕，断句越清楚，屏幕上的字幕块越短越好读。

## 命令速查

### 项目管理 `./tts`

| 命令 | 作用 |
|---|---|
| `./tts new <项目名>` | 新建项目骨架 |
| `./tts build <项目名>` | 构建单个项目 |
| `./tts build <项目名> -v <音色>` | 指定音色 |
| `./tts build <项目名> -r +10%` | 调语速（`+` 加快 / `-` 减慢） |
| `./tts build <项目名> -f` | **强制重做**（改了文案必须用，见下方注意） |
| `./tts build` | 构建所有项目 |
| `./tts list` | 列出所有项目和进度 |
| `./tts help` | 帮助 |

### 临时单句 `./tts.sh`（不建项目，随手转一句）

```bash
./tts.sh "要转的文字"                       # 出 out-时间戳.mp3
./tts.sh "文字" -o hello.mp3 -s             # 自定义名 + 出字幕
./tts.sh -f input.txt -o long.mp3 -s        # 从文件读长文
./tts.sh -l                                 # 列出中文音色
./tts.sh -h                                 # 帮助
```

## ⚠️ 重要：改了文案要加 `-f`

为避免重复合成，**已有同名 mp3 的会被跳过**。所以你**修改了文案后，普通 `build` 不会重做**——必须用 `-f` 强制，或先手动删掉那段旧 mp3。

```bash
./tts build 我的视频 -f      # 改过文案后这样重做
```

## 常用中文音色

| 音色 ID | 特点 |
|---|---|
| `zh-CN-XiaoxiaoNeural` | 女声，温柔自然（**默认**） |
| `zh-CN-XiaoyiNeural` | 女声，活泼 |
| `zh-CN-YunxiNeural` | 男声，活泼 |
| `zh-CN-YunyangNeural` | 男声，新闻播报感 |
| `zh-CN-YunjianNeural` | 男声，浑厚 |
| `zh-CN-liaoning-XiaobeiNeural` | 女声，东北口音 |
| `zh-CN-shaanxi-XiaoniNeural` | 女声，陕西口音 |

看全部：`./tts.sh -l`

## 导入剪映 / CapCut

1. 把 `output/xxx.mp3` 拖到时间轴
2. **字幕 → 本地字幕（导入字幕）** → 选同名的 `xxx.srt`
3. 时间轴自动对齐，字幕样式随意调

> SRT 是合成时直接生成的，时间戳准、零错字，比剪映"识别字幕"靠谱。
