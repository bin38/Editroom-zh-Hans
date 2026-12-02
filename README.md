# Editroom 简体中文版

本仓库是 [Wonder Assembly 的 Editroom](https://github.com/robbietilton/Editroom) 社区汉化分支，基于上游 `v1.2.5`。它是一款 macOS 多轨视频编辑器，支持剪辑、调色、音频混合、字幕、导出，以及通过 MCP 操作当前工程。界面采用简体中文，工程文件沿用原版的 `.room` 格式。MCP 工具名和参数名保留英文，标题和素材名支持中文。

## 安装

从[中文版发布页](https://github.com/bin38/Editroom-zh-Hans/releases)下载适用于 Apple 芯片的 ZIP，解压后把 **Editroom 简体中文.app** 放入「应用程序」。需要 macOS 14 或更高版本。社区构建使用本地签名，未经过 Apple 公证。也可以用 Xcode 从本仓库构建。检查更新会打开本分支的发布页。

## 接入 Codex

打开中文版，在「设置 → 智能剪辑 → AI 应用」找到 ChatGPT，点「连接」。重新打开 Codex 会话后，让它读取 Editroom 的当前时间轴。写入操作作用于中文版当前选中的标签页，可先新建一个测试工程。

也可使用 Codex CLI 注册已安装的中文版。

```sh
codex mcp add editroom -- "/Applications/Editroom 简体中文.app/Contents/MacOS/Editroom" --mcp --from codex
```

中文版 MCP 只监听本机，使用端口 `47921`。原版使用 `47920`。两者可同时打开。中文版的工程恢复文件和照片暂存文件独立存放。本地 Magic 模型需要支持 Apple Intelligence 的系统和设备。外部 Codex 的 MCP 连接独立于本地模型。

## 从源码构建

使用 Xcode 26.3 或兼容版本打开 `Editroom.xcodeproj`，选择 **Editroom** scheme 运行。在 Apple 芯片 Mac 上，也可以从仓库根目录执行以下命令。

```sh
xcodebuild -scheme Editroom -configuration Release -derivedDataPath build -destination 'platform=macOS,arch=arm64' ARCHS=arm64 build
```

应用位于 `build/Build/Products/Release/Editroom.app`。如与上游版并存，可先将此应用改名为「Editroom 简体中文.app」再安装。

## 许可与致谢

Editroom 由 Wonder Assembly LLC 开发，源码采用 [MIT 许可证](LICENSE)。随附 FFmpeg 的许可、来源及构建选项见 [Vendor/ffmpeg](Vendor/ffmpeg/README.md)。
