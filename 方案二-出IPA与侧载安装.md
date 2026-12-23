# 方案二：GitHub Actions 出 IPA + 侧载安装全流程

目标：没有 Mac，用 GitHub 免费 macOS runner 编译出未签名 IPA，再用 Sideloadly 用自己的 Apple ID 签名装到 iPhone。

全程在 Windows 上完成。拆成四步：

1. 准备 GitHub 仓库并推送代码
2. 触发 Actions 自动编译出 IPA
3. 下载 IPA
4. 用 Sideloadly 签名安装到手机

---

## 第一步：准备 GitHub 仓库

### 1.1 装 Git

如果电脑没装 Git，去 https://git-scm.com/download/win 下载安装，一路默认即可。

安装完在任意目录打开 PowerShell（或 Git Bash），验证：

```powershell
git --version
```

### 1.2 建 GitHub 仓库

1. 打开 https://github.com ，登录（没有就注册一个免费账号）
2. 右上角 `+` → `New repository`
3. Repository name 填 `GaoQingShangKeyboard`，选 **Public**（公开，macOS 编译无限免费），点 Create

### 1.3 推送代码

打开 PowerShell，进入工程目录并推送：

```powershell
cd C:\Users\用户\WorkBuddy\2026-12-23-22-30-06\GaoQingShangKeyboard

git init
git add .
git commit -m "iOS 高情商回复键盘"
git branch -M main
git remote add origin https://github.com/你的用户名/GaoQingShangKeyboard.git
git push -u origin main
```

> `你的用户名` 换成你实际的 GitHub 用户名。推送时会弹窗要你登录 GitHub，按提示完成。

> 仓库里已经带了 `.github/workflows/build.yml`，push 上去 Actions 会自动识别，不用额外配置。

---

## 第二步：触发 Actions 编译出 IPA

两种触发方式：

### 方式 A：push 自动触发（推荐）

第一步 push 完成时，workflow 已经自动跑起来了。

### 方式 B：手动触发

1. 打开仓库页面 → 顶部 `Actions` 标签
2. 左侧列表点 `Build iOS Keyboard IPA`
3. 右侧点 `Run workflow` 下拉 → `Run workflow` 绿色按钮

### 查看进度

在 `Actions` 标签里点正在运行的 workflow，能看到 macOS runner 的实时日志。整个编译约 3~5 分钟，看到绿色 ✓ 即成功。

> 首次运行 GitHub 会提示是否信任你的 workflow，点允许即可。仓库设为 **Public** 后，macOS runner 无限免费，随便跑。

---

## 第三步：下载 IPA

1. 进 `Actions` → 点成功的那次运行
2. 页面底部 `Artifacts` 区域 → `GaoQingShangKeyboard-ipa` → 下载
3. 解压 zip，得到 `GaoQingShangKeyboard-unsigned.ipa`

> 这是**未签名**的 IPA。iOS 只认签名的应用，所以还要用 Sideloadly 用自己的 Apple ID 签一次名再装。

---

## 第四步：Sideloadly 签名安装到手机

### 4.1 准备

- 电脑装 **iTunes**（含 Apple 设备驱动）：https://www.apple.com/itunes/ （或 Microsoft Store 搜 iTunes）
- 下载 **Sideloadly**：https://sideloadly.io/
- 一根能连电脑的 iPhone 数据线

### 4.2 签名安装

1. 打开 Sideloadly，用数据线连上 iPhone，点 Trust 信任这台电脑
2. 在 Sideloadly 里把下载的 `GaoQingShangKeyboard-unsigned.ipa` 拖进 IPA 框
3. Apple Account 填你的 Apple ID（建议用一个**备用账号**，免费即可）
4. 点 `Start`，第一次会让你输入 Apple ID 密码或走双重验证
5. 等待装完，手机上出现键盘图标（键盘扩展本身无桌面图标，装的是扩展）

### 4.3 在系统里启用键盘

1. iPhone：设置 → 通用 → 键盘 → 键盘 → 添加新键盘 → 第三方键盘里点 **高情商键盘**
2. 点进去 → 打开 **允许完全访问**（必须开，否则剪贴板读不到，一键识别会失败）
3. iOS 16+ 若提示，去 设置 → 隐私与安全性 打开 **开发者模式**

### 4.4 使用

在微信/QQ 聊天输入框点地球键切到"高情商键盘"→ 复制对方的话 → 点"粘贴"→ 点"帮你回"→ 点候选一键插入。

---

## 签名有效期与重签

| 账号 | 有效期 | 同时安装数 | 重签方式 |
|---|---|---|---|
| 免费 Apple ID | 7 天 | 最多 3 个 App | Sideloadly 后台自动重签（电脑开着+手机连着即可） |
| 付费开发者（$99/年） | 1 年 | 不限 | 免每周折腾 |

- 7 天后 App 打不开，重签即可，数据不丢。
- Sideloadly 设置里勾选自动刷新（Auto Refresh），电脑和手机同网络时自动续期。

---

## 常见问题

**Q：Actions 跑失败？**
看日志最后几行。最常见是仓库名/分支不对。仓库设 Public 后一般不会因计费失败。

**Q：Sideloadly 装不上，报签名错误？**
- 确认 iTunes 已装（驱动必需）
- 换一根线 / 换 USB 口
- Apple ID 若开了双重验证，会要求验证码，跟着提示走

**Q：装了键盘但打字时找不到？**
设置里"添加新键盘"那一步漏了。键盘扩展必须手动添加才会出现在地球切换列表里。

**Q：点"帮你回"提示没识别到内容？**
没开"允许完全访问"，或剪贴板为空。先复制对方的话再点粘贴。

**Q：不想用 GitHub 私有仓库计费，怎么办？**
已经把仓库统一改成 **Public**，无限免费。若确实不想公开代码，再考虑换其他 CI 或走方案一（用 Mac + Xcode）。
