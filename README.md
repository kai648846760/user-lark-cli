# user-lark-cli

在终端里用你自己的 Lark 账号收发消息、读写文档和表格，管理日程、任务、邮件和审批。手机扫码或在浏览器里登录就能用，不需要创建应用或机器人，也适合交给脚本和 AI 助手调用。用过官方 lark-cli 的话，原来的命令大多可以照原样运行，见[官方 lark-cli 写法](#官方-lark-cli-写法)。

支持 Lark 国际版（larksuite.com）账号，不支持飞书（feishu.cn）账号。这是个人开发的非官方工具，与 Lark 官方无关。

[安装](#安装) · [登录](#登录) · [更新](#更新) · [用法](#用法) · [实时接收](#实时接收) · [官方 lark-cli 写法](#官方-lark-cli-写法) · [给 AI 助手用](#给-ai-助手用) · [支持的命令](#支持的命令) · [卸载](#卸载) · [常见问题](#常见问题)

## 安装

打开终端，粘贴这一行并回车：

```bash
curl -fsSL https://raw.githubusercontent.com/kai648846760/user-lark-cli/main/install.sh | bash
```

它会下载程序、设置好命令，最后显示一个二维码让你登录：用手机 Lark 扫码，或者按回车键改用浏览器登录（见[登录](#登录)）。登录后先给自己发一条消息试试：

```bash
user-lark-cli im send self 你好
```

支持 macOS 13 及以上和 Linux（x64、arm64）。Windows 请先在 PowerShell 里运行 `wsl --install` 装好 WSL，再到 WSL 的终端里粘贴上面的安装命令。

## 登录

两种方式任选一种，登录一次以后会自动续期。

**手机扫码**：运行下面的命令，用手机 Lark 扫终端里的二维码并确认。

```bash
user-lark-cli auth login
```

**浏览器登录，不需要手机**：运行下面的命令，或者在显示二维码时按回车键。

```bash
user-lark-cli auth login --browser
```

它会打开一个单独的浏览器窗口，在里面用邮箱、手机号、Google、SSO 等方式登录，登录后窗口自动关闭，不影响你平时用的浏览器。电脑上要装有 Chrome、Edge、Brave、Chromium 或 Vivaldi。

要同时用几个账号，给每个账号取个名字：

| 命令 | 作用 |
|---|---|
| `user-lark-cli whoami` | 看看登录的是谁 |
| `user-lark-cli profile add work` | 扫码添加另一个账号，取名 work |
| `user-lark-cli profile add work --browser` | 同上，用浏览器登录 |
| `user-lark-cli --profile work im messages self` | 用这个账号运行命令（任何命令前都可以加 `--profile work`） |
| `user-lark-cli profile list` | 这台电脑上的所有账号 |

登录失效时重新登录一次即可。Linux 上如果很久才用一次，可以按登录后的提示加一行定时任务，避免登录过期。

登录数据只保存在你自己电脑的 `~/.user-lark-cli` 里。拿到它的人可以用你的身份操作，不要发给别人。

## 更新

```bash
user-lark-cli update
```

登录不受影响。只想看有没有新版本、改了什么，运行 `user-lark-cli update --check`。

命令出错时，如果已经有新版本，错误下面会多一行提示，建议运行 `user-lark-cli update`：Lark 那边改了什么导致出错时，新版本多半已经适配好。程序每天最多在后台查一次新版本，不会让命令变慢；参数写错、登录失效、网络不通时不提示。不想要这个提示，设置环境变量 `LARK_NO_UPDATE_CHECK=1`。

重新运行安装命令也能更新。程序损坏了，或者早先用 git clone 安装的版本更新不了，都可以用它修复，登录会保留。

## 用法

命令的格式是 `user-lark-cli <模块> <命令> [参数]`。下面例子里的名字、ID 和链接请换成你自己的。

### 消息

| 命令 | 作用 |
|---|---|
| `user-lark-cli contact search-user 张三` | 找人，结果里有对方的用户 ID |
| `user-lark-cli im send --user 7600000000000000001 你好` | 用这个 ID 给对方发消息 |
| `user-lark-cli im chats` | 你在的群，结果里有会话 ID |
| `user-lark-cli im messages 7700000000000000001 20` | 用会话 ID 看最近 20 条消息 |
| `user-lark-cli im search 发布计划` | 搜索聊天记录 |
| `user-lark-cli watch` | 实时接收新消息，按 Ctrl+C 停止（见[实时接收](#实时接收)） |

### 文档和表格

| 命令 | 作用 |
|---|---|
| `user-lark-cli drive search 周报` | 搜索文档、表格和文件 |
| `user-lark-cli docs read "https://example.larksuite.com/docx/xxxx" > doc.md` | 把文档存成 Markdown 文件 |
| `user-lark-cli docs read "https://example.larksuite.com/docx/xxxx" --doc-format xml --detail full --raw > doc.xml` | 把文档存成 DocxXML 文件，合并单元格、列宽、颜色、编号都在里面 |
| `user-lark-cli docs update "https://example.larksuite.com/docx/xxxx" --command overwrite --file doc.xml` | 改完 `doc.xml` 后写回原文档 |
| `user-lark-cli docs create 周报 --file weekly.md` | 用 Markdown 文件新建文档（Lark 不收的链接，如相对路径 `a.md`、`#锚点`，写成普通文字，`warnings` 里逐条列出） |
| `user-lark-cli docs update "https://example.larksuite.com/docx/xxxx" --command overwrite --doc-format markdown --file doc.md` | Markdown 和官方一样转换：`**粗体**` 紧挨中文标点也算、裸网址变链接、`<br>` 换行、`<b>` `<a href>` 等标签，行首的 `<table>` `<checkbox>` 等 DocxXML 块标签照 DocxXML 写；文档标题和官方一样（`<title>`，或整篇唯一的 `#` 一级标题），段落里的换行（Shift+Enter）是行尾两个空格，`docs read` 读出来改完覆盖回去不变；官方 `docs +fetch` 读出的 Markdown（带 `<callout>`、`<cite>`）改完直接写回 |
| `user-lark-cli docs update "https://example.larksuite.com/docx/xxxx" --command str_replace --pattern 旧说法 --content '**新说法**'` | 只改几个字，其余内容和评论不动；`--content` 按 Markdown 写；找到多处时要加 `--all` 才替换，否则报错、什么都不改 |
| `user-lark-cli docs read "https://example.larksuite.com/wiki/xxxx"` | 知识库里的文档：`/wiki/` 链接和节点 token（`wiki node-list` 输出的 `nodeToken`）所有 `docs` 命令都认；页面移到云盘后，旧的 `/wiki/` 链接也照样能读写（`drive` 命令也认） |
| `user-lark-cli sheet read --url "https://example.larksuite.com/sheets/xxxx" --range A1:C10` | 读表格的一块区域（第一张子表；别的子表加 `--sheet 名称`） |
| `user-lark-cli base records xxxx --limit 20` | 读多维表格的记录，`xxxx` 是链接里 `/base/` 后面那一段 |
| `user-lark-cli drive upload report.pdf` | 上传文件 |

### 日程、任务、邮件和审批

| 命令 | 作用 |
|---|---|
| `user-lark-cli calendar agenda --days 7` | 从今天起 7 天的日程 |
| `user-lark-cli calendar create 周会 --start "2027-01-04 10:00" --duration 30` | 建一个 30 分钟的日程 |
| `user-lark-cli task list` | 我负责的、还没完成的任务 |
| `user-lark-cli task create 交周报 --due +2d` | 新建任务，两天后截止 |
| `user-lark-cli mail list --limit 10` | 收件箱最近 10 个邮件会话 |
| `user-lark-cli mail send --to someone@example.com --subject 周报 --attach report.pdf 本周进展见附件` | 发邮件，带附件 |
| `user-lark-cli approval tasks` | 等我审批的 |

删除、转让、同意审批这类操作要加 `--yes` 才会执行。

### 查帮助

| 命令 | 作用 |
|---|---|
| `user-lark-cli help` | 全部命令 |
| `user-lark-cli help im` | 一个模块的全部命令 |
| `user-lark-cli help im send` | 一条命令的参数、选项和例子 |
| `user-lark-cli help calendar +agenda` | 官方 lark-cli 的一条命令在这里怎么用，见[官方 lark-cli 写法](#官方-lark-cli-写法) |

### 换个格式输出

结果默认是 JSON，方便程序处理。显示成表格：

```bash
user-lark-cli --format table im chats
```

只取需要的内容（需要装有 jq，macOS 15 及以上自带）：

```bash
user-lark-cli --jq '.users[] | {name, id}' contact search-user 张三
```

## 实时接收

`watch` 用和网页版同一条长连接，以你自己的身份实时接收所有会话（单聊、群聊、话题）的新消息、编辑和撤回，每条一行 JSON（stdout）；连接状态写在 stderr。加 `--events` 还能收任务、日程、邮件、审批、妙记等事件。文档、表格、多维表格、思维笔记、画板里的改动用对应的 `watch` 命令按文档监听。

```bash
user-lark-cli watch 0                                   # 一直接收新消息，按 Ctrl+C 停止
user-lark-cli watch 300 --chat self                     # 只看自己的单聊，300 秒后退出
user-lark-cli watch --events all --timeout 1h           # 消息之外的事件也收，1 小时后退出
user-lark-cli watch --events im.message.reaction.created_v1 --max-events 1   # 收到第一个表情回复就退出
user-lark-cli event consume im.message.receive_v1       # 官方 lark-cli 的写法
user-lark-cli watch 0 --state-file ~/.ulc/watch.state   # 停了再开，先补出停着期间的消息
user-lark-cli docs watch <文档链接>                      # 文档里的改动：谁、什么时候、改了什么
user-lark-cli watch list                                # 能收哪些事件
```

**断线不丢消息。** 网络断开、电脑睡眠唤醒、换了网络（Wi-Fi、VPN）都会自动重连，断线期间的消息补回来（包括话题里的回复），每条只输出一次。补不全的情况（断线太久、消息太多）会在 stderr 写明从什么时候到什么时候可能漏了（`catchup_limited`、`events_gap`、`gap_unrecoverable`），不会悄悄漏掉。

**停了再开也不漏。** 加 `--state-file <文件>` 后，`watch` 升级、崩溃或重启机器之后，用同一个文件再启动，会先补出停着期间来的消息和事件，补不全的同样写明。每条至少输出一次，偶尔会重复，读的一方按 `messageId` 去重即可。

**给脚本和 AI 助手用：**

- stderr 打印 `[watch] ready …` 之后发生的事件都会收到；最后一行总是 `[watch] exited — … (reason: …)`。加 `--quiet` 只去掉连接状态行，这两行、警告和漏消息的提示照样打印。
- 只看退出码就知道下一步：

| 退出码 | 含义 | 该怎么办 |
|---|---|---|
| 0 | 正常结束：收够了 `--max-events`、到了时间、Ctrl+C，或启动它的程序已经退出（`--exit-with-parent`） | — |
| 1 | 其他错误 | 可以重新启动 |
| 2 | 命令写错了，什么都没启动；或者 `--state-file` 的文件打不开、已损坏、是用别的 `--events` / `--chat` 写的（文件不动） | 改命令；不要之前的进度、想从现在开始，就删掉那个文件 |
| 3 | 运行中登录失效，到结束时还没恢复 | 运行 `user-lark-cli auth login` 后再启动 |
| 4 | 登录换成了另一个账号；或者 `--state-file` 的文件是另一个账号的（文件不动） | 换回原来的账号，或者给这个账号用另一个文件 |
| 5 | 没有人读输出了（读的程序退出了，或 `--jq` 的 jq 结束了） | 检查读取的一方 |
| 6 | 输出读得太慢，积压太多 | 读快一点，或用 `--events` / `--jq` 少输出一些 |

- `--exit-with-parent`：启动它的程序退出（崩溃、被杀）或关掉它的输入时，`watch` 跟着结束，不会留下没人读的进程。
- `--profiles a,b`（或 `--all-profiles`）一条命令同时收几个账号；加 `--keep-going` 时某个账号连不上，其他账号继续收。
- 读得慢不影响连接：没来得及读的行排队等着，不会因此断线或丢消息。

完整说明：`user-lark-cli help watch`、`user-lark-cli help event`。

## 官方 lark-cli 写法

用过官方 lark-cli 的话，原来的命令不用改，把开头的 `lark-cli` 换成 `user-lark-cli` 就能运行。身份还是你自己，不需要创建应用，也不用另外授权。

```bash
user-lark-cli im +messages-send --chat-id 7700000000000000001 --text 构建完成
user-lark-cli calendar +agenda --start 2027-01-04 --end 2027-01-08
user-lark-cli docs +fetch --doc "https://example.larksuite.com/docx/xxxx" --doc-format xml --detail full
user-lark-cli drive +search --query 方案 --doc-types docx --page-size 10
user-lark-cli task +get-my-tasks
user-lark-cli event consume im.message.receive_v1 --max-events 1
```

按官方 lark-cli 1.0.100 统计，436 条快捷命令（`<模块> +<命令>`）里有 403 条可以直接用，其中 78 条有个别选项不支持；另外 33 条没有提供，见下面的表。一条官方命令在这里对应哪条命令、哪些选项不支持（带原因），看它的帮助：

```bash
user-lark-cli help calendar +agenda
```

不带 `+` 的官方 API 命令（`<模块> <资源> <方法>`，例如 `calendar events get`）大多不能照原样运行：会在执行前报错，并给出这里做同样事情的命令，什么都不做。官方 261 条 API 命令里，216 条在这里有对应的命令；能照原样运行的只有 `event consume`、`event list`、`event schema`、`wiki spaces list`、`wiki spaces get`、`wiki spaces get_node`、`mindnotes nodes list` 和 `mindnotes nodes create`。

**和官方不一样的地方**

| 写法 | 这里怎么处理 |
|---|---|
| `--as bot` | 报错：这里总是用你自己的身份，`--as user` 写不写都行 |
| 不支持或拼错的选项 | 报错，什么都不做，不会被当成消息内容发出去 |
| `--dry-run` | 命令能预览就只预览；不能预览的报错，什么都不做 |
| `--yes` | 删除、转让这类要确认的命令照样要加；不需要确认的命令写了也不影响 |
| `--format`、`--json`、`--jq` | 和官方一样，写在命令后面也可以 |
| `--选项=值` | 和 `--选项 值` 一样 |
| 用户 ID、群 ID | 用数字 ID（`contact search-user`、`im chats` 能查到），不认官方 `ou_`、`oc_` 开头的 ID。消息和话题可以直接写官方的 `om_…`、`omt_…`；两种 ID 对照用 `user-lark-cli im id` |
| 输出 | 是这里对应命令的 JSON，字段和官方不同。`docs +fetch` 不写 `--doc-format` 时输出 Markdown，写 `--doc-format xml` 得到和官方一样的 DocxXML |

**没有提供的官方命令**（运行时报错并说明原因，什么都不做）

| 官方命令 | 原因 |
|---|---|
| `okr` 里目标、关键结果、进展和评论的 20 条命令，例如 `okr +create` | 开发时用的账号上没有 OKR 周期，没法验证 |
| `vc +meeting-join`、`+meeting-leave`、`+meeting-invite`、`+meeting-end`、`+meeting-screenshot` | 只能由应用机器人执行 |
| `application +slash-command-list` 等 4 条 | 管理的是官方 CLI 自己的应用 |
| `mail +template-create`、`+template-update` | 开发时用的账号上没有开通邮件模板，没法验证 |
| `docs +script` | 官方在本地整理文档草稿用的辅助命令，不读写 Lark 里的数据 |
| `sheets +cond-format-result-get` | 条件格式的结果是网页打开表格时才算出来的，读不到 |

## 给 AI 助手用

Claude Code 运行下面两行，装好使用说明后就会自己调用这个工具：

```bash
mkdir -p ~/.claude/skills/user-lark-cli
curl -fsSL https://raw.githubusercontent.com/kai648846760/user-lark-cli/main/skills/user-lark-cli/SKILL.md -o ~/.claude/skills/user-lark-cli/SKILL.md
```

其他助手把 [SKILL.md](skills/user-lark-cli/SKILL.md) 放进它自己的 skills 目录即可。

## 支持的命令

<!-- commands -->

一共 718 条命令，按模块分类，点开查看。每条命令的参数和例子用 `user-lark-cli help <模块> <命令>` 查。

<details>
<summary><b>auth</b>：登录、身份与登录态保持，8 条</summary>

| 命令 | 作用 |
|---|---|
| `auth login` | 终端扫码登录（二维码自动刷新），或用 --browser 在浏览器窗口里登录；校验身份后保存 cookie，并自动安装后台保活 |
| `auth whoami` | 当前登录用户、租户、域名，以及 cookie 是否有效 |
| `auth status` | whoami 的全部字段 + 登录态续期状态 + 后台保活任务概况；--all 一次检查本机所有账号 |
| `auth refresh` | 立即心跳；服务端要求续期（或 --force）时用 DPoP 证明续期设备绑定凭证 |
| `auth keepalive` | 登录态保活：后台 launchd 任务（登录后自动安装）的安装、检查、卸载，或前台循环心跳续期 |
| `auth logout` | 删除本地登录 cookie 与续期状态，并卸载该账号的后台保活任务（设备密钥保留） |
| `auth sync-chrome` | 从开着调试端口（默认 9222）的 Chrome 复制已登录的 cookie（可选，正常用 auth login 即可） |
| `auth profiles` | 列出命名账号（--profile NAME）及默认账号是否已登录、各自的健康状况（只读本地文件，不联网） |

</details>

<details>
<summary><b>contact</b>：通讯录（用户资料卡、搜索用户 / 机器人、个人状态、会话成员），7 条</summary>

| 命令 | 作用 |
|---|---|
| `contact me` | 当前登录用户（等同 auth whoami） |
| `contact user` | 批量读取用户资料（姓名、英文名、签名、头像、所属租户） |
| `contact chatters` | 会话（单聊/群聊）成员列表，等同 im chatters |
| `contact get-user` | 一个用户的资料卡：姓名、别名、租户、部门、邮箱、个人状态、签名 |
| `contact search-user` | 搜索用户：按姓名 / 英文名 / 拼音 / 邮箱关键词，或按用户 ID 列表 |
| `contact search-bot` | 搜索机器人 / 智能体：整个租户，或只在指定会话里 |
| `contact profiles` | 批量读取个人状态和签名 |

</details>

<details>
<summary><b>im</b>：即时消息（单聊、群聊通用的消息操作），50 条</summary>

| 命令 | 作用 |
|---|---|
| `im self` | 获取“自己与自己”单聊的 chatId（测试时最安全的会话） |
| `im p2p` | 打开（不存在则创建）与某人的单聊，返回会话信息 |
| `im send` | 发送消息：文本（可 @人 / @所有人）、Markdown 富文本（POST）、图片、文件、语音、视频、群名片、个人名片；可按用户 ID 发单聊 |
| `im card` | 发送文本卡片消息，正文里可以 @人 / @所有人 |
| `im card-json` | 按 JSON 发送自定义卡片：标题/副标题/主题色、Markdown、文本、分割线、脚注、链接按钮、@人 / @所有人 |
| `im card-read` | 读取一条卡片消息：标题、正文、字段、按钮、链接、脚注、@人（文本卡片、应用和各类助手的卡片、多维表格工作流发的卡片） |
| `im reply` | 引用回复某条消息：文本、Markdown 富文本、图片、文件、语音、视频、名片、卡片都可以；话题里的消息在话题里回复，--in-thread 把回复开成话题 |
| `im edit` | 编辑自己发送的文本（TEXT）或富文本（POST）消息：改文字、改成 Markdown 富文本、只改标题、按官方 JSON 改 |
| `im messages` | 会话历史：最近 N 条，或某个时间段内的消息，可正序/倒序（含已撤回的占位）；也可按页读取并带发送人名字和表情回复 |
| `im msg` | 消息详情：一个 ID 返回单条；多个 ID 批量获取（自动 50 个一批）；带发送人名字、表情回复、话题回复，可顺便下载资源 |
| `im id` | 官方（开放平台）的消息 ID、话题 ID 和这里的数字 ID 互相换算：本地计算，不发请求，不需要登录 |
| `im upload` | 只上传文件到 IM 文件服务，返回可复用的 key（img\_… / file\_…），之后用 --image/--file/--audio/--video 发送 |
| `im download` | 下载消息里的资源：图片（原图）、文件、语音、视频（及封面）、富文本里的图片和视频；字节与发送时完全一致 |
| `im forward` | 转发一条消息到一个或多个会话 / 某些人的单聊 |
| `im merge-forward` | 合并转发：把同一会话里的多条消息合成一条“聊天记录”发到目标会话或某些人的单聊 |
| `im forward-thread` | 转发整个话题（根消息 + 全部话题回复）为一条“聊天记录”到会话或某些人的单聊 |
| `im search` | 跨会话搜索消息（服务端搜索）：关键词 + 会话/发送人/发送人类型/时间/类型/附件/@我/@某人 过滤，自动翻页；结果带完整消息、发送人名字和表情回复 |
| `im read-status` | 我对每条消息的已读状态 |
| `im urgent` | 加急（Buzz）：应用内 / 短信 / 电话提醒指定的人看这条消息 |
| `im urgent-status` | 查看消息的加急记录与对方是否已确认 |
| `im chat` | 会话信息：名称、类型、群主、人数、最新消息位置、未读数 |
| `im chatters` | 会话成员列表（等同 contact chatters） |
| `im user` | 用户资料（等同 contact user） |
| `im pin` | 置顶消息（会话顶部的 Pin） |
| `im unpin` | 取消置顶 |
| `im pins` | 会话的置顶列表 |
| `im react` | 给消息贴表情 |
| `im unreact` | 取消自己贴的表情 |
| `im reactions` | 查询一条或多条消息上的表情汇总（每种表情的数量和贴的人） |
| `im emojis` | 当前账号最近常用的表情 key（可直接用于 im react） |
| `im delete` | 撤回自己发送的消息 |
| `im read` | 已读上报：把会话标记为已读（到指定位置或全部）；和网页一样，发消息的人会看到已读 |
| `im chats` | 会话列表：你所在的群，可加上单聊 |
| `im chat-search` | 搜索群：按关键词和/或成员 |
| `im shortcuts` | 置顶会话列表（会话列表顶部的快捷方式） |
| `im shortcut-add` | 把会话加入置顶（一次最多 10 个；默认放到最前面） |
| `im shortcut-remove` | 取消会话置顶（一次最多 10 个） |
| `im tags` | 会话标签（会话分组）列表（只有你自己看得到） |
| `im tag-get` | 按 ID 读取标签（含已删除的） |
| `im tag-create` | 新建会话标签；带 --rule 时是规则标签，服务端按规则把会话自动加进/移出 |
| `im tag-rename` | 重命名会话标签（改规则用 im tag-update） |
| `im tag-update` | 改标签的名字和/或规则（只改名也可以用 im tag-rename） |
| `im tag-delete` | 删除会话标签（不可恢复；总是需要 --yes；标签里的会话不受影响） |
| `im tag-items` | 标签里的会话 |
| `im tag-query` | 查指定的会话是否在标签里 |
| `im tag-add` | 把会话加入标签（一次最多 50 个） |
| `im tag-remove` | 把会话移出标签（一次最多 50 个） |
| `im flags` | 标记（稍后处理）列表 |
| `im flag` | 给消息加标记 |
| `im unflag` | 取消消息的标记（默认两层都取消） |

</details>

<details>
<summary><b>group</b>：群聊（建群/改群/解散、成员与管理员、群主转让、发言权限、分享链接、群昵称、查找群、群信息、公告、历史、话题、已读、群内搜索、成员忙闲、个人设置），44 条</summary>

| 命令 | 作用 |
|---|---|
| `group list` | 列出你所在的群（加入的 + 你创建的 + 你管理的） |
| `group search` | 按群名查找群，得到 chatId |
| `group info` | 群信息：名称、描述、群主、人数、群类型、是否外部群、我的角色、管理员、公告摘要、我的会话设置、群设置（入群审批、各项权限、头像） |
| `group members` | 群成员（自动翻页），含角色（owner/admin/member）、类型（用户/机器人）、租户 ID、是否外部成员、入群时间；也可按页返回 |
| `group admins` | 群主与群管理员 |
| `group announcement` | 读取群公告（只读）；新版群公告是一篇云文档，默认一并读出正文 |
| `group messages` | 按会话位置分页读取群消息（从最新一页开始往前翻） |
| `group post` | 发富文本消息（POST），可带标题，可在开头 @ 自己 |
| `group mention-self` | 发一条 @ 自己的文本消息（@ 别人、@所有人用 im send） |
| `group topic` | 创建话题：发一条消息并用“回复话题”开启它的话题（thread） |
| `group topic-reply` | 在已有话题里回复 |
| `group thread` | 读取话题：话题信息、根消息、话题内回复（按话题内顺序），可正序/倒序分页；带发送人名字和表情回复 |
| `group read-receipts` | 消息已读回执：已读/未读人数、ID 与名单 |
| `group search-messages` | 在群内搜索消息（服务端搜索，只返回这个群的消息） |
| `group freebusy` | 群成员日历忙闲：每个成员的日历 ID、能否查看、是否忙、忙碌时段 |
| `group settings` | 你自己的会话设置：是否免打扰、是否置顶 |
| `group mute` | 开启消息免打扰（只影响你自己；用 unmute 恢复） |
| `group unmute` | 关闭消息免打扰（见 mute） |
| `group pin-chat` | 把群置顶到你的会话列表（只影响你自己；用 unpin-chat 取消） |
| `group unpin-chat` | 取消会话置顶（见 pin-chat） |
| `group user-settings` | 批量读取你自己的会话设置：免打扰、@所有人免打扰 |
| `group set-user-settings` | 批量设置你自己的免打扰 / @所有人免打扰（一次最多 10 个会话；只影响你自己） |
| `group create` | 建群：普通群或话题群，群名、描述，可同时拉人；你是群主 |
| `group update` | 改群名、群描述、群头像和群设置：入群审批、谁可以 @所有人 / 添加成员 / 分享群 / 修改群信息 / 加急 / 发起视频会议 / 管理置顶、入群和退群消息谁可见、群消息形式（读回核对） |
| `group dissolve` | 解散群（不可恢复；总是需要 --yes） |
| `group moderation` | 谁可以在群里发言：所有人 / 仅群主和管理员 / 指定成员 |
| `group set-moderation` | 设置谁可以发言 |
| `group link` | 生成群分享链接（有效期 7 天 / 1 年 / 永久），并按链接读回核对 |
| `group link-info` | 查看群分享链接指向的群和有效期（只读） |
| `group join` | 用群分享链接入群；群开了入群审批时改为提交入群申请（等群主 / 管理员处理） |
| `group nickname` | 你在群里的群昵称（只读） |
| `group set-nickname` | 设置你在群里的群昵称（只能改你自己的；其他成员看得到） |
| `group clear-nickname` | 删除你在群里的群昵称，恢复显示本名 |
| `group add-members` | 拉人进群（按用户 ID） |
| `group remove-members` | 把成员移出群（按用户 ID） |
| `group add-managers` | 设置群管理员 |
| `group remove-managers` | 取消群管理员 |
| `group transfer` | 转让群主（你无法撤回；总是需要 --yes） |
| `group leave` | 退出群（总是需要 --yes；群主要先转让或解散） |
| `group join-requests` | 入群申请列表（只读） |
| `group join-approve` | 同意入群申请（1–50 人或 all；总是需要 --yes；只有群主 / 管理员） |
| `group join-reject` | 拒绝入群申请（1–50 人或 all；总是需要 --yes；只有群主 / 管理员） |
| `group join-handle` | 批量同意 / 拒绝入群申请，每人各自指定 approve 或 reject（1–50 项；按顺序处理） |
| `group bots` | 群里的机器人（只读；单聊 chatId 也可以） |

</details>

<details>
<summary><b>watch</b>：实时接收消息和事件，5 条</summary>

| 命令 | 作用 |
|---|---|
| `watch` | 实时接收消息和事件，每条一行 JSON（stdout）：默认只有新消息、撤回、编辑；--events 选择事件（IM、任务、日程、邮件、审批）；断线自动重连并补回（含话题回复），--state-file 停了再开也先补出停着期间的；连接状态打印到 stderr |
| `watch list` | 列出 watch --events 可用的事件：key、领域和一行说明；以及官方有但这里没有提供的事件和原因 |
| `watch schema` | 一个事件的字段表（名称、类型、说明）和一条真实运行时录到的示例 |
| `event` | 官方 lark-cli 的 event 写法：consume = watch --events，list / schema = watch list / watch schema |
| `ws-test` | 长连接自检：连接 → 推送+ACK → PING/PONG → 模拟断线 → 断线期间的消息被补回 → 重连后实时推送，每条恰好一次 |

</details>

<details>
<summary><b>drive</b>：云空间 / 云盘（文件上传下载、导入导出、整理、搜索、评论、权限、版本、统计、订阅），60 条</summary>

| 命令 | 作用 |
|---|---|
| `drive recent` | 最近访问的文档/表格/文件（云盘首页“最近访问”），最近打开的在前 |
| `drive list` | “我的空间”根目录下的文件和文件夹（不含子文件夹里的内容） |
| `drive children` | 列出一个文件夹里的内容（一层，不递归） |
| `drive create` | 新建空白文档 / 电子表格 / 多维表格 / 思维笔记 / 幻灯片 / 旧版文档 / 文件夹 |
| `drive mkdir` | 新建文件夹 |
| `drive delete` | 删除文档/表格/多维表格/上传的文件/文件夹（移到回收站），或删除一个快捷方式（要 --yes 确认） |
| `drive info` | 任意云盘对象的元信息；可一次查多个，支持各类链接和知识库链接解包 |
| `drive upload` | 上传本地文件到“我的空间”或某个文件夹；或给已有文件上传新版本 |
| `drive download` | 下载上传的文件（type 12）到本地，返回 sha256 |
| `drive pull` | 把云盘文件夹单向、文件级镜像到本地目录（Drive → 本地），子文件夹递归复刻成本地目录 |
| `drive push` | 把本地目录单向、文件级镜像到云盘文件夹（本地 → Drive）；云端独有的文件夹从不删除 |
| `drive status` | 比较本地目录和云盘文件夹：默认按 SHA-256 精确比较，--quick 只比修改时间（只读） |
| `drive sync` | 本地目录与云盘文件夹双向同步：新文件、新目录两边补齐，两边内容不同的文件按 --on-conflict 处理（从不删除） |
| `drive preview` | 列出上传文件的预览产物（可用类型、是否就绪），或下载其中一种 |
| `drive cover` | 下载上传文件的封面缩略图（图片、视频、PDF、Office 文件） |
| `drive import` | 把本地文件导入成在线文档（Word/Markdown/文本→文档，Excel/CSV→表格或多维表格，PPTX→幻灯片，XMind/FreeMind/OPML→思维笔记） |
| `drive export` | 把在线文档导出成文件并下载到本地（文档→docx/pdf，表格→xlsx，多维表格→xlsx/csv，幻灯片→pptx/pdf） |
| `drive export-download` | 下载一个已完成的导出产物（drive export --no-download 或 task-result 返回的 fileToken） |
| `drive task-result` | 查询后台任务：导入/导出（ticket）、云盘文件夹删除/移动（task\_check）、知识库迁入/移出/删除节点（wiki\_\*） |
| `drive rename` | 重命名文档/表格/多维表格/幻灯片/上传的文件/文件夹 |
| `drive move` | 把文档/表格/文件/文件夹移动到另一个文件夹（不写 --folder 移到“我的空间”根目录）；或只移动一个快捷方式 |
| `drive copy` | 复制文档/表格/多维表格/幻灯片/上传的文件（创建副本） |
| `drive shortcut` | 在某个文件夹里创建指向文档/表格/文件的快捷方式 |
| `drive search` | 按关键词搜索文档/表格/文件/文件夹/知识库页面，可按类型、所有者、创建者、分享者、文件夹、知识空间、打开时间、创建时间过滤，可只搜标题或只搜评论 |
| `drive comment-list` | 列出文档/表格/多维表格/文件的全部评论（全文评论和划词评论、未解决和已解决），含回复和表情；可按类型/是否解决过滤、分页；或按评论 ID 批量取 |
| `drive reply-list` | 分页列出一条评论的回复 |
| `drive comment-add` | 添加评论：全文评论（docx/sheet/bitable/文件），或 docx 里划词评论（锚定到一段文字）；可以 @提及用户 |
| `drive reply-add` | 回复一条评论（可以 @提及用户） |
| `drive reply-update` | 修改自己的一条回复（评论本身的文字就是 rootReplyId 那条回复；可以改成带 @ 的内容） |
| `drive reply-delete` | 删除自己的一条回复（不可撤销，要 --yes 确认） |
| `drive comment-resolve` | 把评论标记为已解决 |
| `drive comment-reopen` | 重新打开已解决的评论 |
| `drive comment-delete` | 删除自己的整条评论（连同其中的回复） |
| `drive react` | 给评论里的一条回复（含评论本身 rootReplyId）加 / 取消表情 |
| `drive perm-get` | 查看文档的权限设置（链接分享范围、对外分享、评论/复制等开关） |
| `drive perm-set` | 修改文档的链接分享范围（关闭 / 组织内可阅读或可编辑 / 互联网可阅读或可编辑）和外部访问开关等权限设置（决定谁能打开文档，要 --yes 确认） |
| `drive member-list` | 列出文档的协作者（含所有者） |
| `drive perm-me` | 查看我对某个文档有哪些权限（能否查看、编辑、评论、导出、复制、管理协作者、下载、打印） |
| `drive member-add` | 给文档添加协作者（对方立即获得权限；--notify 时还会收到飞书通知；要 --yes 确认） |
| `drive member-update` | 修改一个已有协作者的权限（可阅读 / 可编辑 / 可管理） |
| `drive member-remove` | 移除文档的一个协作者（要 --yes 确认） |
| `drive transfer-owner` | 把文档的所有权转给同组织的另一个用户（不可撤回，要 --yes 确认；默认你保留可管理权限，也可以只保留可编辑 / 可阅读，或不保留） |
| `drive apply-permission` | 向文档所有者申请访问权限（打不开别人的文档时用；所有者会收到申请通知） |
| `drive permission-requests` | 别人对你的文档 / 妙记提出的权限申请（云文档助手的「权限申请」卡片、妙记助手的「查看权限申请」卡片）：申请人、对象、申请的权限、备注、是否已处理 |
| `drive approve-permission` | 同意别人对你文档 / 妙记的权限申请（和点申请卡片上的“同意”一样：对方得到申请的查看或编辑权限） |
| `drive reject-permission` | 拒绝别人对你文档的权限申请（点卡片上的“拒绝”）；妙记的申请卡片上没有“拒绝”，点的是“忽略” |
| `drive version-history` | 上传文件的版本历史（上传、改名、回滚、删除版本的记录），可翻页 |
| `drive version-get` | 下载上传文件的某个历史版本 |
| `drive version-upload` | 给上传的文件上传一个新版本（文件 token 不变） |
| `drive version-revert` | 把上传的文件恢复到某个历史版本（会生成一个新的 revert 版本） |
| `drive version-delete` | 删除上传文件的某个历史版本（不能删当前版本；不可撤销，要 --yes 确认） |
| `drive stats` | 文档/文件的访问统计：浏览量、访问人数、点赞数、评论数（总计和今天） |
| `drive view-records` | 谁看过这个文档（访问记录：访问者和最近访问时间） |
| `drive operations` | 文档的操作记录（下载、复制、修改分享设置等），可翻页 |
| `drive quota` | 云空间容量：我和租户的已用量、上限 |
| `drive subscribe` | 订阅文档的更新（changes，默认）或评论（comments）通知——通知只发给我自己 |
| `drive unsubscribe` | 取消订阅文档的更新或评论通知 |
| `drive subscription` | 查看我是否订阅了文档的更新 / 评论 |
| `drive secure-label-list` | 列出我可用的密级标签（可指定文档） |
| `drive secure-label-update` | 给文档设置密级标签 |

</details>

<details>
<summary><b>docs</b>：云文档（新版文档 docx：Markdown / DocxXML 读写与局部读取、精确修改、图片/附件、历史版本、封面、画板、评论、新建），25 条</summary>

| 命令 | 作用 |
|---|---|
| `docs watch` | 实时监听改动：通过网页编辑器的协同长连接，每个改动输出一行 JSON（谁、什么时候、改了什么），断线自动重连并补回漏掉的改动 |
| `docs read` | 读取文档正文，转成 Markdown 或官方的 DocxXML；可只读目录、某一节、某个区间或关键词命中处，可读历史版本，可带块 ID 和样式明细 |
| `docs blocks` | 文档的块结构：每块的 ID、类型、父子关系、文字、样式、公式、待办状态、代码语言、画板/表格 token |
| `docs comments` | 读取评论和回复（文档、电子表格、多维表格都可以） |
| `docs create` | 新建文档（docx）：空白，或直接带上 Markdown / DocxXML 内容；建在文件夹、知识库节点下或个人知识库 |
| `docs append` | 在文档末尾（或开头）追加内容：普通段落（每行一段）、N 级标题，或把 Markdown 写成原生块 |
| `docs edit` | 把一个块的文字整体替换成新文字（单行） |
| `docs delete-block` | 删除一个或多个块，连同其中的全部内容（列表子项、引用里的段落、表格及单元格、画板等） |
| `docs update` | 精确修改文档：查找替换文字、替换/删除块、在某块后插入、复制/移动块、整篇覆盖 |
| `docs mention-notify` | 通知文档里已有的 @ 人（与网页里 @ 人后发出的通知相同）：例如先写入、分享给对方之后再通知 |
| `docs image-add` | 上传本地图片（或下载 https 图片）插入文档（可插在任意块后面） |
| `docs file-add` | 上传本地文件作为附件插入文档 |
| `docs media-insert` | 把本地图片/文件（或剪贴板里的图片）插到文档末尾 |
| `docs media-upload` | 只上传文件到块 / 画板 / 思维笔记的存储，得到 file\_token，内容不变 |
| `docs media-download` | 下载文档里图片/附件的原文件，附 sha256；--type whiteboard 存画板的 SVG 图 |
| `docs media-preview` | 下载图片/附件的预览版本 |
| `docs history` | 文档的历史版本列表 |
| `docs history-revert` | 把文档还原到某个历史版本 |
| `docs history-revert-status` | 查询还原任务的状态 |
| `docs cover-set` | 设置或更换文档封面图 |
| `docs cover-download` | 下载文档封面图 |
| `docs cover-delete` | 删除文档封面图；本来没有封面也算成功 |
| `docs whiteboard-add` | 在文档末尾（或开头）插入一个空白画板 |
| `docs whiteboard` | 读取画板内容：图形、文字、连线（含两端连着哪个图形） |
| `docs whiteboard-draw` | 用 Mermaid 流程图语法在画板上画图形和连线（自动排版，画在已有内容下方） |

</details>

<details>
<summary><b>wiki</b>：知识库（Wiki）：知识空间、节点（页面）、成员，17 条</summary>

| 命令 | 作用 |
|---|---|
| `wiki space-list` | 列出你能看到的知识空间（你创建的排在前面，再是其他空间） |
| `wiki space-get` | 一个知识空间的详细信息（含你在该空间的权限、空间安全设置） |
| `wiki space-create` | 新建一个知识空间：私有（仅成员可见），成员只有你自己（管理员），自带一页“首页”docx |
| `wiki space-update` | 修改知识空间设置：名称、简介，以及“允许页面被分享到组织外”（网页：知识库设置 → 基础信息 / 安全设置） |
| `wiki delete-space` | 删除一个知识空间（连同里面所有页面） |
| `wiki member-list` | 知识空间的成员（用户、群、部门）和角色；默认一次输出全部成员，也可以按官方的分页选项分页 |
| `wiki member-add` | 把一个用户、群或部门加进知识空间（已是成员时改成指定角色，和网页的成员对话框一样）；可选通知 |
| `wiki member-remove` | 把一个用户、群或部门移出知识空间 |
| `wiki node-list` | 列出空间根目录（或某个节点下）的一层子节点 |
| `wiki node-get` | 按节点 token、文档 token 或链接查节点：{space, node, objType, objToken, title …} |
| `wiki node-create` | 新建页面（文档 / 表格 / 多维表格 / 思维笔记 / 幻灯片 / Markdown 文件），或新建指向某节点的快捷方式 |
| `wiki rename` | 修改节点标题（即文档标题） |
| `wiki node-copy` | 复制一个节点（只复制这一页，不含子页面）到同一空间或你的另一个空间 |
| `wiki node-delete` | 删除节点（及其文档）；默认连同所有子页面，--keep-children 则子页面上移到父节点 |
| `wiki move` | 在知识库里移动节点（同空间或跨空间，连同子节点），或把云盘里的文档移进知识库 |
| `wiki move-to-drive` | 把知识库里的一个页面移出到云盘文件夹（不给文件夹则移到“我的空间”根目录） |
| `wiki spaces` | 官方原生 API 形式的兼容写法：spaces list / get / get\_node，分别等同 space-list / space-get / node-get |

</details>

<details>
<summary><b>markdown</b>：云空间原生 Markdown 文件（.md）：新建、读取、覆盖、局部修改、版本 / 本地比较，5 条</summary>

| 命令 | 作用 |
|---|---|
| `markdown create` | 新建 Markdown 文件：在云盘根目录 / 某个文件夹，或知识库某个节点下 |
| `markdown fetch` | 读取 Markdown 文件内容：默认把原始字节直接写到标准输出 |
| `markdown overwrite` | 用新内容整体覆盖 Markdown 文件（上传为新版本，token 不变） |
| `markdown patch` | 局部修改：下载 → 本地替换文本或行范围 → 上传为新版本 |
| `markdown diff` | 比较：远端最新（或某版本）↔ 本地文件，或远端版本 ↔ 远端版本；输出统一 diff（unified diff） |

</details>

<details>
<summary><b>base</b>：多维表格（Base / bitable：数据表、字段、视图、记录、附件、统计、仪表盘、表单、工作流、角色权限、应用模式、模板），155 条</summary>

| 命令 | 作用 |
|---|---|
| `base watch` | 实时监听改动：通过网页编辑器的协同长连接，每个改动输出一行 JSON（谁、什么时候、改了什么），断线自动重连并补回漏掉的改动 |
| `base list` | 列出能找到的多维表格（最近访问前 100 项 + 我的空间根目录前 200 项里的，去重） |
| `base info` | 多维表格概览：名称、全部数据表、默认表的字段和视图 |
| `base tables` | 只列数据表：ID 和名称 |
| `base fields` | 一张数据表的字段（按视图里的列顺序，含类型和属性）、视图和记录数 |
| `base records` | 读取记录：自动分页；可筛选（与/或、嵌套）、多字段排序、关键词搜索、只取部分字段；--view 时按该视图的筛选、分组和排序 |
| `base record` | 读取一条或多条记录（多个 ID 或 --select 时同 base record-get：一次读出、只取部分字段） |
| `base add` | 新增记录：一条（--fields 对象）或批量（--records 数组 / --fields 数组），追加到表末尾 |
| `base update` | 修改记录：一条（--record + --fields）或批量（--records）；只改列出的字段，其余不动 |
| `base delete-record` | 删除记录：一条或批量（逗号分隔的多个 ID，或 --records JSON 数组） |
| `base table-add` | 新建数据表（AddTableV2），可同时建好字段；第一个字段是主字段 |
| `base table-rename` | 数据表改名（SetTable） |
| `base table-delete` | 删除数据表（DeleteTable，网页里可从回收站恢复） |
| `base field-add` | 新增字段（AddField = data.addField + data.setFieldAttr），加在所有视图的最后一列 |
| `base field-update` | 修改字段：改名、改选项、改数字/日期格式、改公式、改类型（--type）；也接受官方 lark-cli 的完整字段 JSON（--json，PUT 语义） |
| `base field-delete` | 删除字段（DeleteField） |
| `base views` | 列出一张表的全部视图，含各自的筛选、排序、分组和隐藏字段 |
| `base view` | 一个视图的配置：类型、筛选条件、排序、分组、字段顺序与隐藏字段 |
| `base view-add` | 新建视图（AddViewV2）：表格、看板、画册、甘特图、日历、表单 |
| `base view-rename` | 视图改名（SetView） |
| `base view-delete` | 删除视图（DeleteView） |
| `base view-set` | 设置视图的筛选（SetFilter）、排序（SortRecordV2）、分组（SetGroup）、隐藏/显示字段（SetFieldHidden）、父子记录（--hierarchy）；给几个改几个，一次提交 |
| `base blocks` | 列出多维表格侧边栏里的全部块：数据表、仪表盘、工作流、文件夹等（只读）；dashboards / workflows 只列对应类型 |
| `base forms` | 列出表单（即表单视图，类型 3），不写 --table 时遍历所有数据表 |
| `base form` | 一个表单的问题：按表单顺序列出字段、是否必填、说明和选项（只读） |
| `base permissions` | 我在这个多维表格里的身份和高级权限状态（只读） |
| `base data-query` | 分组统计：按维度分组，对字段做 count / count\_all / distinct\_count / sum / avg / min / max，可带筛选、排序、条数限制（由 CLI 计算） |
| `base table-list` | 列出数据表（等同 base tables） |
| `base table-get` | 一张数据表的字段（含属性）、视图和记录数（等同 base fields） |
| `base table-create` | 新建数据表，字段用官方字段 JSON 定义（第一个字段是主字段），可同时建视图（底层同 base table-add） |
| `base table-update` | 数据表改名（等同 base table-rename） |
| `base field-list` | 列出字段及其属性 |
| `base field-get` | 一个字段的完整定义 |
| `base field-create` | 新建一个或多个字段，字段用官方字段 JSON 定义（数组一次提交） |
| `base record-list` | 读记录：筛选、排序、分页、只取部分字段；可写成 NDJSON 文件 + 清单（由 CLI 计算） |
| `base record-search` | 在指定字段里搜关键词（不区分大小写，按显示值包含匹配），可再加筛选和排序；可写成 NDJSON 文件（由 CLI 计算） |
| `base record-upsert` | 没给 --record-id 时新增一条记录，给了时修改该记录（空值、链接、日期的写法和 base add / base update 不同；见帮助） |
| `base record-batch-create` | 批量新增记录（最多 200 条；一个变更集；空值、链接、日期的写法和 base add --records 不同；见帮助） |
| `base record-batch-update` | 批量修改记录，每条各自的字段值（最多 200 条；空值、链接、日期的写法和 base update --records 不同；见帮助） |
| `base record-delete` | 删除一条或多条记录（等同 base delete-record） |
| `base view-list` | 列出视图及其筛选/排序/分组/隐藏字段（等同 base views；带分页） |
| `base view-create` | 新建一个或多个视图（等同 base view-add；表单用 base form-create） |
| `base view-get-filter` | 读视图的筛选条件，官方 tuple 格式 |
| `base view-set-filter` | 设置视图的筛选（整体替换；{"conditions":\[\]} 清空；底层同 base view-set --filter） |
| `base view-get-sort` | 读视图的排序 |
| `base view-set-sort` | 设置视图排序（最多 10 个；{"sort\_config":\[\]} 清空；底层同 base view-set --sort） |
| `base view-get-group` | 读视图的分组 |
| `base view-set-group` | 设置视图分组（最多 3 个；{"group\_config":\[\]} 清空；底层同 base view-set --group） |
| `base view-get-visible-fields` | 读视图里可见的字段（按列顺序）和隐藏的字段 |
| `base view-set-visible-fields` | 设置视图显示哪些字段以及列顺序：列出的显示并按顺序排在最前，其余隐藏 |
| `base record-get` | 按 ID 一次读多条记录（一趟读表，不是每条一个请求），可只取部分字段；找不到的 ID 列在 missing 里 |
| `base record-history-list` | 一条记录的修改历史（网页记录详情里的「历史」）：谁、什么时候、改了哪个字段、改前 → 改后；新的在前，可翻页 |
| `base record-share-link-create` | 生成记录分享链接（记录卡片的「分享」，最多 100 条）；可用 --to-user / --to-chat 像网页「发送至会话」那样把链接发给人或群 |
| `base record-upload-attachment` | 上传本地文件并追加到附件单元格（原有附件保留，新的排在后面）；返回 file token，可用于下载 / 移除 |
| `base record-download-attachment` | 下载一条记录的附件（全部，或指定 file token），按记录授权下载；每个文件给出路径、大小和 sha256 |
| `base record-remove-attachment` | 从一个附件单元格里移除指定的附件（按 file token），其余附件保留；移除最后一个时单元格变空 |
| `base record-comment-list` | 列出一条记录（或整张表所有记录）的评论：正文、@提及、回复、是否已解决；按时间从早到晚 |
| `base record-comment-add` | 给一条记录发表新评论（记录卡片「评论」面板的输入框），可 @提及用户 |
| `base record-comment-reply` | 回复一条记录评论（面板里评论上的「回复」），可 @提及用户 |
| `base record-comment-update` | 编辑记录评论里的一条消息（面板「⋯ → 编辑」）：默认改评论正文，--reply-id 改某条回复；只能改自己发的 |
| `base record-comment-delete` | 删除记录评论：--reply-id 时只删这一条消息（面板「⋯ → 删除」），否则删除整条评论及其全部回复 |
| `base record-comment-resolve` | 把记录评论标为已解决（表格评论面板上的 ✓）：记录卡片和行上的评论数不再显示它 |
| `base record-comment-reopen` | 重新打开已解决的记录评论（记录卡片里重新显示） |
| `base field-search-options` | 在单选/多选字段的选项里按关键词搜索（不区分大小写的子串匹配），分页输出选项 ID、名称和颜色 |
| `base view-get-card` | 查看画册视图或看板视图的卡片设置：封面字段、封面效果（适应/裁剪）、展示模式（常规/紧凑）、是否展示字段名 |
| `base view-set-card` | 修改画册视图或看板视图的卡片设置：封面字段（null = 无封面）、封面效果、展示模式、是否展示字段名；只改给出的项 |
| `base view-get-timebar` | 查看甘特视图或日历视图的时间条设置：开始日期字段、结束日期字段、标题字段 |
| `base view-set-timebar` | 修改甘特视图或日历视图的时间条：开始日期字段、结束日期字段、标题字段；没给的项保持不变 |
| `base advperm-enable` | 开启多维表格的高级权限（与网页「高级权限」开关相同） |
| `base advperm-disable` | 关闭高级权限（自定义角色随之失效） |
| `base role-list` | 列出高级权限角色（系统角色 Editor / Reader 和自定义角色） |
| `base role-get` | 读取一个角色的完整权限配置 |
| `base role-create` | 新建自定义角色（可同时指定成员） |
| `base role-update` | 修改角色（增量合并：只改 JSON 里写到的部分）；系统角色 Editor / Reader 也能改 |
| `base role-delete` | 删除自定义角色 |
| `base role-member-list` | 列出每个角色的成员（自定义角色和系统角色 Editor / Reader），以及所有者和管理员 |
| `base role-member-add` | 把用户加入角色（自定义角色，或系统角色 Editor / Reader） |
| `base role-member-move` | 把用户换到另一个角色（自定义角色之间、自定义角色与 Editor / Reader 之间、Editor 与 Reader 之间） |
| `base role-member-remove` | 把用户移出角色（可同时移除其多维表格协作者身份） |
| `base base-get` | 多维表格概况：名称、所有者、链接、是否开启高级权限、时区、数据表与其他块 |
| `base base-create` | 新建多维表格，可同时定好第一张表的表名和字段、设置时区 |
| `base base-copy` | 复制整个多维表格（网页「创建副本」），可只复制结构 |
| `base table-copy` | 复制数据表（网页侧边栏 复制数据表）；默认只复制结构，--range all 连记录一起复制 |
| `base table-copy-status` | 查询一次「连记录复制数据表」任务的状态 |
| `base url-resolve` | 把多维表格 / BaseApp / Wiki / 分享链接解析成后续命令要用的坐标（并核对是否存在） |
| `base title-resolve` | 按标题关键词在云空间里找多维表格，返回候选及唯一命中的 baseToken |
| `base dashboard-list` | 列出多维表格里的仪表盘（不含回收站里的） |
| `base dashboard-get` | 一个仪表盘：名称、主题和全部组件（类型、名称、位置） |
| `base dashboard-create` | 新建一个空仪表盘（加在侧边栏最后） |
| `base dashboard-update` | 重命名仪表盘和/或换主题 |
| `base dashboard-delete` | 删除仪表盘（连同其中的组件），与网页删除一样进入该多维表格的回收站 |
| `base dashboard-arrange` | 一键重排仪表盘里的全部组件（确定性的 12 列排版，由 CLI 计算） |
| `base dashboard-share-get` | 仪表盘分享状态：是否开启、链接、谁能打开、受邀请的阅读者、是否显示「返回原多维表格」入口 |
| `base dashboard-share-update` | 修改仪表盘分享：开关、链接范围、「返回原多维表格」入口，或邀请 / 移除指定的阅读者；每次只改一项 |
| `base dashboard-block-list` | 列出仪表盘里的组件（类型、名称、位置），分页 |
| `base dashboard-block-get` | 一个组件的元数据：类型、名称、位置，以及官方格式的 data\_config（文本组件的内容在 dataConfig.text，Markdown） |
| `base dashboard-block-get-data` | 图表组件算好的数据（服务端计算，与网页显示的同一份结果）；不需要 --dashboard-id |
| `base dashboard-block-create` | 在仪表盘里新建一个组件：14 种图表、指标卡或文本 |
| `base dashboard-block-update` | 修改组件的名称、数据配置（按顶层键合并）和/或位置；类型不能改 |
| `base dashboard-block-delete` | 从仪表盘删除一个组件 |
| `base form-list` | 列出表单（表单 = 类型 3 的视图）：ID、名称、所在数据表、描述、题目数；不写 --table-id 时列出所有数据表的表单 |
| `base form-get` | 一个表单的概况：名称、描述、题目列表（ID / 标题 / 类型 / 必填）、表里还没放进表单的字段（可选题目）和编辑链接 |
| `base form-create` | 新建表单（AddViewV2，视图类型 3）；和网页“新建视图 → 表单”一样，表里现有的字段都作为题目放进表单 |
| `base form-update` | 改表单名称和 / 或描述（SetView，与网页上编辑表单标题、描述相同） |
| `base form-delete` | 删除表单（DeleteView）；数据表里的字段和已提交的记录都保留 |
| `base form-questions-list` | 按表单里的顺序列出全部题目及设置：标题、说明、必填、选项和显示方式、数字 / 日期样式、显示条件 |
| `base form-questions-create` | 给表单加题目：新建题目（同时在表里新建字段），或把表里已有的字段加进表单（use\_existing\_field）；可设说明、必填、选项、样式和显示条件 |
| `base form-questions-update` | 改题目的标题、说明、必填、选项显示方式和显示条件（整体覆盖，不是补丁）；不改字段本身 |
| `base form-questions-delete` | 从表单删除题目：默认连同字段和这一列的全部数据一起删除；--keep-field 只移出表单，字段和数据保留 |
| `base form-share-get` | 表单的分享状态：是否开启、填写链接、谁能填写、邀请的填写者名单、是否匿名提交、是否需要登录 |
| `base form-share-update` | 改表单分享设置：开 / 关分享、谁能填写、邀请 / 移除填写者（指定人可填写）、匿名提交、填写需登录；每次只改一项 |
| `base form-detail` | 按分享链接读取表单（填写者看到的内容）：标题、描述、每道题的类型 / 选项 / 必填 / 显示条件，以及提交设置 |
| `base form-submit` | 以当前登录用户的身份填写并提交一份表单（走分享链接，与在浏览器里填写、提交相同）；支持附件上传，按显示条件跳过被隐藏的题目 |
| `base workflow-list` | 列出多维表格里的全部工作流（侧边栏的工作流块）：ID、名称、启用状态、触发器类型、步骤数 |
| `base workflow-get` | 读取一个工作流的完整定义：步骤（可直接改了交给 workflow-update）、状态、创建/修改信息 |
| `base workflow-create` | 新建工作流（总是未启用）：按官方步骤 JSON 建好触发器、动作和条件分支，侧边栏出现新的工作流块 |
| `base workflow-update` | 整体替换工作流的定义（名称和/或步骤）；已启用的工作流会立刻按新步骤重新发布，仍保持启用 |
| `base workflow-enable` | 启用工作流：把当前步骤编译成执行计划（flowSchema）并发布，之后触发条件满足时服务端自动执行 |
| `base workflow-disable` | 停用工作流（保留全部步骤，之后可再 workflow-enable） |
| `base button-rule-get` | 查看按钮字段绑定的工作流（点击按钮时运行哪个工作流） |
| `base button-rule-bind` | 把按钮字段绑定到一个按钮触发的工作流：之后在记录上点这个按钮就运行该工作流（已绑定其他工作流时改绑） |
| `base button-rule-unbind` | 解除按钮字段与工作流的绑定（不删除字段，也不删除或停用工作流） |
| `base workflow-runs` | 工作流的运行日志：每次运行的 runId、状态、开始时间、耗时、触发人、能否撤回消息（网页工作流里的「运行日志」） |
| `base workflow-run` | 一次运行的详情：每个步骤的状态和错误码/错误信息、触发记录 ID、消息撤回进度 |
| `base workflow-recall` | 撤回工作流某几次运行发出的全部飞书消息（单聊和群里的卡片都撤回；网页运行日志里的「撤回消息」） |
| `base base-block-list` | 列出多维表格左侧边栏的全部块（文件夹、数据表、文档、仪表盘、工作流），带层级和顺序 |
| `base base-block-create` | 在侧边栏新建文件夹 / 数据表 / 文档 / 仪表盘 / 工作流（可直接建在某个文件夹里） |
| `base base-block-rename` | 侧边栏块改名（文件夹、数据表、文档、仪表盘、工作流都可以） |
| `base base-block-move` | 移动侧边栏块：移进/移出文件夹，或在同级里调整顺序 |
| `base base-block-delete` | 删除侧边栏块（进多维表格回收站）；文件夹必须先清空 |
| `base template-categories` | 列出多维表格模板中心的类目 |
| `base template-list` | 按类目列出多维表格模板（不传类目 = 推荐） |
| `base template-search` | 按关键词搜索多维表格模板 |
| `base template-use` | 用模板新建一个多维表格（与网页模板中心的「使用模板」相同） |
| `base workspace-create` | 新建多维表格空间（Workspace：把多维表格和应用放在一起管理的容器；建应用必须先有空间） |
| `base workspace-entity-list` | 列出空间里的多维表格和应用 |
| `base workspace-move-in` | 把已有的多维表格或应用移进空间 |
| `base workspace-get` | 读取空间信息 |
| `base workspace-list` | 列出我能访问的多维表格空间 |
| `base workspace-delete` | 删除空间；空间里的多维表格和应用保留在云盘 |
| `base app-create` | 在空间里新建一个空的应用（BaseApp，应用模式） |
| `base app-get` | 读取应用信息：名称、空间、主题、页面列表，以及组件引用的多维表格/数据表 |
| `base app-page-list` | 列出应用的页面（含页面组），按导航顺序 |
| `base app-page-get` | 读取一个页面及其全部组件的摘要 |
| `base app-page-create` | 在应用末尾新建一个空页面（顶层） |
| `base app-page-update` | 页面改名（不改变位置和所属页面组） |
| `base app-page-delete` | 删除页面及其上的全部组件（多维表格里的数据不受影响） |
| `base app-block-list` | 列出页面上的组件 |
| `base app-block-get` | 读取一个组件及其数据配置（data\_config，与 app-block-create 的输入同形） |
| `base app-block-get-data` | 读取图表组件由服务端算好的数据（与 dashboard-block-get-data 同一协议） |
| `base app-block-create` | 在页面上新建组件：12 种图表、富文本、5 种列表 |
| `base app-block-update` | 修改组件的名称和/或数据配置（只改给出的键；类型不能改） |
| `base field-extension-get` | 读取字段的 AI 字段插件配置（builtin\_llm\_completion = 网页的「自定义 AI 字段」） |
| `base field-extension-update` | 给字段装上/修改/清除 AI 字段插件（builtin\_llm\_completion：按 prompt 和引用字段自动生成内容） |
| `base field-extension-update-cells` | 让 AI 字段立即生成：整列（视图范围内）或指定记录；异步任务 |

</details>

<details>
<summary><b>sheet</b>：电子表格（Sheet：新建/读写单元格、样式、行列、子表、查找替换、图表、透视表、条件格式、筛选、下拉、图片、历史版本），97 条</summary>

| 命令 | 作用 |
|---|---|
| `sheet watch` | 实时监听改动：通过网页编辑器的协同长连接，每个改动输出一行 JSON（谁、什么时候、改了什么），断线自动重连并补回漏掉的改动 |
| `sheet create` | 新建电子表格（可一步写入初始数据、给第一个子表改名） |
| `sheet list` | 列出能找到的电子表格（最近访问前 100 项 + 我的空间根目录前 200 项里的，去重） |
| `sheet info` | 表格的云盘元信息（标题、所有者、创建/修改时间等，服务端原样） |
| `sheet rename` | 修改电子表格的标题（云盘文件名） |
| `sheet workbook-export` | 导出整个表格为 xlsx，或一个子表为 csv（可只导出不下载） |
| `sheet workbook-import` | 把本地 xlsx / xls / csv 导入为一个新的电子表格 |
| `sheet revision` | 表格当前版本号（每次提交 +1） |
| `sheet sheets` | 子表列表：ID、名称、顺序、行列数、冻结、隐藏、网格线、标签颜色 |
| `sheet sheet-info` | 子表布局：行高/列宽（非默认的）、隐藏行列、合并单元格、行列分组、冻结、筛选、各类对象数量（可只取某几类、只看一个区域） |
| `sheet read` | 读取单元格：整个子表，或指定区域（附带二维数组）；公式单元格带计算结果 |
| `sheet cells-get` | 一次读多个区域（可跨子表）：值、公式、可选格式/批注/校验 |
| `sheet csv-get` | 把区域读成 CSV 文本（不写区域 = 子表里有数据的范围） |
| `sheet table-get` | 按「第一行是表头」读成带类型的表格（与 table-put 相同的格式，可直接回写或转 DataFrame） |
| `sheet cells-search` | 查找单元格（默认所有可见子表；可限定子表/区域；区分大小写、整格、正则、公式文本；按单元格显示的文本匹配） |
| `sheet dropdown-get` | 读区域里的下拉/数据校验配置（相同配置的单元格合并在一起） |
| `sheet formula-verify` | 检查公式：汇总所有错误值（#DIV/0! #N/A #VALUE! #REF! #NAME? #NUM! #NULL! #ERROR …）与尚未算出结果的公式 |
| `sheet set` | 写一个单元格（默认按文本写；--raw 写数字/布尔/清空）；保留单元格原有格式 |
| `sheet set-many` | 一次写多个单元格：{"A1": 值, "Sheet2!B2": 值, …}（一个变更集，原子） |
| `sheet cells-set` | 写一块单元格：值 / 公式 / 样式 / 批注 / 数据校验（不重置其他格式；子表不够大时自动扩展） |
| `sheet cells-batch-set` | 一次写多个区域（可跨子表），一个变更集原子提交 |
| `sheet csv-put` | 把 CSV 粘贴到起始单元格（数字/TRUE/FALSE 自动识别，= 开头为公式；子表不够大时自动扩展） |
| `sheet table-put` | 写带类型的表格（表头 + 行；数字、布尔、日期保持类型；按名称匹配子表，不存在就新建） |
| `sheet styles-put` | 按官方 +styles-put 的格式批量设置格式：单元格样式、行高列宽、合并、冻结（一个变更集原子提交） |
| `sheet cells-set-style` | 设置区域内每个单元格的格式（只改给出的项，值/公式/其他格式不动） |
| `sheet cells-batch-set-style` | 不同区域设不同格式，一个变更集原子提交 |
| `sheet cells-clear` | 清除区域：内容（值和公式）、格式，或全部（含批注、下拉校验） |
| `sheet cells-batch-clear` | 一次清除多个区域（可跨子表），一个变更集原子提交 |
| `sheet note-set` | 给区域每个单元格设置批注（网页里单元格右上角的批注，只自己写入，不会通知任何人） |
| `sheet note-clear` | 清除区域里的批注 |
| `sheet dropdown-set` | 给区域设置下拉列表（选项列表或引用区域；可多选；胶囊颜色默认用网页内置 10 色轮换） |
| `sheet dropdown-update` | 把同一个下拉配置装到多个区域（可跨子表；已有的校验被替换），一个变更集原子提交 |
| `sheet dropdown-delete` | 清除区域里的下拉/数据校验（单元格的值保留） |
| `sheet validation-set` | 设置数据校验：数字范围、日期范围、文本长度、复选框 |
| `sheet cells-replace` | 查找并替换（范围同 cells-search；按显示文本匹配；一个变更集原子提交；常规格式的数字替换后仍是数字时保持数字类型） |
| `sheet cells-merge` | 合并单元格（整块合并、按行合并、按列合并） |
| `sheet cells-unmerge` | 取消区域内的所有合并 |
| `sheet rows-resize` | 设置行高（像素；auto = 自适应） |
| `sheet cols-resize` | 设置列宽（像素，不是 Excel 字符宽度） |
| `sheet dim-insert` | 插入空行/空列（默认插在给定行/列前面；新行列沿用该行列的行高/列宽，可选沿用前/后一行列的格式） |
| `sheet dim-delete` | 删除行/列（下面/右边的内容上移/左移） |
| `sheet dim-hide` | 隐藏行/列 |
| `sheet dim-unhide` | 取消隐藏行/列 |
| `sheet dim-group` | 把行/列建成分组（可折叠的大纲），可直接建成折叠状态 |
| `sheet dim-ungroup` | 取消行/列分组（只取消给定范围，分组其余部分保留） |
| `sheet dim-move` | 把连续的若干行/列整体移到另一个位置（放在 --to 给的行/列前面，其余行列顺移） |
| `sheet dim-freeze` | 冻结前 N 行 / 前 N 列（设置的是整个冻结状态；--rows 0 --cols 0 取消冻结） |
| `sheet sheet-create` | 新建子表（可指定位置和初始行列数） |
| `sheet sheet-copy` | 复制子表：值、公式、格式、批注、数据校验、合并、行高列宽、隐藏行列、分组、冻结、标签颜色、网格线 |
| `sheet sheet-delete` | 删除子表 |
| `sheet sheet-rename` | 重命名子表 |
| `sheet sheet-move` | 调整子表顺序 |
| `sheet sheet-hide` | 隐藏子表（不在标签栏显示） |
| `sheet sheet-unhide` | 取消隐藏子表 |
| `sheet sheet-set-tab-color` | 设置/清除子表标签颜色 |
| `sheet sheet-hide-gridline` | 隐藏子表网格线 |
| `sheet sheet-show-gridline` | 显示子表网格线 |
| `sheet range-copy` | 复制区域到新位置（可跨子表；公式相对引用随位置调整；目标区域先按粘贴类型清空） |
| `sheet range-move` | 剪切区域粘贴到新位置（可跨子表；引用它的公式自动跟随） |
| `sheet range-fill` | 按源区域自动填充目标区域（向下/上/左/右；复制、等差、等比序列） |
| `sheet range-sort` | 按一列或多列对区域内的行排序（服务端整行重排，公式/格式随行移动） |
| `sheet cond-format-create` | 新建条件格式 |
| `sheet cond-format-list` | 列出条件格式规则（规则格式与 create 的参数一致，可直接用于 update） |
| `sheet cond-format-update` | 修改条件格式（读-改-写：没给的参数保持原值，格式按项合并） |
| `sheet cond-format-delete` | 删除条件格式规则 |
| `sheet filter-create` | 给子表建筛选（每个子表一个；区域第一行是表头），可同时设置筛选条件 |
| `sheet filter-list` | 列出各子表的筛选（区域与条件） |
| `sheet filter-update` | 改筛选：覆盖区域和所有条件（不给条件 = 只保留筛选按钮、显示全部） |
| `sheet filter-delete` | 删除子表的筛选（所有行恢复显示） |
| `sheet filter-view-create` | 新建筛选视图（只影响打开该视图的人，不改变别人看到的内容） |
| `sheet filter-view-list` | 列出筛选视图 |
| `sheet filter-view-update` | 改筛选视图的名称、区域、条件（给了条件就覆盖全部旧条件） |
| `sheet filter-view-delete` | 删除筛选视图 |
| `sheet sparkline-create` | 新建一组迷你图（每个单元格一个，组内共用类型/颜色） |
| `sheet sparkline-list` | 列出迷你图组 |
| `sheet sparkline-update` | 改迷你图组的类型/颜色/线宽，或某些迷你图的数据区 |
| `sheet sparkline-delete` | 删除整组迷你图，或组里的某几个 |
| `sheet chart-create` | 新建图表（数据区域：第一行表头，第一列类别，其余列为系列），可一步设好标题、图例、堆叠、平滑、标签、坐标轴、配色 |
| `sheet chart-list` | 列出图表（类型、标题、数据区、位置大小） |
| `sheet chart-update` | 修改图表：只改给出的设置，其余（含网页里设的颜色、坐标轴、各系列样式）保持不变；也可换数据区、类型、位置大小 |
| `sheet chart-delete` | 删除图表 |
| `sheet batch-chart-create` | 一次建多个图表（每项同 chart-create；某项失败不影响其他项，除非 --stop-on-error） |
| `sheet batch-chart-update` | 一次改多个图表的设置或数据区（每项同 chart-update；某项失败不影响其他项，除非 --stop-on-error） |
| `sheet pivot-create` | 新建数据透视表（源数据第一行是字段名；不给 --cell 时新建一个「数据透视表」子表放在 A1） |
| `sheet pivot-list` | 列出数据透视表（位置、源数据、行/列/筛选/值字段） |
| `sheet pivot-update` | 修改透视表的行/列/筛选/值字段（没给的保持不变；行/列/筛选给 "" 清空该列表；位置不能改） |
| `sheet pivot-delete` | 删除数据透视表（自动新建的子表不会一起删，需要时用 sheet-delete） |
| `sheet float-image-create` | 插入浮动图片（悬浮在单元格上方；本地图片自动上传为表格图片） |
| `sheet float-image-list` | 列出浮动图片 |
| `sheet float-image-update` | 移动/缩放浮动图片，或换图（没给的保持不变） |
| `sheet float-image-delete` | 删除浮动图片 |
| `sheet cells-set-image` | 把图片放进单元格（单元格图片，随单元格移动；本地图片自动上传） |
| `sheet history-list` | 编辑历史（版本列表：谁在什么时候做了什么，对应哪些版本号） |
| `sheet history-revert` | 把表格恢复到某条历史记录的状态（异步任务；默认等它完成） |
| `sheet history-revert-status` | 查询恢复任务状态 |
| `sheet changeset-get` | 读取两个版本之间的原始变更集（每个版本做了哪些编辑动作），用于审查一次修改 |
| `sheet batch-update` | 把多个写操作合成一个变更集原子提交（全部成功才写入，任何一步出错都不写） |

</details>

<details>
<summary><b>slides</b>：幻灯片：读取（JSON / XML）、新建、增删改页面与元素、图片上传下载、页面截图、历史版本与回滚，15 条</summary>

| 命令 | 作用 |
|---|---|
| `slides get` | 读取整个演示文稿或一页，输出结构化 JSON：页面顺序、背景、备注、每个元素的类型 / 位置 / 大小 / 旋转 / 文字和样式 / 图片 / 表格 |
| `slides xml-get` | 读取整个演示文稿（&lt;presentation&gt;）或一页（&lt;slide&gt;）的 XML |
| `slides create` | 新建演示文稿（放在我的空间或指定文件夹），可同时写入初始页面：完整 XML / JSON，或简单大纲（标题 + 要点） |
| `slides add-slide` | 新增一页（默认加在最后），页面里可以有文本框、形状、线条、图片、表格、背景和备注 |
| `slides delete-slide` | 删除一页 |
| `slides move-slide` | 调整页面顺序：把一页移到第 n 页，或移到某一页前面 |
| `slides update-slide` | 用一整页内容覆盖一页（保留 slide\_id 和页码），按 id 保留的元素原地更新 |
| `slides replace-slide` | 按元素替换 / 插入 / 删除（一页内，一次原子提交），不提到的元素不动 |
| `slides replace-pages` | 重建多页：每页在原位置换成按新内容新建的页面（slide\_id 和元素 id 都会变） |
| `slides media-upload` | 上传一张本地图片到演示文稿，得到 file\_token（写在 &lt;img src="…"&gt;） |
| `slides media-download` | 按 file\_token 下载演示文稿里的图片到本地，返回 sha256 |
| `slides screenshot` | 把页面的服务端渲染图（JPEG）保存到本地，一次最多 10 页；也可直接渲染一段 &lt;slide&gt; XML 预览 |
| `slides history-list` | 列出历史版本（新的在前） |
| `slides history-revert` | 把演示文稿回滚到某个历史版本（默认等回滚完成再返回） |
| `slides history-revert-status` | 查询回滚任务状态 |

</details>

<details>
<summary><b>mindnote</b>：思维笔记：读取节点树，增加 / 修改 / 移动 / 复制 / 删除节点，样式、标题级别、文字颜色、折叠，结构和连线，图片上传下载，导出 .mm / .md / .opml，导入 XMind / FreeMind / OPML，15 条</summary>

| 命令 | 作用 |
|---|---|
| `mindnote watch` | 实时监听改动：通过网页编辑器的协同长连接，每个改动输出一行 JSON（谁、什么时候、改了什么），断线自动重连并补回漏掉的改动 |
| `mindnote get` | 读取整棵节点树：顺序、ID、文字（含样式）、备注、完成、高亮、折叠、图片 |
| `mindnote nodes` | 官方同款：nodes list 列出全部节点（扁平列表），nodes create 批量新建 / 更新节点 |
| `mindnote add` | 新增一个节点：顶层或某节点的子节点，可指定位置；可带样式（--markdown）、备注、完成、高亮、标题级别、文字颜色、图片 |
| `mindnote update` | 修改一个节点：文字（可带样式）、备注、完成、折叠、高亮、标题级别、文字颜色，追加 / 清空图片、改图片显示宽度 |
| `mindnote move` | 移动节点（连同它的全部子节点）：换父节点、调到某节点前后，或在原父节点下调整顺序 |
| `mindnote copy` | 复制一个节点连同它的全部子节点（网页的“创建副本”）：默认放在原节点后面 |
| `mindnote delete` | 删除节点（连同全部子节点）；可一次删多个 |
| `mindnote settings` | 思维导图的结构和连线（网页“结构和风格”面板）：读取或修改 |
| `mindnote collapse` | 批量折叠：全部、展开到第 n 级（网页“展开到第 n 级”），或指定的几个节点 |
| `mindnote expand` | 批量展开：全部节点，或指定的几个节点 |
| `mindnote image-upload` | 上传一张本地图片到思维笔记的图片存储，得到图片 token（给 nodes create 的 images 用） |
| `mindnote image-download` | 下载思维笔记里的一张图片（按图片 token）到本地，返回 sha256 |
| `mindnote export` | 导出到本地文件：FreeMind（.mm，和网页导出的结构一样）、Markdown、OPML |
| `mindnote import` | 把 XMind / FreeMind / OPML 文件导入成一个新的思维笔记（网页云盘的“导入为思维笔记”） |

</details>

<details>
<summary><b>whiteboard</b>：画板（读取、导出 JSON/源码/SVG、用 PlantUML/Mermaid/SVG/DSL/流程图写入、删除节点、清空），7 条</summary>

| 命令 | 作用 |
|---|---|
| `whiteboard watch` | 实时监听改动：通过网页编辑器的协同长连接，每个改动输出一行 JSON（谁、什么时候、改了什么），断线自动重连并补回漏掉的改动 |
| `whiteboard read` | 读取画板内容：图形、文字、连线（两端连着哪个节点）、PlantUML/Mermaid 图（同 docs whiteboard） |
| `whiteboard export` | 导出画板：原始节点 JSON、PlantUML/Mermaid 源码，或 SVG |
| `whiteboard update` | 往画板写内容：PlantUML、Mermaid、SVG（服务端解析成可编辑节点）、官方 DSL / OpenAPI 节点、流程图 DSL，或导出的原始节点 JSON |
| `whiteboard draw` | 用本工具的流程图 DSL 画图形和连线（同 docs whiteboard-draw） |
| `whiteboard delete-nodes` | 删除画板上的节点（连同它的子节点） |
| `whiteboard clear` | 清空画板（删除全部节点） |

</details>

<details>
<summary><b>calendar</b>：日历（日程增删改查、重复日程、参与人/RSVP、搜索、忙闲与推荐时间、会议室、视频会议、分享/加入/转让、日历管理），25 条</summary>

| 命令 | 作用 |
|---|---|
| `calendar list` | 你能看到的日历（主日历、你建的日历、订阅的日历等；已删除的日历不列出） |
| `calendar events` | 日程列表（每个日程 / 重复系列一条，按开始时间升序），可按日历和时间范围过滤；看某段时间里的每一次用 calendar agenda / instances |
| `calendar agenda` | 日程安排：一个日历（默认主日历）一段时间（默认今天）里的每一次日程，重复日程展开成每一次，按开始时间排序 |
| `calendar event` | 日程详情：标题、描述（纯文本和 Markdown）、起止和时区、全天、重复规则、地点、组织者、参与人及回复、参与人权限、视频会议、签到（链接、数据表、已签人数）、提醒、可见性、忙闲、附件、所在日历 |
| `calendar instances` | 时间窗口内的日程实例（重复日程展开成每一次），可只看某个日程；instanceKey 可直接当 &lt;event&gt; 用来改/删某一次 |
| `calendar create` | 在你的日历上创建日程：普通/全天、时区、地点、纯文本或 Markdown 描述、附件、提醒、重复规则、可见性、忙闲、颜色、Lark 视频会议或第三方会议链接、签到、参与人（用户、整个群、外部邮箱，可标成可选参加；含其他租户的用户）、参与人权限 |
| `calendar update` | 修改日程（只有组织者副本能改）：任意字段、纯文本或 Markdown 描述、附件、视频会议或第三方会议链接、签到、参与人（用户、群、外部邮箱，可选 / 必须参加）、参与人权限、会议室；重复日程可只改这一次 / 这次及以后 / 全部（参与人也可以只改某一次或这次及以后） |
| `calendar delete` | 删除日程（不可撤销，须 --yes 确认；组织者副本：删掉日程本身）；重复日程可只删这一次 / 这次及以后 / 整个系列；被邀请的日程：从你的日历退出 |
| `calendar attendees` | 日程参与人列表（分页），含每人的回复状态；群参与人单独列出，带从群里进来的每个人 |
| `calendar rsvp` | 回复日程邀请：接受 / 拒绝 / 待定（在你自己日历上的那份副本上回复） |
| `calendar search` | 按关键词搜日程，可按时间范围、日历、参与人、群过滤 |
| `calendar freebusy` | 任意用户的忙闲：合并后的忙碌时段 / 原始日程与回复 / 每人空闲 / 共同空闲 |
| `calendar suggest` | 推荐会议时间：服务端按参与人忙闲给出可约时段 |
| `calendar rooms` | 会议室：楼宇列表和会议室列表（可按楼宇；给时间时带占用状态） |
| `calendar room-find` | 找某时段空闲的会议室（只读；预定用 create --room / update --add-room） |
| `calendar meeting` | 日程的视频会议信息：会议链接、会议号、VC 会议 ID、会议纪要文档 |
| `calendar share` | 日程的分享链接、token 和分享文案（别人可凭链接加入） |
| `calendar join` | 凭分享 token / 链接加入日程（加到你的主日历并接受） |
| `calendar transfer` | 把日程的组织者转给某人（需 --yes；只能转整个系列） |
| `calendar primary` | 你的主日历信息 |
| `calendar info` | 某个日历的信息（名称、描述、时区、颜色、公开范围、你的权限） |
| `calendar create-calendar` | 新建你自己的日历（默认私密：别人看不到任何内容） |
| `calendar update-calendar` | 修改你拥有的非主日历：名称、描述、颜色、公开范围、备注名、时区（只改给出的字段） |
| `calendar delete-calendar` | 删除你拥有的非主日历（连同其中所有日程；需 --yes） |
| `calendar search-calendars` | 搜日历：同事的主日历（按人名）和共享日历（按日历名） |

</details>

<details>
<summary><b>task</b>：任务（我负责的/与我相关、详情、编辑、负责人/关注人、评论与 @、子任务、搜索、清单与成员、分组、附件、自定义字段），53 条</summary>

| 命令 | 作用 |
|---|---|
| `task list` | “我负责的”任务列表（和网页“我负责的”一致），默认只看未完成的，可按截止时间/创建时间/标题过滤 |
| `task related` | 与我相关的任务（我创建的、我负责的、我关注的都算，含子任务），可按关系、完成状态、时间、标题过滤，可翻页 |
| `task create` | 创建任务（默认负责人是你自己，出现在“我负责的”里），可带描述、开始/截止时间、全天、提醒、负责人、关注人、所属清单 |
| `task get` | 任务详情：标题、描述、开始/截止、全天、提醒、完成状态、创建人、负责人、关注人、父任务、子任务、所属清单、附件、自定义字段值、评论数、创建/更新时间 |
| `task update` | 编辑任务：标题、描述、开始/截止时间（设置或清除）、全天/非全天、提醒；只改你给出的字段 |
| `task reminder` | 设置或去掉任务的提醒（和 task update --reminder 是同一个修改） |
| `task complete` | 标记为已完成（子任务也一样用这个） |
| `task uncomplete` | 恢复为未完成 |
| `task delete` | 删除任务（子任务也一样用这个）；默认只删你创建、没有别人参与的任务 |
| `task assign` | 添加负责人（默认是你自己） |
| `task unassign` | 去掉负责人（默认去掉你自己；任务会离开你的“我负责的”，但你仍是创建人/关注人时在 task related 里还能看到） |
| `task comments` | 任务的评论（最新的 N 条，按时间从旧到新），已删除的不显示 |
| `task comment` | 给任务发一条评论（纯文本，可多行，可 @ 人），或回复某条评论 |
| `task comment-edit` | 修改你自己的评论（可 @ 人） |
| `task comment-delete` | 删除你自己的评论 |
| `task subtasks` | 任务的子任务（与网页顺序一致），已删除的不显示 |
| `task subtask-create` | 在你自己的任务下新建子任务（和网页“添加子任务”一样默认不设负责人） |
| `task set-parent` | 把已有任务挪到另一个任务下面当子任务，或用 none 让它重新变成独立任务 |
| `task search` | 按关键词搜索你能看到的任务（标题/描述；含子任务，不含已删除），可再按完成状态、截止时间、创建人/负责人/关注人过滤 |
| `task follow` | 关注任务（默认是你自己；你创建的任务默认已关注），也可以把别人加为关注人 |
| `task unfollow` | 取消关注任务（默认是你自己），也可以去掉别人 |
| `task tasklists` | 你能看到的任务清单（自己建的和别人共享给你的），可按名称过滤 |
| `task tasklist-create` | 新建任务清单（放在侧边栏清单分组最上面，和网页“新建清单”一样），可同时加成员 |
| `task tasklist-rename` | 清单改名 |
| `task tasklist-delete` | 删除清单（清单里的任务保留，只是不再属于这个清单；清单的自定义字段随清单一起消失） |
| `task tasklist-archive` | 归档清单（网页侧边栏清单菜单里的“归档”；清单和任务都保留，移到“任务清单 &gt; 已归档”） |
| `task tasklist-unarchive` | 取消归档（网页里已归档清单菜单的“取消归档”） |
| `task tasklist-transfer` | 把你的清单的所有权转给清单的另一个成员（网页“分享 → 成员权限 → 设为所有者”）；转移后你变成可编辑成员 |
| `task tasklist-tasks` | 清单里的任务（与网页清单顺序一致） |
| `task tasklist-add` | 把一个或多个任务加进清单（默认放进清单的默认分组）；任务已在清单里而给了 --section 时就是把它挪到那个分组 |
| `task tasklist-remove` | 把任务移出清单（任务本身不删） |
| `task tasklist-members` | 查看清单成员（不带 --add/--remove/--set 时只读）；或添加、移除、整体设置成员 |
| `task sections` | 清单的分组（自定义分组），或用 my 看“我负责的”里的分组；按网页顺序排列 |
| `task section-get` | 按分组 guid 查分组（在“我负责的”和你能看到的所有清单里找） |
| `task section-create` | 在清单（或“我负责的”）里新建分组 |
| `task section-rename` | 分组改名 |
| `task section-reorder` | 调整分组顺序：把分组挪到同一个清单（或“我负责的”）里另一个分组的前面或后面（网页里拖动分组） |
| `task section-delete` | 删除分组（分组里的任务不删，自动回到默认分组） |
| `task section-tasks` | 分组里的任务（与网页按“自定义分组”分组时的顺序一致） |
| `task section-move` | 把任务挪进某个分组（清单的分组：任务不在清单里时会先加进清单；“我负责的”的分组：只能挪你负责的任务） |
| `task attachments` | 任务的附件列表（task get 里也有） |
| `task attachment-upload` | 上传本地文件作为任务附件（和网页“添加附件”一样，文件存在云空间里） |
| `task attachment-download` | 下载任务附件到本地 |
| `task attachment-delete` | 删除任务附件（云空间里的文件也一起删掉，之后下载报 404） |
| `task fields` | 清单的自定义字段（字段类型、选项、数字格式等） |
| `task field-get` | 按 key 查一个自定义字段 |
| `task field-create` | 在清单上新建自定义字段（网页提供的 6 种类型都支持：文本、数字、单选、多选、人员、日期） |
| `task field-update` | 修改自定义字段：名称和该类型的设置（类型不能改；选项用 field-option-add / field-option-update） |
| `task field-add` | 把一个已有的自定义字段也加到另一个清单上 |
| `task field-remove` | 把自定义字段从清单上移除；从最后一个清单移除后字段就被删掉（不能恢复，任务上的值也一起消失） |
| `task field-option-add` | 给单选/多选字段加一个选项 |
| `task field-option-update` | 修改单选/多选字段的一个选项（改名、改颜色、隐藏/取消隐藏） |
| `task field-set` | 设置（或用 --clear 清空）任务的自定义字段值；字段必须在任务所在的某个清单上 |

</details>

<details>
<summary><b>mail</b>：邮件（Lark 邮箱：阅读、搜索、发送/回复/转发、附件、草稿、定时发送、标签/文件夹、收信规则、签名、已读回执、新邮件监听），68 条</summary>

| 命令 | 作用 |
|---|---|
| `mail me` | 当前邮箱账号：显示名、邮箱地址、租户、客户端配置 |
| `mail mailboxes` | 本账号可用的邮箱地址：主地址、默认发件地址、别名、授权地址、公共邮箱（只读） |
| `mail settings` | 邮箱设置原始数据（别名、签名、客户端配置等，服务端原样） |
| `mail labels` | 系统标签、自定义标签和文件夹，以及各自的未读数 |
| `mail list` | 按标签/文件夹列出邮件会话（最新在前），可翻页 |
| `mail thread` | 一个会话里的全部邮件（含正文） |
| `mail get` | 读取邮件（收件人、标签、附件、内嵌图片、优先级、回执请求、纯文本和 HTML 正文）；可一次读多封 |
| `mail search` | 邮件搜索（关键词 + 发件人/收件人/主题/标签条件）；默认搜全部邮件，包括回收站，每条结果是一个会话并给出所在位置 folder；可翻页 |
| `mail triage` | 邮件速览：每封邮件一行（date / from / subject / messageId），可按文件夹、标签、未读、附件、时间、发件人、收件人、关键词筛选 |
| `mail recipients` | 收件人查找/联想：按姓名或邮箱搜同事、群、外部地址（与网页写信时输入收件人的联想相同） |
| `mail attachments` | 列出一封邮件的附件和内嵌图片（名称、大小、key） |
| `mail download` | 下载邮件附件到本地（返回每个文件的 sha256） |
| `mail send` | 发送邮件（真实发信），可带附件、内嵌图片、别名发件、优先级、已读回执请求、定时发送 |
| `mail draft` | 保存草稿（不发送）；可带签名、日历邀请；带 --draft 时整体覆盖已有草稿 |
| `mail edit-draft` | 部分修改草稿：只改给出的部分，其余（收件人、正文、引用原文、签名、附件、优先级、回复关系……）原样保留；也能只查看（--inspect） |
| `mail send-draft` | 发送已有草稿，可一次发多份（每份一个结果），或定时发送 |
| `mail delete-draft` | 删除草稿 |
| `mail reply` | 回复（主题自动加 Re:；归入同一会话）；--all 回复全部；可存为草稿、带附件、定时发送 |
| `mail reply-all` | 回复全部：原发件人 + 原收件人和抄送（去掉自己）；--remove 去掉其中几个人 |
| `mail forward` | 转发邮件：带原文引用和原附件（附件不重新上传，直接引用原文件） |
| `mail scheduled` | 列出定时发送中的邮件（按发送时间先后） |
| `mail cancel-schedule` | 取消定时发送：邮件变回草稿（不删除，可再编辑/发送/删除） |
| `mail recall` | 撤回已发送的邮件（仅 Lark 自有邮箱发出的邮件） |
| `mail recall-status` | 撤回状态：邮件投递状态 + 服务端撤回任务详情 |
| `mail send-status` | 发送状态：投递状态、定时时间、标签，以及逐收件人投递状态（Lark 投递的邮件） |
| `mail mark-read` | 会话标为已读（可一次多个） |
| `mail mark-unread` | 会话标为未读（可一次多个） |
| `mail flag` | 加旗标（FLAGGED，可一次多个） |
| `mail unflag` | 去掉旗标（可一次多个） |
| `mail label` | 给会话加/去标签（系统标签或自定义标签 ID，可一次多个会话） |
| `mail modify` | 改整个会话的标签或文件夹，每个 ID 一个结果 |
| `mail move` | 移动会话：回收件箱、归档，或移到自定义文件夹（可一次多个） |
| `mail trash` | 把会话移到回收站（可一次多个） |
| `mail untrash` | 把会话从回收站恢复（可一次多个） |
| `mail msg-read` | 只把会话里的这几封标为已读（不影响同会话其他邮件） |
| `mail msg-unread` | 只把这几封标为未读 |
| `mail msg-flag` | 只给这几封加旗标 |
| `mail msg-unflag` | 只去掉这几封的旗标 |
| `mail msg-label` | 给单封邮件加/去标签 |
| `mail msg-modify` | 改单封邮件的标签或文件夹，每个 ID 一个结果 |
| `mail msg-move` | 只移动会话里的这几封（收件箱 / 归档 / 文件夹） |
| `mail msg-trash` | 只把这几封移到回收站（同会话其他邮件不动） |
| `mail msg-untrash` | 把单封邮件从回收站恢复 |
| `mail label-create` | 新建自定义标签，可选颜色 |
| `mail label-update` | 修改自定义标签的名字和 / 或颜色（没给的保持不变） |
| `mail label-rename` | 重命名自定义标签（颜色不变；同时改颜色用 label-update） |
| `mail label-delete` | 删除自定义标签（邮件本身不删；只是去掉该标签） |
| `mail folder-create` | 新建自定义文件夹（顶层或某个文件夹下面） |
| `mail folder-rename` | 重命名自定义文件夹 |
| `mail folder-move` | 把自定义文件夹移到另一个文件夹下面，或移回顶层 |
| `mail folder-delete` | 删除自定义文件夹和它的子文件夹，里面的邮件移到回收站 |
| `mail rules` | 收信规则列表（按执行顺序） |
| `mail rule-get` | 查看一条收信规则 |
| `mail rule-create` | 新建收信规则（新邮件到达时自动执行） |
| `mail rule-update` | 修改收信规则：只改给出的部分 |
| `mail rule-enable` | 启用规则 |
| `mail rule-disable` | 停用规则（保留；不删除） |
| `mail rule-reorder` | 调整规则执行顺序 |
| `mail rule-delete` | 删除规则 |
| `mail signature` | 签名列表或一个签名的详情（电脑端 pc、移动端 mobile） |
| `mail signature-set` | 设置签名（默认电脑端；--mobile 改移动端） |
| `mail signature-delete` | 清空并停用签名（默认电脑端） |
| `mail settings-restore` | 用 --backup 存下的文件把邮箱设置按原字节恢复 |
| `mail send-receipt` | 给请求了已读回执的邮件发回执（回到原发件人；同一会话） |
| `mail decline-receipt` | 拒绝发送已读回执（只去掉“待回执”标记；不发任何邮件） |
| `mail share` | 把邮件（或整个会话）的摘要发到 IM 会话（默认发给自己） |
| `mail watch` | 实时监听新邮件：每封新邮件输出一行 JSON（NDJSON） |
| `mail lint-html` | 本地检查/清理邮件 HTML（不联网）：去掉脚本、事件属性、表单控件等，提示不兼容写法 |

</details>

<details>
<summary><b>approval</b>：审批（原生审批：查定义、发起、处理、评论、抄送），24 条</summary>

| 命令 | 作用 |
|---|---|
| `approval me` | 审批系统里的当前用户（userId、openId、租户、是否审批管理员） |
| `approval definitions` | 列出你可以发起的审批定义（可按名称关键词过滤） |
| `approval definition` | 审批定义详情：表单字段（id/名称/类型/是否必填/选项）和需要发起人自选审批人的节点 |
| `approval preview` | 预览一次发起会走的审批流程（每个节点的审批人/抄送人），只读，不会创建单据 |
| `approval create` | 发起原生审批单（真实提交，会通知审批人；创建后不能删除） |
| `approval tasks` | 审批中心列表：待办、已办、我发起的、抄送我的（未读/已读）、草稿 |
| `approval counts` | 审批角标数：待我审批、抄送我未读、草稿 |
| `approval get` | 审批单详情：状态、表单、流程节点、时间线、加签/退回记录、评论、可执行操作 |
| `approval approve` | 同意（你必须是当前节点的待处理审批人），可同时修改本节点允许审批人编辑的字段 |
| `approval reject` | 拒绝（单据随即结束为 REJECTED） |
| `approval transfer` | 把你的审批任务转交给别人 |
| `approval add-sign` | 加签：在当前节点前/后/并行增加审批人 |
| `approval remove-sign` | 减签：去掉之前加签进来的审批人 |
| `approval rollback` | 退回：把单据退回到发起人或之前的节点 |
| `approval resubmit` | 重新提交被退回到发起人的单据（可同时修改允许编辑的字段） |
| `approval cancel` | 撤回：发起人撤回审批中的单据（结束为 CANCELED） |
| `approval cc` | 追加抄送人（审批中或已结束的单据都可以，前提是定义允许抄送） |
| `approval cc-read` | 把“抄送我”的这张单据标记为已读（从 cc-unread 移到 cc-read） |
| `approval read` | 把你的审批任务标记为已读（审批人列表里的已读标记） |
| `approval remind` | 催办：提醒当前待处理的审批人 |
| `approval revert` | 撤销已通过的单据（发起人在审批通过后申请撤销） |
| `approval comments` | 单据的评论列表（已删除的不显示） |
| `approval comment` | 发表评论，可以 @ 人 |
| `approval delete-comment` | 删除自己的一条评论 |

</details>

<details>
<summary><b>vc</b>：视频会议记录、录制（妙记）和智能纪要（只读），以及你所在会议的会中消息/表情/倒计时，10 条</summary>

| 命令 | 作用 |
|---|---|
| `vc history` | 会议记录列表（最新的在前）：会议主题、时间、智能纪要文档 |
| `vc meeting` | 会议详情：会议号、起止时间、主持人、发起人、参会人及入会时间、录制（妙记 token）、智能纪要（noteId）、关联日程 |
| `vc recording` | 会议录制对应的妙记 token（minute\_token）：按会议 ID 或日程 ID 查 |
| `vc search` | 搜索你的会议历史：关键词（主题或 9 位会议号）、时间范围、发起人、参会人、会议室，可翻页 |
| `vc active` | 你当前正在参加的会议（任一设备上） |
| `vc events` | 会议记录时间线：开始、每位参会人首次入会、结束、智能纪要生成 |
| `vc note` | 智能纪要详情（也可写 note detail）：noteId、展示类型、纪要文档、文字记录文档、妙记、相关链接 |
| `vc note-transcript` | 下载智能纪要的逐字稿（文字记录）到文件（也可写 note transcript） |
| `vc message-send` | 往你正在参加的会议里发会中文本消息或会中表情（reaction） |
| `vc countdown` | 会中倒计时：设置、延长、提前结束、关闭倒计时窗口 |

</details>

<details>
<summary><b>note</b>：会议智能纪要（= vc note / vc note-transcript；只读），2 条</summary>

| 命令 | 作用 |
|---|---|
| `note detail` | 智能纪要详情（= vc note）：noteId、展示类型、纪要文档、文字记录文档、妙记、相关链接 |
| `note transcript` | 下载智能纪要的逐字稿（= vc note-transcript） |

</details>

<details>
<summary><b>minutes</b>：妙记：上传转写、详情（总结/待办/章节/逐字稿/关键词）、搜索、下载、编辑、删除，16 条</summary>

| 命令 | 作用 |
|---|---|
| `minutes get` | 妙记基本信息：标题、主人、时长、链接、处理状态、语言、能否编辑/下载、AI 产物类型、关键词 |
| `minutes detail` | 妙记 AI 产物：总结、待办、章节、逐字稿（带说话人和时间）、关键词、说话人；按选项选择要哪些 |
| `minutes list` | 妙记列表：全部 / 我的 / 分享给我的 / 回收站（按列表时间新的在前） |
| `minutes search` | 搜索妙记：关键词命中标题、AI 总结、逐字稿、参会人；可按主人、参会人、时间过滤，可翻页 |
| `minutes download` | 下载妙记的音视频文件（上传的原始文件），或只给下载链接 |
| `minutes upload` | 上传音视频生成妙记，等待转写完成（可选等 AI 总结） |
| `minutes wait` | 等妙记处理完成（上传超时后继续等），可选等 AI 总结 |
| `minutes update` | 修改妙记标题 |
| `minutes summary` | 用你给的内容替换 AI 总结 |
| `minutes todo` | 增加、修改（内容/完成状态）、删除妙记里的待办 |
| `minutes word-replace` | 在逐字稿里批量替换词语（全部出现处） |
| `minutes speakers` | 说话人列表（speaker-replace 要用的 speakerId） |
| `minutes speaker-replace` | 把一个说话人的全部发言改绑为你自己（只能绑到当前登录用户） |
| `minutes delete` | 删除妙记（移到回收站；--permanent 彻底删除） |
| `minutes restore` | 从回收站恢复妙记 |
| `minutes apply-permission` | 向妙记所有者申请查看权限（会通知所有者） |

</details>

<details>
<summary><b>okr</b>：OKR（只读），3 条</summary>

| 命令 | 作用 |
|---|---|
| `okr me` | OKR 系统里的当前用户（ID、姓名、邮箱、OKR 租户、付费状态、人员类型、OKR 服务域名） |
| `okr periods` | 租户的 OKR 周期列表 |
| `okr list` | 某人的 OKR（默认自己），按周期分组，内容为服务端原样数据 |

</details>

<details>
<summary><b>其他</b>：更新、账号管理、帮助和通用请求，7 条</summary>

| 命令 | 作用 |
|---|---|
| `api` | 用当前登录态调用任意网页端接口（自动带 cookie、UA、Referer/Origin） |
| `call` | 旧用法：等同 api &lt;method&gt; https://&lt;host&gt;&lt;path&gt; --data &lt;json&gt; |
| `update` | 更新到最新版本：下载、校验、确认能运行后才替换，失败时保留原来的版本。--check 只查看有没有新版本 |
| `map` | 功能清单（JSON）：每个模块的全部命令和一句话说明，取自帮助，总是和当前版本一致 |
| `help` | 帮助：不带参数列出全部命令；带模块/命令显示参数、选项、输出格式和示例 |
| `profile` | 命名账号管理：列出、登录新增、删除、改名 |
| `completion` | 输出 shell 命令补全脚本：模块、命令、选项，以及 --format / --profile 的值 |

</details>

<!-- /commands -->

## 卸载

```bash
curl -fsSL https://raw.githubusercontent.com/kai648846760/user-lark-cli/main/install.sh | bash -s -- --uninstall
```

登录数据会留在 `~/.user-lark-cli`，不再需要就把这个目录删掉。

## 常见问题

**下载很慢，或者连不上 GitHub**：先设置代理，再运行安装或更新命令，例如 `export https_proxy=http://127.0.0.1:7890`（端口换成你的代理端口）。下载中断时重新运行同一条命令即可。

**提示 `command not found`**：重新打开一个终端再试。

**手机不在身边，或者扫不了码**：运行 `user-lark-cli auth login --browser`，用浏览器登录，见[登录](#登录)。

**提示登录已失效**：重新[登录](#登录)一次。

**其他问题**：到 [Issues](https://github.com/kai648846760/user-lark-cli/issues) 反馈，写上你运行的命令、完整报错和 `user-lark-cli --version` 的结果。发之前请去掉姓名、ID、链接等个人和公司信息。

## 许可

可以免费使用，源代码不公开，不能转售或再分发，详见 [LICENSE](LICENSE)。
