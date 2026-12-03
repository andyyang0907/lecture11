# data_app

第 11 课「网络访问与异步交互」课堂作业：基于课程统一数据集的图书借阅榜。

## 功能

- **数据链路**：`http` GET 课程统一数据集，8 秒超时，三分类错误（网络层 / 超时 / 业务层非 200）
- **模型化**：`Book.fromJson` 全字段严格版 + `Book.fromJsonSafe` 缺字段兜底版
- **三态列表**：加载中 / 错误可重试 / 空态；点击进详情页展示全部字段
- **刷新与分页**：下拉刷新第一页，滚动到底自动加载第二页
- **本地缓存**：成功结果写入 `shared_preferences`，冷启动先显缓存再刷新（先旧后新）
- **关于页**：数据来源与「教学演示虚构数据，非真实统计」声明

## 关键点

- `_future`/状态列表缓存在成员变量，避免 build 里直接发请求造成请求风暴
- 只有 HTTP 200 才写缓存，缓存可清理
- 数据源：`https://raw.githubusercontent.com/thiswind/flutter-book-demos/main/dataset`

## 运行

```bash
flutter pub get
flutter run -d chrome
```

## 测试

```bash
flutter test
```

## 提交历史

- feat: fetch & model books
- feat: three-state list & detail
- feat: pagination, local cache & data-source note
