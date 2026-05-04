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

    // Projects
    router.get('/api/projects', _getProjects);
    router.post('/api/projects', _createProject);

    // Files
    router.get('/api/files/<projectPath|.+>', _getFiles);
    router.post('/api/files/<projectPath|.+>', _uploadFile);
    router.delete('/api/files/<path|.+>', _deleteItem);
    router.put('/api/files/<path|.+>', _renameItem);

    // Thumbnails
    router.get('/api/thumbnail/<path|.+>', _getThumbnail);

    // Serve static files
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

      if (name.isEmpty) {
        return Response.badRequest(body: 'Project name is required');
      }

      final dir = await fileService.createProject(name);
      return Response.ok(json.encode({
        'name': name,
        'path': name,
        'fileCount': 0,
        'lastModified': dir.statSync().modified.toIso8601String(),
      }), headers: {
        'Content-Type': 'application/json',
      });
    } on ConflictException catch (e) {
      return Response(409, body: e.message);
    } catch (e) {
      return Response.internalServerError(body: e.toString());
    }
  }

  Future<Response> _getFiles(Request request) async {
    try {
      final projectPath = request.params['projectPath'];
      final entities = await fileService.getDirectoryContents(projectPath!);

      final items = await Future.wait(entities.map((entity) async {
        final stat = await statOrNull(entity);
        if (stat == null) return null;

        final name = p.basename(entity.path);
        final relativePath = p.join(projectPath, name);
        final isDirectory = entity is Directory;

        return {
          'name': name,
          'path': relativePath,
          'isDirectory': isDirectory,
          'size': isDirectory ? null : stat.size,
          'lastModified': stat.modified.toIso8601String(),
          'thumbnailUrl': !isDirectory ? '/api/thumbnail/$relativePath' : null,
        };
      }));

      final filteredItems = items.whereType<Map<String, dynamic>>().toList();

      return Response.ok(json.encode(filteredItems), headers: {
        'Content-Type': 'application/json',
      });
    } on NotFoundException catch (e) {
      return Response.notFound(e.message);
    } catch (e) {
      return Response.internalServerError(body: e.toString());
    }
  }

  Future<Response> _uploadFile(Request request) async {
    try {
      final projectPath = request.params['projectPath'];
      final filename = request.headers['X-File-Name'] ?? 'upload';

      final fullPath = fileService.getFullPath(p.join(projectPath!, filename));
      final file = File(fullPath);

      final sink = file.openWrite();
      await request.read().pipe(sink);
      await sink.close();

      return Response.ok(json.encode({
        'name': filename,
        'path': p.join(projectPath, filename),
        'size': file.lengthSync(),
      }), headers: {
        'Content-Type': 'application/json',
      });
    } catch (e) {
      return Response.internalServerError(body: e.toString());
    }
  }

  Future<Response> _deleteItem(Request request) async {
    try {
      final path = request.params['path'];
      await fileService.deleteItem(path!);
      return Response.ok('Deleted');
    } on NotFoundException catch (e) {
      return Response.notFound(e.message);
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

      await fileService.renameItem(oldPath!, newPath);
      return Response.ok('Renamed');
    } on NotFoundException catch (e) {
      return Response.notFound(e.message);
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
        // Serve image directly
        final bytes = await file.readAsBytes();
        return Response.ok(bytes, headers: {
          'Content-Type': _getContentType(extension),
          'Cache-Control': 'public, max-age=3600',
        });
      } else if (['.mp4', '.mov', '.avi', '.mkv'].contains(extension)) {
        // TODO: Generate video thumbnail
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
    } catch (e) {
      return null;
    }
    return null;
  }
}
