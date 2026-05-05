import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'client/ui/connection_page.dart';
import 'server/server.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 启动内置服务器（后台）
  _startServerInBackground();

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

void _startServerInBackground() {
  // 在后台启动服务器，不阻塞 UI
  ServerLauncher().start(
    onServerStarted: (url) {
      print('内置服务器已启动: $url');
      // 可以在这里自动连接到本地服务器
    },
    onError: (error) {
      print('服务器启动失败: $error');
    },
  );
}

class ServerLauncher {
  void start({
    void Function(String url)? onServerStarted,
    void Function(String error)? onError,
  }) async {
    try {
      final server = CreationServer(port: 8080);
      await server.start();
      onServerStarted?.call('http://localhost:8080');
    } catch (e) {
      onError?.call(e.toString());
    }
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Video Resource Sync',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ConnectionPage(),
    );
  }
}
