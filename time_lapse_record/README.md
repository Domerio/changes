# 时间变化记录

基于照片对齐与堆栈显示的通用时间变化追踪平台

## 功能特性

- 🌱 **植物生长记录** - 记录植物从种子到开花的过程
- 😁 **正畸效果追踪** - 记录牙齿矫正进度
- 💪 **健身身材变化** - 记录健身效果
- 🏠 **装修进度记录** - 记录装修过程
- 🐾 **宠物成长记录** - 记录宠物成长
- ⚖️ **减肥记录** - 记录减肥过程

## 核心功能

1. **引导式拍照** - 基准线辅助确保拍摄角度一致
2. **自动照片对齐** - 基于特征点匹配的智能对齐
3. **堆栈显示** - 多张照片叠加，直观展示变化
4. **延时视频生成** - 自动生成时间变化视频

## 技术栈

- Flutter 跨平台框架
- BLoC 状态管理
- SQLite 本地存储
- FFmpeg 视频生成

## 项目结构

```
lib/
├── main.dart                 # 入口文件
├── app.dart                  # App 根组件
├── core/                     # 核心模块
│   ├── constants/            # 常量定义
│   ├── theme/                # 主题配置
│   ├── router/               # 路由配置
│   └── services/             # 核心服务
├── features/                  # 功能模块
│   ├── collection/           # 合集管理
│   ├── camera/               # 拍照功能
│   ├── alignment/            # 照片对齐
│   ├── stack_view/           # 堆栈显示
│   ├── video/                # 视频生成
│   └── settings/             # 设置
└── shared/                    # 共享组件
```

## 开发

```bash
# 获取依赖
flutter pub get

# 运行应用
flutter run

# 构建 APK
flutter build apk

# 构建 iOS
flutter build ios
```

## 许可证

MIT License
