import 'dart:io';
import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../services/file_service.dart';

class ApiHandlers {
  final FileService fileService;

  ApiHandlers(this.fileService);

  Handler get router {
    final router = Router();

    router.get('/api/projects', _getProjects);
    router.post('/api/projects', _createProject);

    router.get('/api/files/<projectPath|.+>', _getFileOrDirectory);
    router.post('/api/files/<projectPath|.+>', _uploadFile);
    router.delete('/api/files/<path|.+>', _deleteItem);
    router.put('/api/files/<path|.+>', _renameItem);

    router.get('/api/thumbnail/<path|.+>', _getThumbnail);

    router.get('/<path|.+>', _serveFile);

    return router;
  }

  Future<Response> _getProjects(Request request) async {
    try {
      final projects = await fileService.getProjectNames();
      final data = projects.map((name) {
        final dir = Directory(fileService.getFullPath(name));
        return {
          'name': name,
          'path': name,
          'fileCount': dir.listSync().length,
          'lastModified': dir.statSync().modified.toIso8601String(),
        };
      }).toList();

      return Response.ok(json.encode(data), headers: {
        'Content-Type': 'application/json',
      });
    } catch (e) {
      return Response.internalServerError(body: e.toString());
    }
  }

  Future<Response> _createProject(Request request) async {
    try {
      final body = await request.readAsString();
      final data = json.decode(body) as Map<String, dynamic>;
      final name = data['name'] as String;

      await fileService.createProject(name);

      return Response.ok(json.encode({
        'name': name,
        'path': name,
      }), headers: {
        'Content-Type': 'application/json',
      });
    } catch (e) {
      return Response.internalServerError(body: e.toString());
    }
  }

  Future<Response> _getFileOrDirectory(Request request) async {
    try {
      final projectPath = request.params['projectPath'];
      final requestUri = request.requestedUri.toString();
      
      print('DEBUG _getFileOrDirectory:');
      print('  Request URI: $requestUri');
      print('  Raw projectPath param: "$projectPath"');
      print('  projectsRoot: "${fileService.projectsRoot}"');

      final decodedPath = Uri.decodeComponent(projectPath!);
      print('  Decoded path: "$decodedPath"');

      final fullPath = fileService.getFullPath(decodedPath);
      print('  Full path: "$fullPath"');

      final file = File(fullPath);
      final directory = Directory(fullPath);

      final fileExists = await file.exists();
      final dirExists = await directory.exists();
      print('  file.exists: $fileExists');
      print('  directory.exists: $dirExists');

      if (fileExists) {
        final bytes = await file.readAsBytes();
        final extension = p.extension(fullPath).toLowerCase();
        
        return Response.ok(bytes, headers: {
          'Content-Type': _getContentType(extension),
          'Content-Disposition': 'attachment; filename="${p.basename(fullPath)}"',
        });
      } else if (dirExists) {
        final items = await _getDirectoryItems(directory);
        return Response.ok(json.encode(items), headers: {
          'Content-Type': 'application/json',
        });
      } else {
        print('DEBUG _getFileOrDirectory: Path not found: $fullPath');
        return Response.notFound('Path not found: $fullPath');
      }
    } catch (e) {
      print('ERROR _getFileOrDirectory: $e');
      return Response.internalServerError(body: e.toString());
    }
  }

  Future<List<Map<String, dynamic>>> _getDirectoryItems(Directory dir) async {
    final items = <Map<String, dynamic>>[];
    await for (final entity in dir.list()) {
      final stat = await statOrNull(entity);
      if (stat == null) continue;

      final isDirectory = entity is Directory;
      final name = p.basename(entity.path);

      if (name.startsWith('.')) continue;

      final relativePath = p.relative(entity.path, from: fileService.projectsRoot);
      print('DEBUG _getDirectoryItems: entity.path="${entity.path}", relativePath="$relativePath"');

      Map<String, dynamic> item = {
        'name': name,
        'path': relativePath,
        'isDirectory': isDirectory,
        'size': isDirectory ? null : stat.size,
        'lastModified': stat.modified.toIso8601String(),
        'isImage': false,
        'isVideo': false,
        'thumbnailUrl': null,
      };

      if (!isDirectory) {
        final extension = p.extension(entity.path).toLowerCase();
        if (['.jpg', '.jpeg', '.png', '.gif', '.webp'].contains(extension)) {
          item['isImage'] = true;
          item['thumbnailUrl'] = '/api/thumbnail/${Uri.encodeComponent(relativePath)}';
        } else if (['.mp4', '.mov', '.avi', '.mkv'].contains(extension)) {
          item['isVideo'] = true;
        }
      }

      items.add(item);
    }

    items.sort((a, b) {
      if (a['isDirectory'] && !b['isDirectory']) return -1;
      if (!a['isDirectory'] && b['isDirectory']) return 1;
      return a['name'].toLowerCase().compareTo(b['name'].toLowerCase());
    });

    return items;
  }

  Future<Response> _uploadFile(Request request) async {
    try {
      final projectPath = request.params['projectPath'];

      final contentType = request.headers['Content-Type'];
      if (contentType == 'application/json') {
        final body = await request.readAsString();
        final data = json.decode(body) as Map<String, dynamic>;
        final name = data['name'] as String;
        final isDirectory = data['isDirectory'] as bool? ?? false;

        if (isDirectory) {
          await fileService.createDirectory(projectPath!, name);
          return Response.ok(json.encode({
            'name': name,
            'path': p.join(projectPath, name),
            'isDirectory': true,
          }), headers: {
            'Content-Type': 'application/json',
          });
        }
      }

      final filename = request.headers['X-File-Name'] ?? 'upload';

      final fullPath = fileService.getFullPath(p.join(projectPath!, filename));
      final file = File(fullPath);

      await file.parent?.create(recursive: true);

      final bytes = await request.read().expand((e) => e).toList();
      await file.writeAsBytes(bytes);

      return Response.ok(json.encode({
        'name': filename,
        'path': p.join(projectPath, filename),
        'size': file.lengthSync(),
      }), headers: {
        'Content-Type': 'application/json',
      });
    } on ConflictException catch (e) {
      return Response(409, body: e.message);
    } catch (e) {
      print('ERROR: Failed to upload file: $e');
      return Response.internalServerError(body: e.toString());
    }
  }

  Future<Response> _deleteItem(Request request) async {
    try {
      final path = request.params['path'];
      final fullPath = fileService.getFullPath(path!);

      final file = File(fullPath);
      final directory = Directory(fullPath);

      if (await file.exists()) {
        await file.delete();
      } else if (await directory.exists()) {
        await directory.delete(recursive: true);
      } else {
        return Response.notFound('Item not found');
      }

      return Response.ok('Deleted');
    } catch (e) {
      return Response.internalServerError(body: e.toString());
    }
  }

  Future<Response> _renameItem(Request request) async {
    try {
      final oldPath = request.params['path'];
      final body = await request.readAsString();
      final data = json.decode(body) as Map<String, dynamic>;
      final newPath = data['newPath'] as String;

      final oldFullPath = fileService.getFullPath(oldPath!);
      final newFullPath = fileService.getFullPath(newPath);

      final file = File(oldFullPath);
      final directory = Directory(oldFullPath);

      if (await file.exists()) {
        await file.rename(newFullPath);
      } else if (await directory.exists()) {
        await directory.rename(newFullPath);
      } else {
        return Response.notFound('Item not found');
      }

      return Response.ok('Renamed');
    } catch (e) {
      return Response.internalServerError(body: e.toString());
    }
  }

  Future<Response> _getThumbnail(Request request) async {
    try {
      final path = request.params['path'];
      final fullPath = fileService.getFullPath(path!);
      final file = File(fullPath);

      if (!await file.exists()) {
        return Response.notFound('File not found');
      }

      final extension = p.extension(fullPath).toLowerCase();
      if (['.jpg', '.jpeg', '.png', '.gif', '.webp'].contains(extension)) {
        final bytes = await file.readAsBytes();
        return Response.ok(bytes, headers: {
          'Content-Type': _getContentType(extension),
          'Cache-Control': 'public, max-age=3600',
        });
      } else if (['.mp4', '.mov', '.avi', '.mkv'].contains(extension)) {
        return Response(501, body: 'Video thumbnails not yet implemented');
      }

      return Response.notFound('Unsupported file type');
    } catch (e) {
      return Response.internalServerError(body: e.toString());
    }
  }

  Future<Response> _serveFile(Request request) async {
    try {
      final path = request.params['path'];
      final fullPath = fileService.getFullPath(path!);
      final file = File(fullPath);

      if (!await file.exists()) {
        return Response.notFound('File not found');
      }

      final extension = p.extension(fullPath).toLowerCase();
      final bytes = await file.readAsBytes();

      return Response.ok(bytes, headers: {
        'Content-Type': _getContentType(extension),
        'Content-Disposition': 'attachment; filename="${p.basename(fullPath)}"',
      });
    } catch (e) {
      return Response.internalServerError(body: e.toString());
    }
  }

  String _getContentType(String extension) {
    switch (extension) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.gif':
        return 'image/gif';
      case '.webp':
        return 'image/webp';
      case '.mp4':
        return 'video/mp4';
      case '.webm':
        return 'video/webm';
      default:
        return 'application/octet-stream';
    }
  }

  Future<FileStat?> statOrNull(FileSystemEntity entity) async {
    try {
      if (entity is File) {
        return await entity.stat();
      } else if (entity is Directory) {
        return await entity.stat();
      }
    } catch (_) {}
    return null;
  }
}

class ConflictException implements Exception {
  final String message;
  ConflictException(this.message);
}
