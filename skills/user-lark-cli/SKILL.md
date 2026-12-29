---
name: user-lark-cli
description: 用 user-lark-cli 以登录用户本人身份操作 Lark（飞书国际版）：消息与群、云文档/云空间/知识库、电子表格、多维表格、日历、任务、邮件、审批、妙记与会议记录、实时事件。不需要开放平台应用、机器人或 OAuth。当用户要在终端里读写自己的 Lark 数据，或要用官方 lark-cli 的写法（`<域> +<命令>`）但只有用户身份时使用。
---

# user-lark-cli

纯 user 身份的 Lark 命令行：登录一次（手机扫码或浏览器窗口），之后以你本人的身份调用网页端 / 客户端自己用的接口。能做的事和你在网页里能做的一样（看得到的才能读，有权限的才能改）。每条命令的参数、输出和例子都在帮助里：`user-lark-cli help`。

## 先确认能用

```bash
user-lark-cli auth status     # ok:true、cookieValid:true 才算已登录；keepalive 字段是后台续期任务的状态
```

- 没登录，两种办法：
  - 请用户自己在终端里运行 `user-lark-cli auth login`，用手机 Lark 扫码并确认。二维码要显示在用户看得到的终端里，不要替用户在后台运行。
  - 用户就在这台电脑前时，也可以由你在后台运行 `user-lark-cli auth login --browser`：屏幕上会打开一个浏览器窗口，请用户在里面登录（你不要代填账号密码），登录后窗口自动关闭，命令打印“登录成功”并以 0 退出；10 分钟没登录或窗口被关掉时退出码为 1。运行前先告诉用户会弹出窗口。
- 找不到命令：先试完整路径 `~/.local/bin/user-lark-cli`（刚装完时，已经打开的终端还没有新的 PATH）。
- 没安装，并且用户要求安装：`curl -fsSL https://raw.githubusercontent.com/kai648846760/user-lark-cli/main/install.sh | bash`。由 AI 助手运行时它只安装、不显示二维码，装完再请用户登录。
- 更新：`user-lark-cli update --check` 只查看有没有新版本（`updateAvailable`，`changes` 是更新内容）。`user-lark-cli update` 会替换程序，只在用户要求时运行；下载、校验、试运行都通过才替换，失败时保留旧版本。输出里的 `stillOld` 是还在用旧版本的进程（例如正在运行的 `watch`），重启后才用新版本。命令出错时 stderr 里如果在 `error:` 下面还有一行 `hint: 有新版本 …`，说明已有新版本、这个错误可能是 Lark 那边的改动造成的：告诉用户可以运行 `user-lark-cli update`，不要自己更新。

## 找命令

- `user-lark-cli help`：全部模块和命令一览；`help <模块>`、`<模块> <命令> --help`：参数、选项、输出格式、示例。
- `user-lark-cli help --json [模块] [命令]`：同样内容的 JSON，适合程序读取。
- 官方 lark-cli 的写法也能直接用：`user-lark-cli im +messages-send --chat-id <id> --text 你好`、`calendar +agenda`、`docs +fetch --doc <链接>`；`help <模块> +<命令>` 显示对应命令。帮助里没有的官方选项会在执行前报错，不会被当成正文；官方有、这里不提供的命令报 `not provided by this CLI` 和原因（例如只有应用机器人能用），不要换别的命令绕过。
- `event consume <EventKey>` / `event list` / `event schema <key>` = `watch --events …` / `watch list` / `watch schema`。
- 官方 API 命令（不带 `+` 的 `<模块> <资源> <方法>`，如 `calendar events get`）只有 `event consume` / `list` / `schema`、`wiki spaces list` / `get` / `get_node`、`mindnotes nodes list` / `create` 照原样运行；其余的在执行前报错，`use instead:` 后面是这里做同样事情的命令，照它改写，先看它的帮助。
- 等某件事发生（新消息、审批结果、文档被改）不要轮询：用 `watch --events <key> --max-events 1 --timeout <时长>`，或按文档监听 `base / docs / sheet / mindnote / whiteboard watch <token>`（例如 `base watch <base> --table T --filter '状态 = 待处理'`）；等 stderr 出现 `[watch] ready` 再触发操作。
- 长期运行的 `watch` / `event consume` / `<kind> watch` 加 `--exit-with-parent`（你退出后它自动结束）；stderr 最后一行是 `[watch] exited — … (reason: …)`（`--quiet` 也有）。退出码：0 正常结束，1 出错（可重启），2 命令写错，3 登录失效（请用户 `auth login`），4 换了账号，5 没人读 stdout，6 stdout 读得太慢积压超限。
- 断线重连后，断线期间的消息（包括话题回复，`source:"gapfill"`）自动补回；补不回来的（编辑、撤回、文档评论等只有推送的事件，或搜索失败）在 stderr 用 `events_gap` 写明时间段。`--gap-fill no-threads` 不搜话题回复。
- 停了再开不漏消息：`watch` / `event consume` 加 `--state-file <文件>`，下次用同一个文件启动先补出停着期间的（每条至少一次，按 `messageId` / `eventId` 去重；文件属于另一个账号退出码 4，文件损坏或和 `--profiles` / `--jq` 一起用退出码 2）。
- 多维表格读记录（`base records` / `record-list` / `record-get` …）默认把人员、群组显示成名字；要拿 ID 去筛选、写回或 @ 人时加 `--with-ids`，这些字段变成 `[{id, name}]`。
- 帮助示例里的用户 / 会话 ID 是占位符（`7600000000000000001`、`7700000000000000001` 这类），照抄前换成真实 ID。
- 用户给的是链接时：`docs`、`drive`、`wiki` 的命令直接认链接。`sheet` 用 `--url <链接>`，链接里的 `?sheet=` 不起作用，不是第一张子表时再加 `--sheet <ID 或名称>`。`base` 只认 token：取链接里 `/base/` 后面那段，`?table=` 后面的表 ID 传给 `--table`（知识库 `/wiki/` 链接先用 `base url-resolve <链接>` 换成 token）。
- 手里是知识库节点 token（`wiki node-list` / `node-create` 输出的 `nodeToken`，不是链接）时：`docs` 命令和 `markdown`（.md 节点）直接认，换成节点挂的文档；`drive` 要加 `--type wiki`；`sheet`、`base`、`mindnote`、`slides` 不认，改用 `/wiki/` 链接（用法同上；`sheet info` 只认表格 token），或 `wiki node-get <节点>` 输出的 `objToken`。

## 输出与退出码

- 结果是 stdout 上的 JSON（默认缩进）；不要额外加 `--json`。出错时 stderr 打印 `error: …`，退出码 1；用法错误（如 `--help` 写在参数后面）退出码 2。
- 全局选项：`--format json|compact|pretty|table|csv|ndjson`、`--jq EXPR`（-q）、`-r`、`--profile NAME`。写在模块名前面最稳妥（例：`user-lark-cli --jq '.messages[].text' -r im messages self --limit 5`）；写在命令后面也认，但带自由文本的命令（`im send` 等）用本工具写法时可能被当成正文，`-r` 只能写在前面。
- 帮助里没有的选项（多半拼错了）在执行前报 `unknown option`；帮助「不支持的官方选项」里列的报 `--x is not supported: <原因>`；都是什么都不做，按原因换做法，不要硬试。`--key=value` 和 `--key value` 等价。
- 空值和纯空白（`""`、`"  "`）当作 ID、名字、文本或选项值时，在发任何请求之前报错，不会被当成「没给」或默认值（例如变量为空的 `im send "$CHAT" 你好` 报错，不会改发给自己）；少数有意义的空值照常生效，如 `group update --desc ""` 清空群描述、`mail edit-draft --subject ""` 清空主题。
- 写操作结果不确定（超时、连接中断后服务端可能已执行）时报 `WRITE_UNCERTAIN`（退出码 1）并给出核对命令：先按提示核对，不要直接重跑写操作。
- 写成功了、但有内容没照原样写进去时，输出里有 `warnings`（例如文档正文里 Lark 不收的链接——相对路径 `a.md`、`#锚点`、没写协议的网址——写成了普通文字）：告诉用户，需要链接的话换成完整的 `https://` 地址再写。
- 写文档的 Markdown 和官方一样认：中文旁边的 `**粗体**`、裸网址、`<br>`、`<b>` `<i>` `<a href>` 等行内标签、官方 `docs +fetch` 读出的 `<callout emoji=…>…</callout>` 和 `<cite type="user" user-id=…>`、引用式链接；`<cite>` 里的人要数字用户 ID 或 `self`（官方读出的 `ou_…` 换不成人，会报错，用 `contact search-user` 查数字 ID）。
- 知识库页面移到云盘后，旧的 `/wiki/` 链接和节点 token 仍能交给 `docs` 命令读写（旧链接交给 `drive` 等命令也行）；`wiki node-get` 对它返回 `movedToDrive: true`。
- Markdown 里行首的 DocxXML 块标签（`<table>`、`<checkbox>`、`<pre>`、`<whiteboard>` 等）按 DocxXML 写。`docs update --command overwrite` 和 `docs create`（不给名称时）的文档标题同官方：写了 `<title>` 以它为准；否则整篇唯一的 `#` 一级标题是标题、不写进正文，有两个以上都留在正文。`docs read` 在正文有一级标题时把标题读成 `<title>…</title>`，读出来改完覆盖回去不变。`str_replace` 的 `--content` 是 Markdown（原样的 `*` `_` 写成 `\*` `\_`），找到多处时报错、什么都不改：先确认要不要全换，全换加 `--all`，只换一处就把 `--pattern` 写长一点。
- `docs read` 读出的段落里的换行（Shift+Enter）是行尾两个空格加下一行（同官方），改 Markdown 时别删这两个空格，删了写回就变成两段；也可以写 `<br>`。

## 安全规则（必须遵守）

- 先读后写：能用只读命令确认的先确认（对象 ID、当前状态、成员列表）。
- 影响他人的操作只在用户明确要求时做：给别人发消息、@、加急（应用内/短信/电话）、拉人进群、邀请参会、共享/转让文档或群、审批处理、发邮件。
- 高风险写操作要加 `--yes` 才执行（删除、转让、审批同意/拒绝、权限和成员增删、处理入群申请等；以 `help <模块> <命令>` 的用法里写了 `--yes` 为准）；没加时在发任何请求之前报错。只有在用户确认之后才加 `--yes`。
- 改别人负责的任务要 `--allow-others`；同样先得到用户确认。
- 有 `--dry-run` 的命令可以先预览（只打印要做什么，不发请求）；没有预览模式的命令写 `--dry-run` 会直接报错、什么都不做。
- 用户 ID、群 ID 用数字 ID（`contact search-user`、`im chats` 查），官方的 `ou_` / `oc_` 不支持。消息和话题可以直接写官方的 `om_x100…` / `omt_…`；要和官方 CLI 的结果对照、去重，用 `im id`（`om_…` 前 23 个字符相同就是同一条消息）。
- 读消息：`threadPosition` 为 -1 是话题的根消息，0 起是话题里的回复，没有就不在话题里；有没有被编辑过看 `editVersion`，不要看 `updateTime`（话题里有人回复它也会变）。`im reply` 回复话题里的消息时留在话题里，要发到主聊天加 `--no-in-thread`。

## 各模块

| 模块 | 用途 |
|---|---|
| `auth` | 登录、身份、登录态续期与后台保活、命名账号（多个账号同时用：`--profile NAME`，`auth status --all` 看全部账号） |
| `contact` | 用户资料卡、搜人、搜机器人、个人状态 |
| `im` / `group` | 消息收发与编辑撤回、图片文件、转发、搜索、表情、Pin、标签（含规则标签）、标记；建群改群（含群设置、头像）、入群申请、成员与管理员、公告、话题、已读 |
| `watch` / `event` | 实时消息与 39 种事件（一条长连接，NDJSON 输出）：IM、任务、日程、邮件、审批、个人状态、文档评论，以及审批结果 / 任务指派 / 日程邀请 / 妙记生成等助手卡片事件；`--profiles a,b` 同时收多个账号 |
| `drive` | 云空间文件：上传下载、导入导出、整理、搜索、评论、权限、版本、本地同步 |
| `docs` / `whiteboard` | 新版文档读写（Markdown；合并单元格、列宽、颜色、没有标题行的表格（Markdown 表格的第一行一律写成标题行）、评论等 Markdown 没有的内容用官方的 DocxXML：`docs read <文档> --doc-format xml --detail full` 读，`docs create` / `docs update` 加 `--doc-format xml` 写。改完写回去：读的时候再加 `--raw` 存成 `doc.xml`，然后 `docs update <文档> --command overwrite --file doc.xml`；不加 `--detail full` 就没有颜色、列宽、对齐，写回去会丢。只改几处用 `--command str_replace` / `block_replace`，其余内容和评论不动）、局部修改、图片附件、历史版本；画板读取、导出（JSON / SVG / 源码）、用 Mermaid / PlantUML / SVG / 流程图写入（架构、流程、泳道、时序、状态机、ER、类图、思维导图、饼图、甘特、折线、柱状等），按 JSON 原样复制画板 |
| `wiki` / `markdown` | 知识空间与节点；云空间原生 .md 文件 |
| `sheet` / `base` | 电子表格；多维表格（表、字段、视图、记录、附件、记录评论、父子记录、引用其他表的选项、仪表盘、表单、工作流、权限） |
| `slides` / `mindnote` | 幻灯片；思维笔记（节点增删改移、复制分支、文字样式 / 标题级别 / 颜色、备注、完成、高亮、折叠展开、结构与连线、图片，导入 XMind / FreeMind / OPML，导出 .mm / .md / .opml） |
| `calendar` | 日程、重复日程、参与人、忙闲与推荐时段、会议室、视频会议 |
| `task` | 任务、子任务、里程碑、清单（归档、转让）、分组、评论、附件、自定义字段、提醒 |
| `mail` | 邮件阅读、搜索、发送回复转发、附件、草稿、定时发送、标签文件夹、收信规则、签名、新邮件监听 |
| `approval` | 审批定义、发起、处理、评论、抄送（待办列表可能比单据晚几秒到几分钟，有单据 ID 就直接 `approval get`） |
| `vc` / `minutes` / `note` | 会议记录、妙记、智能纪要；会中消息 |
| `okr` | OKR（只读） |

## 出问题时

- `Lark 登录态已失效…请运行 user-lark-cli auth login`：请用户重新登录，办法同上。
- 后台续期任务（macOS）的状态：`user-lark-cli auth keepalive --status`；修复：`user-lark-cli auth keepalive --ensure`。
- 某个功能在本租户 / 本账号不可用（未开通、没有权限）时命令会说明原因；不要换别的接口绕过。
- 多维表格报 `no permission for table …`：对方开了高级权限，你的角色打不开这张表，请用户找所有者开通。`base table-list` 的 `tables` 只含能打开的表，打不开的 ID 在 `noPermissionTables`；向用户报告“共有几张表”时两部分都要算。
