import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('关于')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(
            leading: Icon(Icons.source),
            title: Text('数据来源'),
            subtitle: Text(
                '课程统一数据集（thiswind/flutter-book-demos 的 dataset 目录），'
                '由课程教师托管，为本课程唯一数据基准。'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('数据性质声明'),
            subtitle: Text(
                '本应用展示的图书与借阅数据均为教学演示虚构数据，非真实统计结果，'
                '不得用于任何实际业务或对外发布。'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.wifi_off),
            title: Text('离线可用'),
            subtitle: Text(
                '网络不可用或超时时，应用会先显示最近一次成功请求的本地缓存；'
                '缓存仅保存 HTTP 200 的成功结果，可在拉取失败时重试刷新。'),
          ),
        ],
      ),
    );
  }
}
