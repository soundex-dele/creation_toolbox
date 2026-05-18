import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import '../../shared/models/models.dart';
import '../services/api_service.dart';
import '../state/connection_state.dart';

class FileBrowserPage extends ConsumerStatefulWidget {
  final Project project;

  const FileBrowserPage({
    super.key,
    required this.project,
  });

  @override
  ConsumerState<FileBrowserPage> createState() => _FileBrowserPageState();
}

class _FileBrowserPageState extends ConsumerState<FileBrowserPage> {
  final List<String> _pathStack = [];
  List<FileSystemItem> _items = [];
  bool _isLoading = false;
  String? _error;

  late ApiService _apiService;

  @override
  void initState() {
    super.initState();
    _apiService = ApiService(baseUrl: ref.read(connectionProvider).serverUrl!);
    _loadDirectory('');
  }

  Future<void> _loadDirectory(String path) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final fullPath = path.isEmpty ? widget.project.path : '${widget.project.path}/$path';
      _items = await _apiService.getDirectoryContents(fullPath);
      _items.sort((a, b) {
        if (a.isDirectory && !b.isDirectory) return -1;
        if (!a.isDirectory && b.isDirectory) return 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _navigateInto(FileSystemItem item) {
    if (item.isDirectory) {
      _pathStack.add(item.name);
      _loadDirectory(_pathStack.join('/'));
    } else {
      _showPreview(item);
    }
  }

  void _navigateUp() {
    if (_pathStack.isNotEmpty) {
      _pathStack.removeLast();
      _loadDirectory(_pathStack.join('/'));
    }
  }

  void _showPreview(FileSystemItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FilePreviewPage(
          item: item,
          serverUrl: ref.read(connectionProvider).serverUrl!,
        ),
      ),
    );
  }

  void _showContextMenu(FileSystemItem item) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!item.isDirectory)
              ListTile(
                leading: const Icon(Icons.download),
                title: const Text('Download'),
                onTap: () {
                  Navigator.pop(context);
                  _downloadFile(item);
                },
              ),
            ListTile(
              leading: const Icon(Icons.file_copy),
              title: const Text('Rename'),
              onTap: () {
                Navigator.pop(context);
                _showRenameDialog(item);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('Delete'),
              textColor: Colors.red,
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmDialog(item);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _downloadFile(FileSystemItem item) async {
    try {
      final serverUrl = ref.read(connectionProvider).serverUrl!;
      final downloadUrl = '$serverUrl/api/files/${Uri.encodeComponent(item.path)}';

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Downloading ${item.name}...')),
        );
      }

      final bytes = await _apiService.downloadFile(item.path);

      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save file',
        fileName: item.name,
      );

      if (outputPath == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Download cancelled')),
          );
        }
        return;
      }

      final file = File(outputPath);
      await file.writeAsBytes(bytes);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved to: $outputPath')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Download failed: $e')),
        );
      }
    }
  }

  void _showRenameDialog(FileSystemItem item) {
    final controller = TextEditingController(text: item.name);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'New name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isEmpty || newName == item.name) return;

              Navigator.pop(context);

              try {
                final currentPath = _pathStack.join('/');
                final oldPath = currentPath.isEmpty
                    ? '${widget.project.path}/${item.name}'
                    : '${widget.project.path}/$currentPath/${item.name}';
                final newPath = currentPath.isEmpty
                    ? '${widget.project.path}/$newName'
                    : '${widget.project.path}/$currentPath/$newName';

                await _apiService.renameItem(oldPath, newPath);
                _loadDirectory(_pathStack.join('/'));

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Renamed successfully')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to rename: $e')),
                  );
                }
              }
            },
            child: const Text('Rename'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmDialog(FileSystemItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);

              try {
                final currentPath = _pathStack.join('/');
                final fullPath = currentPath.isEmpty
                    ? '${widget.project.path}/${item.name}'
                    : '${widget.project.path}/$currentPath/${item.name}';

                await _apiService.deleteItem(fullPath);
                _loadDirectory(_pathStack.join('/'));

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Deleted successfully')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to delete: $e')),
                  );
                }
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showUploadDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Upload Files'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select files to upload'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                Navigator.pop(context);
                await _pickAndUploadFiles();
              },
              child: const Text('Choose Files'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndUploadFiles() async {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Opening file picker...')),
      );
    }

    try {
      final filePicker = FilePicker.platform;
      if (filePicker == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error: File picker plugin not available')),
          );
        }
        print('ERROR: FilePicker.platform is null');
        return;
      }

      print('DEBUG: Platform: ${Platform.operatingSystem}');
      print('DEBUG: FilePicker available: $filePicker');

      final result = await filePicker.pickFiles(
        allowMultiple: true,
        type: FileType.any,
        withData: true,
      );

      if (result == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('File selection cancelled')),
          );
        }
        print('DEBUG: User cancelled file selection');
        return;
      }

      if (result.files.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No files selected')),
          );
        }
        return;
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Uploading ${result.files.length} file(s)...')),
        );
      }

      final currentPath = _pathStack.join('/');
      final uploadPath = currentPath.isEmpty
          ? widget.project.path
          : '${widget.project.path}/$currentPath';

      int uploaded = 0;
      final total = result.files.length;

      for (final file in result.files) {
        try {
          print('DEBUG: Uploading file: ${file.name}, path: ${file.path}');

          List<int> bytes;
          if (file.bytes != null) {
            bytes = file.bytes!;
          } else if (file.path != null) {
            final fileObj = File(file.path!);
            bytes = await fileObj.readAsBytes();
          } else {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Cannot read file: ${file.name}')),
              );
            }
            continue;
          }

          await _apiService.uploadFile(uploadPath, file.name, bytes);
          uploaded++;
          print('DEBUG: Uploaded ${file.name} successfully');
        } catch (e) {
          print('ERROR: Failed to upload ${file.name}: $e');
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to upload ${file.name}: $e')),
            );
          }
        }
      }

      _loadDirectory(_pathStack.join('/'));

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Uploaded $uploaded of $total files')),
        );
      }
    } catch (e, stackTrace) {
      print('ERROR: Unexpected error in _pickAndUploadFiles: $e');
      print('Stack trace: $stackTrace');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  void _createFolder() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Folder'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Folder name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isEmpty) return;

              Navigator.pop(context);

              try {
                final currentPath = _pathStack.join('/');
                final folderPath = currentPath.isEmpty
                    ? widget.project.path
                    : '${widget.project.path}/$currentPath';

                final apiUrl = ref.read(connectionProvider).serverUrl!;
                final createFolderService = ApiService(baseUrl: apiUrl);
                await createFolderService.createDirectory(folderPath, name);
                _loadDirectory(_pathStack.join('/'));

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Folder "$name" created')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to create folder: $e')),
                  );
                }
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _pathStack.isEmpty
            ? Text(widget.project.name)
            : Text(_pathStack.last),
        leading: _pathStack.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _navigateUp,
              ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _loadDirectory(_pathStack.join('/')),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(_error!),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => _loadDirectory(_pathStack.join('/')),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _items.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.folder_open,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Empty folder',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return FileGridItem(
                          item: item,
                          serverUrl: ref.read(connectionProvider).serverUrl!,
                          onTap: () => _navigateInto(item),
                          onSecondaryTap: () => _showContextMenu(item),
                          onLongPress: () => _showContextMenu(item),
                        );
                      },
                    ),
      floatingActionButton: _buildFloatingActionButtons(),
    );
  }

  Widget _buildFloatingActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        FloatingActionButton(
          onPressed: _createFolder,
          tooltip: 'Create Folder',
          child: const Icon(Icons.create_new_folder),
        ),
        const SizedBox(width: 16),
        FloatingActionButton(
          onPressed: _showUploadDialog,
          tooltip: 'Upload Files',
          child: const Icon(Icons.upload_file),
        ),
      ],
    );
  }
}

class FileGridItem extends StatelessWidget {
  final FileSystemItem item;
  final String serverUrl;
  final VoidCallback onTap;
  final VoidCallback? onSecondaryTap;
  final VoidCallback? onLongPress;

  const FileGridItem({
    super.key,
    required this.item,
    required this.serverUrl,
    required this.onTap,
    this.onSecondaryTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onSecondaryTap: onSecondaryTap,
        onLongPress: onLongPress,
        child: Column(
          children: [
            Expanded(
              child: _buildThumbnail(context),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (!item.isDirectory && item.size != null)
                    Text(
                      _formatSize(item.size!),
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 10,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail(BuildContext context) {
    if (item.isDirectory) {
      return Container(
        color: Colors.blue[50],
        child: const Center(
          child: Icon(Icons.folder, size: 48, color: Colors.blue),
        ),
      );
    }

    if (item.isImage && item.thumbnailUrl != null) {
      return CachedNetworkImage(
        imageUrl: '$serverUrl${item.thumbnailUrl}',
        fit: BoxFit.cover,
        placeholder: (context, url) => _buildLoadingPlaceholder(),
        errorWidget: (context, url, error) => _buildPlaceholder(context),
      );
    }

    if (item.isVideo) {
      return Container(
        color: Colors.grey[200],
        child: Stack(
          fit: StackFit.expand,
          children: [
            item.thumbnailUrl != null
                ? CachedNetworkImage(
                    imageUrl: '$serverUrl${item.thumbnailUrl}',
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) => const SizedBox(),
                  )
                : const SizedBox(),
            const Center(
              child: Icon(Icons.play_circle_outline, size: 48, color: Colors.white),
            ),
          ],
        ),
      );
    }

    return _buildPlaceholder(context);
  }

  Widget _buildLoadingPlaceholder() {
    return Container(
      color: Colors.grey[200],
      child: const Center(
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    return Container(
      color: Colors.grey[200],
      child: const Center(
        child: Icon(Icons.insert_drive_file, size: 32),
      ),
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}

class FilePreviewPage extends StatelessWidget {
  final FileSystemItem item;
  final String serverUrl;

  const FilePreviewPage({
    super.key,
    required this.item,
    required this.serverUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(item.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () => _downloadFile(context),
          ),
        ],
      ),
      body: Center(
        child: _buildPreview(context),
      ),
    );
  }

  Widget _buildPreview(BuildContext context) {
    if (item.isImage) {
      return InteractiveViewer(
        child: CachedNetworkImage(
          imageUrl: '$serverUrl/api/files/${Uri.encodeComponent(item.path)}',
          fit: BoxFit.contain,
          placeholder: (context, url) => const CircularProgressIndicator(),
        ),
      );
    }

    if (item.isVideo) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 300,
            height: 200,
            color: Colors.black,
            child: const Center(
              child: Icon(Icons.play_arrow, size: 64, color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Video preview not supported',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.insert_drive_file,
          size: 128,
          color: Colors.grey[400],
        ),
        const SizedBox(height: 16),
        Text(
          'Preview not available',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text('${_formatSize(item.size ?? 0)}'),
      ],
    );
  }

  void _downloadFile(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Download functionality not implemented')),
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}