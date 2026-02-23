# OpenClaw Windows 一键安装

OpenClaw 个人 AI 助手的 Windows 快速安装包。基于 [kevinkaiever-cloud/openclaw](https://github.com/kevinkaiever-cloud/openclaw)。

## 快速开始

1. 下载本仓库（或只下载 `OpenClaw-Setup.ps1` + `一键安装.bat`）
2. 双击 **`一键安装.bat`**
3. 等待完成（首次约 5–10 分钟，需联网）
4. 双击桌面「OpenClaw 网关」启动

## 安装方式

| 方式 | 说明 | 耗时 |
|------|------|------|
| **从源码** | 自动克隆 GitHub 并构建 | 5–10 分钟 |
| **便携包** | 将 `OpenClaw-Portable-win64-*.zip` 与本脚本放同一目录 | 1–2 分钟 |

## 便携包获取

便携包需在已配置好的 openclaw 项目中创建：

```powershell
cd openclaw
.\创建安装包.bat
```

得到 `OpenClaw-Portable-win64-{版本}.zip` 后，可放到 [Releases](https://github.com/kevinkaiever-cloud/openclaw-installer/releases) 供用户下载，或与本安装脚本一起分发。

## 环境要求

- Windows 10/11 64 位
- 安装程序会自动安装 Node.js 22+ 和 Git（若未安装）
- 首次安装需联网

## 安装后

- **控制面板**: http://127.0.0.1:18789
- **DeepSeek 配置**: 参考 openclaw 项目中的 `DEEPSEEK-SETUP.md`

## 上传到 GitHub（维护者）

上传安装包到 https://github.com/kevinkaiever-cloud/openclaw-installer：

**方式一：使用 Personal Access Token（推荐）**

1. 在 https://github.com/settings/tokens 创建 Token，勾选 `repo` 权限
2. 运行：
   ```powershell
   $env:GITHUB_TOKEN = "ghp_你的Token"
   .\完成上传.ps1
   ```

**方式二：使用 gh CLI 浏览器登录**

1. 双击 `完成上传.bat`
2. 在浏览器中完成 GitHub 认证
3. 脚本会自动创建仓库并推送

## 仓库

- 安装程序: https://github.com/kevinkaiever-cloud/openclaw-installer
- OpenClaw 源码: https://github.com/kevinkaiever-cloud/openclaw
