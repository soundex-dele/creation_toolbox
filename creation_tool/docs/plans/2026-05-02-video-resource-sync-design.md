# 视频素材同步工具设计文档

**日期**: 2026-05-02
**目标**: 创建跨平台视频剪辑资源管理工具，支持素材收集与同步

## 1. 核心场景

手机/平板收集素材（视频、图片） → 通过局域网传到电脑 → 在电脑上进行视频剪辑

## 2. 平台支持

**服务器端**: Windows
**客户端**: Android、iOS、Windows、macOS、Linux（全平台）

## 3. 网络模式

仅局域网（LAN），无需互联网连接

## 4. 功能需求

- 完整文件管理：上传、下载、删除、重命名、创建文件夹
- 网格视图 + 富预览（类似相册应用）
- 工程管理：创建工程目录，按项目组织素材
- 无认证：局域网内直接访问
- 纯文件存储：与剪辑软件无深度集成

## 5. 整体架构

### 客户端-服务器架构

**服务器端（Windows）**:
- Dart `shelf` 或 `http` 包搭建 REST API
- 文件系统直接映射为 API 资源
- 提供视频缩略图生成服务
- 监听局域网 HTTP 请求

**客户端（Flutter）**:
- 统一 Flutter 应用，全平台复用 UI
- HTTP API 与服务器通信
- 本地缓存缩略图
- 后台上传/下载任务队列

## 6. 数据模型

```dart
// 工程
class Project {
  String name;
  String path;
  int fileCount;
  DateTime lastModified;
}

// 文件/文件夹
class FileSystemItem {
  String name;
  String path;
  bool isDirectory;
  int? size;
  DateTime lastModified;
  String? thumbnailUrl;
}
```

## 7. REST API

| 方法 | 路径 | 功能 |
|------|------|------|
| GET | `/api/projects` | 获取工程列表 |
| POST | `/api/projects` | 创建新工程 |
| GET | `/api/files/*` | 获取目录内容 |
| POST | `/api/files/*` | 上传文件 |
| DELETE | `/api/files/*` | 删除 |
| PUT | `/api/files/*` | 重命名/移动 |
| GET | `/api/thumbnail/*` | 获取缩略图 |

## 8. UI 结构

1. **连接页面** - 自动发现/手动输入服务器地址
2. **工程列表页** - 网格卡片显示工程
3. **文件浏览页** - 网格视图 + 缩略图 + 面包屑导航
4. **预览/详情页** - 全屏预览 + 操作按钮

## 9. 技术要点

**服务器端**:
- `ffmpeg` 生成视频缩略图
- 分块上传 + 断点续传
- `Isolate` 处理 CPU 密集任务
- mDNS 局域网发现

**客户端**:
- `cached_network_image` 缓存
- `file_picker` 文件选择
- `flutter_background_service` 后台任务
- `Riverpod` 状态管理

## 10. 错误处理

- 网络断线重连
- 传输中断重试
- 文件名冲突自动重命名
- 删除确认保护
- 进度反馈显示

## 11. 项目结构

```
creation_tool/
├── lib/
│   ├── main.dart
│   ├── server/           # 服务器代码
│   ├── client/           # 客户端代码
│   └── shared/           # 共享代码
├── pubspec.yaml
└── docs/
```

## 12. 实现阶段

1. **Phase 1**: 服务器 API + 基础客户端连接
2. **Phase 2**: 文件浏览和上传
3. **Phase 3**: 网格视图和缩略图预览
4. **Phase 4**: 后台上传和完善功能
