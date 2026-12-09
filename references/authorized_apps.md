# Pre-Authorized macOS Apps for `jeniuscodexcomputeruse`

All **62 applications** below have permanent **`2. Always allow`** authorization saved in OpenAI `SkyComputerUseClient` (`Codex Computer Use`) on macOS, so launching with `--no-activate` runs zero-touch without permission prompts.

Always pass the exact **Recommended `app` Argument** shown below to `native_computer` tools.

## 1. Web Browsers (Always pass `--url` to `launch_codex_cu.sh`)

| App | Recommended `app` Argument | Notes |
| :--- | :--- | :--- |
| Google Chrome | `com.google.Chrome` | Pre-open target URL via `--url` so foreground tab is never a restricted URL |
| Safari | `com.apple.Safari` | Pre-open target URL first if active tab may be restricted |

## 2. Apple Built-In Productivity, Media & System Apps (28 Apps)

| App | Recommended `app` Argument | Notes |
| :--- | :--- | :--- |
| 访达 Finder | `com.apple.finder` | Ready |
| 无边记 Freeform | `com.apple.freeform` | Desktop Mac version has Shapes/Text/Stickies/Tables (no iPadOS freehand brush) |
| 文本编辑 TextEdit | `com.apple.TextEdit` | Great plain/rich text editor & clipboard staging buffer |
| 备忘录 Notes | `com.apple.Notes` | Ready |
| 日历 Calendar | `com.apple.iCal` | Ready |
| 提醒事项 Reminders | `com.apple.reminders` | Ready |
| 照片 Photos | `com.apple.Photos` | Ready |
| 计算器 Calculator | `com.apple.calculator` | Ready |
| 预览 Preview | `com.apple.Preview` | **Open target image/PDF first** (`open -a Preview <file>`) so a window exists |
| QuickTime Player | `com.apple.QuickTimePlayerX` | **Open media file first** so an active window exists |
| 快捷指令 Shortcuts | `com.apple.shortcuts` | Ready |
| 自动操作 Automator | `com.apple.Automator` | Ready |
| 邮件 Mail | `com.apple.mail` | Ready |
| 信息 Messages | `com.apple.MobileSMS` | Ready |
| 通讯录 Contacts | `com.apple.AddressBook` | Ready |
| 地图 Maps | `com.apple.Maps` | Ready |
| 天气 Weather | `com.apple.weather` | Ready |
| 时钟 Clock | `com.apple.clock` | Ready |
| 语音备忘录 VoiceMemos | `com.apple.VoiceMemos` | Ready |
| 便笺 Stickies | `com.apple.Stickies` | Ready |
| 音乐 Music | `com.apple.Music` | Ready |
| 播客 Podcasts | `com.apple.podcasts` | Ready |
| 图书 Books | `com.apple.iBooksX` | Ready |
| 词典 Dictionary | `com.apple.Dictionary` | Ready |
| 股市 Stocks | `com.apple.stocks` | Ready |
| App Store | `com.apple.AppStore` | Ready |
| iMovie | `com.apple.iMovieApp` | Ready |
| 库乐队 GarageBand | `com.apple.garageband10` | Ready |

## 3. Office & Document Suites (9 Apps)

| App | Recommended `app` Argument | Notes |
| :--- | :--- | :--- |
| Microsoft Word | `/Applications/Microsoft Word.app` | Use full `.app` path for reliable cold-boot |
| Microsoft Excel | `/Applications/Microsoft Excel.app` | Use full `.app` path for reliable cold-boot |
| Microsoft PowerPoint | `com.microsoft.Powerpoint` | Ready |
| Microsoft OneNote | `com.microsoft.onenote.mac` | Ready |
| Microsoft Outlook | `com.microsoft.Outlook` | Ready |
| WPS Office | `com.kingsoft.wpsoffice.mac` | Ready |
| Keynote | `com.apple.iWork.Keynote` | Ready |
| Pages | `com.apple.iWork.Pages` | Ready |
| Numbers | `com.apple.iWork.Numbers` | Ready |

## 4. Instant Messaging & Email (4 Apps)

| App | Recommended `app` Argument | Notes |
| :--- | :--- | :--- |
| 微信 WeChat | `com.tencent.xinWeChat` | Ready |
| QQ | `com.tencent.qq` | Ready |
| Telegram | `ru.keepcoder.Telegram` | Ready |
| 网易邮箱大师 MailMaster | `com.netease.macmail` | Ready |

## 5. Creator Tools, Cloud Drives, Video & Music (15 Apps)

| App | Recommended `app` Argument | Notes |
| :--- | :--- | :--- |
| 百度网盘 BaiduNetdisk | `com.baidu.netdisk` | File list uses custom webview rendering; combine screenshot + `(x,y)` clicks |
| OneDrive | `com.microsoft.OneDrive` | Menu-bar daemon; open Finder OneDrive folder if no main window is visible |
| 迅雷 MASThunder | `com.xunlei.mvideo` | Ready |
| 剪映专业版 VideoFusion | `com.lemon.lvpro` | Ready |
| 抖音桌面版 | `com.bytedance.douyin.desktop` | Ready |
| 汽水音乐 | `com.soda.music` | Ready |
| 网易云音乐 | `com.netease.163music` | Ready |
| QQ音乐 | `com.tencent.QQMusicMac` | Ready |
| 腾讯视频 QQLive | `com.tencent.tenvideo` | Ready |
| 爱奇艺 | `com.iqiyi.player` | Ready |
| 优酷 | `com.youku.mac` | Ready |
| 芒果TV | `com.mgtv.pcclientx` | Ready |
| 央视影音 | `com.cntv.cboxmac` | Ready |
| Infuse | `/Applications/Infuse.app` | Use full `.app` path |
| QQ影音 | `com.tencent.qqplayermac` | Ready |

## 6. Finance & Utilities (6 Apps)

| App | Recommended `app` Argument | Notes |
| :--- | :--- | :--- |
| 富途牛牛 FutuNiuniu | `cn.futu.Niuniu` | Ready |
| 老虎国际 Tiger Trade | `com.itiger.TigerTrade-Mac` | Ready |
| Bob 翻译 | `com.hezongyidev.Bob` | Ready |
| 沉浸式翻译 | `/Applications/Immersive Translate.app` | Use full `.app` path |
| BestZip Pro | `com.fushao.bestzip` | Ready |
| Speedtest | `com.ookla.speedtest-macos` | Ready |

## 7. Unsupported iOS Wrapper Apps (Use `cua-driver` Instead)

The following installed apps are iPadOS/iOS Wrapper bundles (`Wrapper/*.app`) on Apple Silicon where `SkyComputerUseClient` returns `Running application not found`:

- `小红书` (`/Applications/rednote.app` — `com.xingin.discover`)
- `哔哩哔哩HD` (`/Applications/哔哩哔哩HD.app` — `tv.danmaku.bilibilihd`)
- `115网盘` (`/Applications/115.app` — `com.115.app`)
- `网易爆米花` (`/Applications/网易爆米花.app` — `com.netease.filmly`)

For these apps, operate them via `Cua Driver` (`cua-driver` MCP / `/Users/jiangshun/.local/bin/cua-driver`) rather than `jeniuscodexcomputeruse`.
