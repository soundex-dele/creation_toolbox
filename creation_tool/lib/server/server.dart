import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:multicast_dns/multicast_dns.dart';
import 'services/file_service.dart';
import 'api/api_handlers.dart';

class CreationServer {
  final String host;
  final int port;
  final String projectsRoot;
  HttpServer? _server;

  CreationServer({
    this.host = '0.0.0.0',
    this.port = 8080,
    String? projectsRoot,
  }) : projectsRoot = projectsRoot ?? (Platform.environment['APPDATA'] != null
          ? '${Platform.environment['APPDATA']}/creation_tool/projects'
          : './projects');

  Future<void> start() async {
    final fileService = FileService(projectsRoot);
    await fileService.initialize();

    final handlers = ApiHandlers(fileService);
    final handler = const Pipeline()
        .addMiddleware(logRequests())
        .addHandler(handlers.router);

    _server = await io.serve(handler, host, port);
    print('Server running on http://$host:$port');

    await _startMDNS();
  }

  Future<void> stop() async {
    await _server?.close();
    print('Server stopped');
  }

  Future<void> _startMDNS() async {
    try {
      final mdns = MDnsClient();
      await mdns.start();

      // Start mDNS service discovery
      // Note: multicast_dns package API may vary
      print('mDNS started on port $port');
    } catch (e) {
      print('mDNS failed: $e');
    }
  }
}

Future<void> main(List<String> args) async {
  final server = CreationServer(
    port: int.parse(Platform.environment['PORT'] ?? '8080'),
  );
  await server.start();
}
