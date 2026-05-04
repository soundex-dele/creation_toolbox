import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../state/connection_state.dart';
import '../state/project_state.dart';
import 'projects_page.dart';

class ConnectionPage extends ConsumerStatefulWidget {
  const ConnectionPage({super.key});

  @override
  ConsumerState<ConnectionPage> createState() => _ConnectionPageState();
}

class _ConnectionPageState extends ConsumerState<ConnectionPage> {
  final _controller = TextEditingController(text: 'http://localhost:8080');
  bool _isDiscovering = false;
  bool _hasTriedAutoConnect = false;

  @override
  void initState() {
    super.initState();
    // 延迟尝试自动连接本地服务器
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted && !_hasTriedAutoConnect) {
        _hasTriedAutoConnect = true;
        _tryAutoConnect();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _tryAutoConnect() async {
    await _connectToUrl('http://localhost:8080', silent: true);
  }

  Future<void> _connect() async {
    final url = _controller.text.trim();
    if (url.isEmpty) return;
    await _connectToUrl(url, silent: false);
  }

  Future<void> _connectToUrl(String url, {bool silent = false}) async {
    ref.read(connectionProvider.notifier).setConnecting();

    try {
      final apiService = ApiService(baseUrl: url);
      await apiService.testConnection();

      ref.read(connectionProvider.notifier)
        ..setServerUrl(url)
        ..setConnected();

      ref.read(projectProvider.notifier).setApiService(apiService);
      await ref.read(projectProvider.notifier).loadProjects();

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const ProjectsPage()),
        );
      }
    } catch (e) {
      ref.read(connectionProvider.notifier).setError(e.toString());
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Connection failed: $e')),
        );
      }
    }
  }

  Future<void> _discoverServers() async {
    setState(() => _isDiscovering = true);

    try {
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Discovery not yet implemented')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isDiscovering = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(connectionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Connect to Server'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_sync,
              size: 80,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'Video Resource Sync',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Connecting to local server...',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
            const SizedBox(height: 48),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Server Address',
                hintText: 'http://localhost:8080',
                prefixIcon: Icon(Icons.computer),
                border: OutlineInputBorder(),
              ),
              enabled: connectionState.status != ConnectionStatus.connecting,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: connectionState.status == ConnectionStatus.connecting
                    ? null
                    : _connect,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: connectionState.status == ConnectionStatus.connecting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Connect'),
              ),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: _isDiscovering ? null : _discoverServers,
              icon: _isDiscovering
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.search),
              label: const Text('Discover Servers'),
            ),
          ],
        ),
      ),
    );
  }
}
