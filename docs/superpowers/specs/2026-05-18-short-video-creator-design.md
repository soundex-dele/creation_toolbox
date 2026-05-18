# 短视频创作工具设计文档

**日期**: 2026-05-18
**版本**: 1.0
**目标**: 将现有视频素材同步工具升级为功能丰富的短视频创作工具

---

## 1. 功能定位

基于现有视频素材同步工具，扩展为一站式短视频创作平台，核心功能包括：

| 模块 | 功能描述 | 优先级 |
|------|----------|--------|
| 素材管理 | 文件浏览、工程管理、媒体预览 | 高（已有） |
| 录音模块 | 实时录音、波形可视化、录音转文字 | 高 |
| 文案生成 | AI文案生成、文案模板、文案库 | 高 |
| 脚本创作 | 脚本编辑器、场景管理、分镜设计 | 中 |

---

## 2. 架构设计

### 2.1 整体架构

```
┌─────────────────────────────────────────────────────────────┐
│                      客户端 (Flutter)                       │
├─────────────┬─────────────┬─────────────┬─────────────────┤
│   UI层      │   状态层    │   服务层    │    数据层       │
│             │             │             │                 │
│ Recording   │ AudioState  │ AudioService│ RecordingModel  │
│ Copywriting │ CopyState   │ CopyService │ CopywritingModel│
│ ScriptPage  │ ScriptState │ ScriptService│ ScriptModel     │
│             │             │             │                 │
└─────────────┴─────────────┴─────────────┴─────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                      服务器端 (Shelf)                       │
├─────────────────────────────────────────────────────────────┤
│  File API | Recording API | Copywriting API | Script API   │
└─────────────────────────────────────────────────────────────┘
```

### 2.2 目录结构

```
lib/
├── main.dart                    # 入口文件
├── client/                      # 客户端代码
│   ├── ui/                      # 界面组件
│   │   ├── main_page.dart       # 主页面
│   │   ├── sidebar.dart         # 侧边栏
│   │   ├── connection_page.dart # 连接页面
│   │   ├── projects_page.dart   # 工程页面
│   │   ├── file_browser_page.dart # 文件浏览
│   │   ├── recordings_page.dart # 录音页面（增强）
│   │   ├── copywriting_page.dart # 文案页面（新增）
│   │   ├── script_page.dart     # 脚本页面（新增）
│   │   └── settings_page.dart   # 设置页面
│   ├── state/                   # 状态管理
│   │   ├── connection_state.dart
│   │   ├── project_state.dart
│   │   ├── audio_state.dart     # 新增
│   │   ├── copywriting_state.dart # 新增
│   │   └── script_state.dart    # 新增
│   └── services/                # 服务层
│       ├── api_service.dart
│       ├── audio_service.dart   # 新增
│       ├── copywriting_service.dart # 新增
│       └── script_service.dart  # 新增
├── server/                      # 服务器代码
│   ├── server.dart
│   ├── api/
│   │   └── api_handlers.dart
│   └── services/
│       └── file_service.dart
└── shared/                      # 共享代码
    └── models/
        ├── models.dart
        ├── project.dart
        ├── file_system_item.dart
        ├── recording.dart       # 新增
        ├── copywriting.dart     # 新增
        └── script.dart          # 新增
```

---

## 3. 核心功能设计

### 3.1 录音模块

**功能特性**:
- 实时录音（开始/暂停/停止）
- 录音时长显示
- 波形可视化
- 录音转文字（模拟AI）
- 录音保存到当前工程

**数据模型**:

```dart
class Recording {
  final String id;
  final String name;
  final String path;
  final Duration duration;
  final DateTime createdAt;
  final String? transcription; // 转文字内容
}
```

**API 接口**:

| 方法 | 路径 | 功能 |
|------|------|------|
| POST | /api/recordings | 保存录音文件 |
| GET | /api/recordings | 获取录音列表 |
| GET | /api/recordings/{id} | 获取录音详情 |
| DELETE | /api/recordings/{id} | 删除录音 |
| POST | /api/recordings/{id}/transcribe | 录音转文字 |

### 3.2 文案生成模块

**功能特性**:
- AI 文案生成（支持多种风格）
- 文案模板选择
- 文案编辑和保存
- 文案库管理

**数据模型**:

```dart
class Copywriting {
  final String id;
  final String title;
  final String content;
  final String style; // 搞笑、情感、干货、科普等
  final DateTime createdAt;
  final String? projectId;
}

enum CopywritingStyle {
  funny,      // 搞笑
  emotional,  // 情感
  informative,// 干货
  science,    // 科普
  marketing,  // 营销
}
```

**API 接口**:

| 方法 | 路径 | 功能 |
|------|------|------|
| POST | /api/copywriting/generate | 生成文案 |
| GET | /api/copywriting | 获取文案列表 |
| POST | /api/copywriting | 保存文案 |
| GET | /api/copywriting/{id} | 获取文案详情 |
| PUT | /api/copywriting/{id} | 更新文案 |
| DELETE | /api/copywriting/{id} | 删除文案 |

### 3.3 脚本创作模块

**功能特性**:
- 脚本编辑器（时间轴视图）
- 场景管理（添加/删除/重排序）
- 分镜设计（图片+文字描述）
- 脚本导出

**数据模型**:

```dart
class Script {
  final String id;
  final String title;
  final String projectId;
  final List<Scene> scenes;
  final DateTime createdAt;
}

class Scene {
  final String id;
  final String title;
  final String description;
  final String? imagePath;
  final Duration duration;
  final int order;
}
```

**API 接口**:

| 方法 | 路径 | 功能 |
|------|------|------|
| POST | /api/scripts | 创建脚本 |
| GET | /api/scripts | 获取脚本列表 |
| GET | /api/scripts/{id} | 获取脚本详情 |
| PUT | /api/scripts/{id} | 更新脚本 |
| DELETE | /api/scripts/{id} | 删除脚本 |
| POST | /api/scripts/{id}/scenes | 添加场景 |
| PUT | /api/scripts/{id}/scenes/{sceneId} | 更新场景 |
| DELETE | /api/scripts/{id}/scenes/{sceneId} | 删除场景 |

---

## 4. UI 设计

### 4.1 页面导航

```
侧边栏导航：
├── 📁 工程管理
├── 📂 文件浏览
├── 🎙️ 录音
├── ✍️ 文案生成
├── 📝 脚本创作
└── ⚙️ 设置
```

### 4.2 录音页面

| 区域 | 功能 |
|------|------|
| 顶部栏 | 返回、标题 |
| 波形区域 | 实时波形可视化 |
| 控制区域 | 开始/暂停/停止按钮 |
| 时长显示 | 录音时长 |
| 列表区域 | 录音文件列表 |

### 4.3 文案页面

| 区域 | 功能 |
|------|------|
| 顶部栏 | 返回、标题、保存按钮 |
| 风格选择 | 文案风格下拉选择 |
| 输入区域 | 主题/关键词输入 |
| 生成按钮 | 触发AI生成 |
| 编辑区域 | 文案内容编辑 |
| 文案列表 | 历史文案库 |

### 4.4 脚本页面

| 区域 | 功能 |
|------|------|
| 顶部栏 | 返回、标题、导出按钮 |
| 场景列表 | 时间轴式场景展示 |
| 添加场景 | + 按钮添加新场景 |
| 场景详情 | 分镜图片+描述+时长 |

---

## 5. 技术实现

### 5.1 依赖包

| 包名 | 用途 |
|------|------|
| flutter_riverpod | 状态管理 |
| audioplayers | 音频播放 |
| record | 录音功能 |
| flutter_sound | 录音+波形 |
| http | 网络请求 |
| path_provider | 文件路径 |
| file_picker | 文件选择 |

### 5.2 状态管理设计

```dart
// Audio State
final audioStateProvider = StateNotifierProvider<AudioNotifier, AudioState>(...);

// Copywriting State
final copywritingStateProvider = StateNotifierProvider<CopywritingNotifier, CopywritingState>(...);

// Script State  
final scriptStateProvider = StateNotifierProvider<ScriptNotifier, ScriptState>(...);
```

---

## 6. 实施计划

| 阶段 | 任务 | 预计时间 |
|------|------|----------|
| Phase 1 | 录音功能增强（录音、波形、转文字） | 1天 |
| Phase 2 | 文案生成模块（AI生成、模板、文案库） | 1天 |
| Phase 3 | 脚本创作模块（场景管理、分镜设计） | 1天 |
| Phase 4 | UI整合、测试优化 | 1天 |

---

## 7. 测试要点

| 模块 | 测试项 |
|------|--------|
| 录音 | 录音开始/暂停/停止、时长显示、波形可视化 |
| 文案 | 生成文案、保存、编辑、删除 |
| 脚本 | 创建脚本、添加场景、调整顺序、导出 |
| 集成 | 各模块之间的数据流转 |

---

**设计文档完成，请确认是否需要调整。**

确认后将进入实施阶段。