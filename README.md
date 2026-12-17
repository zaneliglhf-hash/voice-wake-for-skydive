<p align="center"><strong>简体中文</strong> &nbsp; | &nbsp; <a href="README.en.md">English</a></p>

![Jarvis? 把你的 Skydive 变成贾维斯。右侧仪表由随附提示音的波形绘制。](assets/cover.png)

# 喊一声 Jarvis，让 Mac 听你说话

看《钢铁侠》的时候，我一直觉得托尼最让人羡慕的地方，是他喊一声贾维斯，手里的活儿就不用停。

直到有一天，我躺在床上，发现自己离这个梦想只差两米。

**麦克风按钮在两米外的书桌上。**

于是有了这个小工具。给 Mac 上的 ChatGPT Skydive 起个名字，喊它一声，就能让它打开语音。你可以继续窝在被子里。

> **你**　Jarvis？<br>
> **Mac**　[嗯——](assets/chime.wav)<br>
> **Skydive**　显示 `Listening`<br>
> **你**　帮我打开计算器，算算我还要攒多少年才能买一套战甲。

刚开始可以先说「打开计算器」。战甲的事，等工资到账再聊。

[安装](#setup) · [换个名字和声音](#sound) · [排查问题](#help) · [安全与卸载](SECURITY.md) · [查看全部 Swift 源码](Sources/SkydiveVoice.swift)

## 从一句 Jarvis 到开始听

![macOS 语音控制识别 Jarvis，快捷指令打开启动器，启动器请求 Start Voice，等 Listening 再开口](assets/voice-path.svg)

Mac 自带的「语音控制」负责听名字。「快捷指令」叫醒这个小启动器。启动器核验 Skydive 的签名，检查会话菜单，必要时点一次 **Start Voice**，然后退出。无需另装唤醒词模型，也无需 API Key。

**提示音响起后，看一眼 Listening。** 快捷指令可以在启动请求后播放声音，连接语音还需要一点时间。就算启动失败，提示音也可能响。用完点 **Stop**，后台听取也会消耗用量。

<a id="setup"></a>
## 把贾维斯请进 Mac

先确认你用的是 **macOS 26 或更高版本**，已经登录 Mac 版 ChatGPT，并且能手动在 Skydive 里开始语音。找不到入口，先看 [OpenAI 的可用范围和设置说明](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)。本项目依赖现有权限和账号资格。

> **在安静、可信的环境里试。** 附近的人或视频里的声音也可能触发命令。Skydive 在获准后能看屏幕、操作电脑。测试时关掉敏感窗口，留意它的操作。这个口令不能验证身份，也不能唤醒睡眠中的 Mac 或解锁屏幕。

### 1. 在自己的 Mac 上构建

需要 Apple 命令行工具。没有的话先在终端运行 `xcode-select --install`，安装完成后继续。可先读一遍 [构建脚本](build.sh) 和 [启动器源码](Sources/SkydiveVoice.swift)。

```sh
git clone https://github.com/zaneliglhf-hash/voice-wake-for-skydive.git
cd voice-wake-for-skydive
./build.sh
open .
```

也可以点 GitHub 的 **Code → Download ZIP**，解压后在该目录运行 `sh build.sh`。打开新生成的 `build.随机字符` 文件夹，把 **Jarvis for Skydive.app** 拖进个人「应用程序」文件夹。先放好再授权。每次构建会生成一个新目录，旧版会保留。

### 2. 给它点菜单的权限

打开 **系统设置 → 隐私与安全性 → 辅助功能**，点「＋」，选中刚放好的 **Jarvis for Skydive.app** 并启用。此权限范围较广，请只授权自己审阅并构建的版本。Skydive 本身的麦克风等权限由官方应用单独申请。

双击启动器试一次。**这一步会实际请求开麦。** 看到 Listening 后点 Stop。启动器没有主窗口，完成就退出。

### 3. 接上快捷指令

打开「快捷指令」，新建一条名为 **Skydive** 的快捷指令。添加「打开 App」，选择 **Jarvis for Skydive**。先点运行，确认能进入语音，再点 Stop。不要用「打开文件」去打开隐藏的 Skydive.app。

### 4. 取个名字

去 **系统设置 → 辅助功能（或无障碍）→ 语音控制**，开启后选「命令」，在当前识别语言下点「＋」。按下表填写，保存后保持 Mac 清醒、解锁、联网。

| 设置项 | 填什么 |
| --- | --- |
| 当我说 | `Jarvis` |
| 当使用 | 任意 App |
| 执行 | 运行快捷指令 → Skydive |

正常说一句英文 **Jarvis**。不必加 Hey。看到 Listening，就可以交代任务了。经常切换识别语言的话，在每种语言下分别添加。参见 [Apple 的自定义命令指南](https://support.apple.com/zh-cn/guide/mac-help/mchl9899c8a5/27/mac/27)。

<a id="sound"></a>
## 给它换个性格

改「当我说」就能改名。比如「星期五」。如果你每周五都会开例会，建议再想想。

想听见那声「嗯」？把 [chime.wav](assets/chime.wav) 存到一个不会挪动的位置，把快捷指令按下面的顺序排好。

**打开 App → 无 → 文件（选中 chime.wav）→ 播放声音 → 无**

也可以自己录一句「在呢」，或换成有权使用的音频。只想安静开麦，保留「打开 App」即可。公开版附带纯电子音，不含电影对白。

<a id="help"></a>
## 贾维斯今天没上班？

| 现象 | 先试这一招 |
| --- | --- |
| 喊了没反应 | 说「显示编号」或 “Show numbers” 验证系统在听。核对输入设备、命令语言和勾选状态。 |
| 普通谈话变成了文字 | 试试「命令模式」或 “Command mode”。语音控制也支持听写。 |
| 有声音，没开麦 | 单独运行快捷指令，再查看[启动器状态](SECURITY.md#status)。检查官方应用能否手动开始语音。 |
| 更新后反复要权限 | 确认授权的是现在这份启动器。只移除该条目并重新添加，保留官方应用权限。 |
| 已静音，再喊没解除 | 启动器遇到已有语音会话会退出。请在 Skydive 里手动取消静音。 |

## 片尾字幕

- 灵感来自《钢铁侠》里那句随叫随到的招呼。Jarvis 是可自定义的示例口令。本项目由个人独立制作，与 Marvel、Disney、OpenAI 和 Apple 均无隶属或背书关系。
- 封面和流程图由几何线条与音频数据绘制。封面波形取自仓库里的提示音。没有使用电影画面、角色立绘或官方标志。
- 提示音由 Kenney 的 [Sci-Fi Sounds](https://opengameart.org/content/sci-fi-sounds) 中的 `forceField_002` 和 `forceField_004` 加工而来。素材采用 [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/)。
