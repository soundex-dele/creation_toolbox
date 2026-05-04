import 'dart:io';
import 'package:path/path.dart' as p;

class FileService {
  final String projectsRoot;

  FileService(this.projectsRoot);

  Directory get _rootDir => Directory(projectsRoot);

  Future<void> initialize() async {
    final dir = _rootDir;
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
  }

  Future<List<String>> getProjectNames() async {
    final entities = await _rootDir.list().toList();
    return entities
        .whereType<Directory>()
        .map((d) => p.basename(d.path))
        .toList();
  }

  Future<List<FileSystemEntity>> getDirectoryContents(String projectPath) async {
    final dir = Directory(p.join(projectsRoot, projectPath));
    if (!await dir.exists()) {
      throw NotFoundException('Directory not found: $projectPath');
    }
    return dir.list().toList();
  }

  Future<Directory> createProject(String name) async {
    final dir = Directory(p.join(projectsRoot, name));
    if (await dir.exists()) {
      throw ConflictException('Project already exists: $name');
    }
    await dir.create(recursive: true);
    return dir;
  }

  Future<File> createDirectory(String projectPath, String name) async {
    final dir = Directory(p.join(projectsRoot, projectPath, name));
    if (await dir.exists()) {
      throw ConflictException('Directory already exists: $name');
    }
    await dir.create(recursive: true);
    return dir as File;
  }

  Future<void> deleteItem(String path) async {
    final entity = FileSystemEntity.isDirectorySync(p.join(projectsRoot, path))
        ? Directory(p.join(projectsRoot, path))
        : File(p.join(projectsRoot, path));

    if (!await entity.exists()) {
      throw NotFoundException('Item not found: $path');
    }

    if (entity is Directory) {
      await entity.delete(recursive: true);
    } else {
      await entity.delete();
    }
  }

  Future<void> renameItem(String oldPath, String newPath) async {
    final entity = FileSystemEntity.isDirectorySync(p.join(projectsRoot, oldPath))
        ? Directory(p.join(projectsRoot, oldPath))
        : File(p.join(projectsRoot, oldPath));

    if (!await entity.exists()) {
      throw NotFoundException('Item not found: $oldPath');
    }

    await entity.rename(p.join(projectsRoot, newPath));
  }

  String getFullPath(String relativePath) {
    return p.join(projectsRoot, relativePath);
  }
}

class NotFoundException implements Exception {
  final String message;
  NotFoundException(this.message);
}

class ConflictException implements Exception {
  final String message;
  ConflictException(this.message);
}
