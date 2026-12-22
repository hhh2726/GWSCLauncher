# GWSC 启动器（iOS / SwiftUI 工程）

一个连接 GWSC（Gooneral Wheelchair Social Club）服务器的 iOS 启动器。用 SwiftUI 编写，直接调用官网公开的 `/gwsc/api` 接口。

## 功能

- **登录 / 注册**：`POST /gwsc/api/login`、`/register`，凭据直接提交官网接口，令牌存本地
- **在线主界面**：仿参考图布局 —— 顶部「在线 / 故事 / 模组」标签、左侧「在线游戏」封面、右侧好友面板
- **好友**：`GET /friends` 读取好友/请求/已发送，`POST /friends` 按昵称添加，接受/移除
- **在线玩家**：`GET /online`（公开接口），显示在线玩家与最后在线时间
- **新闻**：`GET /news`
- **启动**：`POST /game-launch` 申请一次性启动票据，并展示启动参数
- **底部信息**：服务器名 · 在线人数 · 账户数（`GET /info`）

## 构建成 IPA

### 方式 A：GitHub Actions（推荐，不需要 Mac）

1. 新建一个 GitHub 仓库，把本目录全部文件推上去（保留 `.github/workflows/build-ipa.yml`）
2. 仓库页 → Actions → 选择 **Build unsigned IPA** → Run workflow
3. 运行结束后在 Artifacts 里下载 `GWSCLauncher-ipa`，解压得到 `GWSCLauncher-unsigned.ipa`

### 方式 B：Mac 本地

需要 Xcode 与 XcodeGen（`brew install xcodegen`）：

```bash
./build_ipa.sh
```

输出 `GWSCLauncher-unsigned.ipa`。

## 安装到 iPhone

生成的 IPA **未签名**，需用 AltStore / SideStore / Sideloadly 等工具，用你自己的 Apple ID 重签后安装。免费 Apple ID 签名 7 天需重签。

## 接口

基址：`https://roscaelifer.thevakhovske.eu.org/gwsc/api`

| 方法 | 路径 | 鉴权 | 用途 |
|---|---|---|---|
| GET | `/info` | 否 | 服务器名、在线、账户数 |
| GET | `/online` | 否 | 在线玩家列表 |
| POST | `/login` | 否 | 登录，返回 token |
| POST | `/register` | 否 | 注册 |
| GET | `/me` | 是 | 个人资料 |
| PATCH | `/me` | 是 | 修改昵称 |
| GET | `/friends` | 是 | 好友/请求/已发送 |
| POST | `/friends` | 是 | 按昵称加好友 `{nickname}` |
| POST | `/friends/{id}/accept` | 是 | 接受请求 |
| DELETE | `/friends/{id}` | 是 | 移除/拒绝/取消 |
| GET | `/news` | 是 | 新闻 |
| POST | `/game-launch` | 是 | 申请一次性启动票据 |

## 重要说明

- 这是 **GWSC 账号/社交/启动入口** 的 iOS 客户端：登录、好友、在线玩家、新闻、申请启动票据都能真实工作。
- 它 **不能**让现有的 Blackport 版 GTA5 本体连上 GWSC —— 游戏本体缺少 GWSC 联机实现（详见桌面 `111` 的可行性报告）。要真正进入战局，还需 GWSC 适配的游戏本体。
- 启动参数（在设置/启动页可复制）：`-rosHost 89.39.121.137:80 -rlsslnocert -noSocialClub`

## 目录结构

```
GWSCLauncher/
├── project.yml                 # XcodeGen 工程定义
├── build_ipa.sh                # Mac 本地打包脚本
├── .github/workflows/build-ipa.yml
└── Sources/
    ├── GWSCLauncherApp.swift   # 入口 / RootView
    ├── Models.swift            # 数据模型
    ├── APIClient.swift         # 网络层
    ├── SessionStore.swift      # 会话与状态
    ├── Theme.swift             # 配色与工具函数
    ├── Info.plist
    └── Views/
        ├── LoginView.swift
        ├── HomeView.swift
        └── SettingsView.swift  # 设置 / 资料 / 票据
```
