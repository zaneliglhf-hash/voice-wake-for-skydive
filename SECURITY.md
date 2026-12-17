<p align="center"><strong>简体中文</strong> &nbsp; | &nbsp; <a href="SECURITY.en.md">English</a></p>

# 先看清权限，再开麦

| 谁在运行 | 能做什么 |
| --- | --- |
| macOS 语音控制 | 使用麦克风识别命令，也可能把语音输入文本框。附近的人和扬声器都可能触发。 |
| 快捷指令 | 按你设置的动作打开启动器，可选播放本地文件。运行前检查每个动作。 |
| Jarvis for Skydive | 需要辅助功能权限。当前源码仅在被调用时读取应用及菜单状态、按需启动应用或激活窗口，并操作 Skydive 会话菜单。 |
| ChatGPT / Skydive | 负责实际的语音、联网和任务。经授权后可以查看屏幕和操作其他应用。请审阅[官方说明](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)。 |

## 运行边界

- [构建脚本](build.sh) 在本地编译，用 ad hoc 签名做完整性校验。没有开发者公证、自动安装、管理员权限请求、下载脚本或登录项。请勿为运行它关闭系统安全检查。
- 启动器检查待启动应用的包标识与开发团队签名，读取菜单前验证 Skydive 进程，按下 Start Voice 前再次验证。构建脚本没有把辅助功能权限限制在单个应用的能力。任何修改版都应该重新审阅。
- 启动器不直接采集音频、截图、读取会话正文、发送全局按键或发起网络请求。它会在本机偏好设置里覆盖记录最近一次启动的时间、结果和处理耗时。系统及官方应用可能另有日志。
- 依赖当前的应用布局、签名、菜单名称和辅助功能接口。官方更新或其他界面语言可能导致失效。遇到异常，停止使用并检查官方应用，不要绕过签名检查。
- 提示音与联网状态独立。请保持在电脑旁监督，特别是发送信息、共享文件或修改重要资料时。结束任务请点 Stop。离开电脑前，暂停语音控制并锁屏。

<a id="status"></a>
## 只读诊断

以下命令不会启动语音。未运行过时，可能还没有记录。

```sh
defaults read local.jarvis.SkydiveVoiceLauncher lastResult
```

| 返回值 | 含义 |
| --- | --- |
| `accessibility-required` | 检查启动器辅助功能权限。授权后再运行一次。 |
| `chatgpt-missing` 或 `skydive-not-running` | 从官方 Mac 应用打开 Skydive，确认账号可用。 |
| `app-signature-or-path-error` 或 `unverified-skydive` | 程序路径或签名核验失败。检查官方安装来源及版本。 |
| `voice-mode-requested` | 已请求开始语音，等待 Listening。 |
| `already-in-voice-mode` | 检测到会话已在语音模式，未切换。 |
| `start-voice-unavailable`、`target-closed` 或 `voice-request-error-…` | 检查应用是否退出、会话菜单和语言是否受支持。 |

## 撤销

1. 在 Skydive 点 Stop。在语音控制的各个语言下删除自己加的命令。若其他功能还要使用语音控制，可保留总开关。
2. 删除自己创建的快捷指令。到「隐私与安全性 → 辅助功能」移除 Jarvis for Skydive。
3. 将自己构建的启动器、构建目录和不再使用的提示音移至废纸篓。不要删除 ChatGPT 或 Skydive。
4. 如需清除本工具最近一次的本地状态，可在启动器退出后运行 `defaults delete local.jarvis.SkydiveVoiceLauncher`。

## 反馈问题

普通故障只需提供系统主版本、菜单语言和上表的状态值。不要公开录音、屏幕截图、完整日志、账号、设备标识或文件路径。安全漏洞请使用仓库 Security 页面的私密报告入口，避免把敏感内容发到公开 Issue。
