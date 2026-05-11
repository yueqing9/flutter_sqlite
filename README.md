# xm_example — Flutter SQLite 示例项目

基于 Flutter 官方 Cookbook 的 [Persist data with SQLite](https://docs.flutter.dev/cookbook/persistence/sqlite) 教程，使用 `sqflite` 插件实现本地 SQLite 数据库的完整 CRUD 操作。

## 项目简介

本项目演示了如何在 Flutter 中使用 SQLite 进行数据持久化，包含：

- **Dog 数据模型** — 包含 `id`、`name`、`age` 三个字段
- **数据库操作** — 插入、查询、更新、删除四个核心函数
- **可视化界面** — 列表展示、弹窗编辑、滑动删除

## 技术栈

| 依赖    | 版本    | 用途                 |
| ------- | ------- | -------------------- |
| Flutter | >=3.0.0 | UI 框架              |
| sqflite | ^2.4.2  | SQLite 数据库操作    |
| path    | ^1.9.1  | 构建跨平台数据库路径 |

## 项目结构

```
xm_example/
├── lib/
│   └── main.dart              # 主程序（数据模型 + 数据库操作 + UI）
├── test/
│   └── widget_test.dart       # 测试文件
├── pubspec.yaml               # 项目依赖配置
└── ...
```

## 启动步骤

### 1. 环境准备

确保已安装 Flutter SDK 并配置好环境变量：

```bash
flutter --version
```

### 2. 进入项目目录

```bash
cd xm_example
```

### 3. 安装依赖

```bash
flutter pub get
```

### 4. 运行项目

```bash
# 在已连接的设备或模拟器上运行
flutter run

# 或指定设备运行
flutter run -d chrome        # Chrome 浏览器
flutter run -d windows       # Windows 桌面
flutter run -d emulator-5554 # Android 模拟器
```

> **注意**：`sqflite` 仅支持 Android、iOS 和 macOS 平台。在 Windows 和 Chrome 上运行需要使用 `sqflite_common_ffi` 或其他适配方案。

## 操作说明

### 添加 Dog

1. 点击页面右下角的 **蓝色 "+" 按钮**
2. 在弹窗中输入 **Name**（名称）和 **Age**（年龄）
3. 点击 **确定** 保存

### 编辑 Dog

1. 在列表中找到要编辑的 Dog
2. 点击该行右侧的 **铅笔图标**
3. 在弹窗中修改 Name 或 Age
4. 点击 **保存**

### 删除 Dog

1. 在列表中找到要删除的 Dog
2. 点击该行右侧的 **垃圾桶图标**
3. 该 Dog 将立即从数据库和列表中移除

## 核心代码说明

### 数据模型

```dart
class Dog {
  final int id;
  final String name;
  final int age;

  Dog({required this.id, required this.name, required this.age});

  Map<String, Object?> toMap() {
    return {'id': id, 'name': name, 'age': age};
  }
}
```

### 数据库初始化

```dart
final database = openDatabase(
  join(await getDatabasesPath(), 'doggie_database.db'),
  onCreate: (db, version) {
    return db.execute(
      'CREATE TABLE dogs(id INTEGER PRIMARY KEY, name TEXT, age INTEGER)',
    );
  },
  version: 1,
);
```

### CRUD 函数

| 函数                 | 说明                           |
| -------------------- | ------------------------------ |
| `insertDog(Dog dog)` | 插入一条记录，冲突时替换       |
| `dogs()`             | 查询所有记录，返回 `List<Dog>` |
| `updateDog(Dog dog)` | 按 id 更新记录                 |
| `deleteDog(int id)`  | 按 id 删除记录                 |

## 数据库信息

- **数据库文件**：`doggie_database.db`
- **存储路径**：平台默认数据库路径（通过 `getDatabasesPath()` 获取）
  - Android: `/data/data/<package_name>/databases/`
  - iOS: `<app>/Documents/` 或 `<app>/Library/`
  - macOS: `~/Library/Containers/<bundle_id>/Data/`
- **表名**：`dogs`
- **字段**：`id` (INTEGER PK), `name` (TEXT), `age` (INTEGER)

## 常见问题

### Q: 运行报错 `Context can't be assigned to BuildContext`

A: `path` 包导出了 `Context` 类，与 Flutter 的 `BuildContext` 冲突。导入时使用 `show join` 限制导入：

```dart
import 'package:path/path.dart' show join;
```

### Q: 数据库文件在哪里？如何查看？

A: Android 可通过 Android Studio 的 Device File Explorer 查看，iOS 可通过 Xcode 的 Devices and Simulators 导出。

### Q: 如何清空数据库重新开始？

A: 卸载应用后重新安装，或手动删除数据库文件后重启应用。
