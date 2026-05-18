import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../shared/models/models.dart';

class ApiService {
  final String baseUrl;
  final http.Client _client;

  ApiService({
    required this.baseUrl,
    http.Client? client,
  }) : _client = client ?? http.Client();

  Future<List<Project>> getProjects() async {
    final response = await _client.get(Uri.parse('$baseUrl/api/projects'));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Project.fromJson(json)).toList();
    } else {
      throw ApiException('Failed to load projects: ${response.statusCode}');
    }
  }

  Future<Project> createProject(String name) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/api/projects'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'name': name}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Project.fromJson(json.decode(response.body));
    } else {
      throw ApiException('Failed to create project: ${response.statusCode}');
    }
  }

  Future<List<FileSystemItem>> getDirectoryContents(String projectPath) async {
    final response = await _client.get(
      Uri.parse('$baseUrl/api/files/${Uri.encodeComponent(projectPath)}'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => FileSystemItem.fromJson(json)).toList();
    } else {
      throw ApiException('Failed to load files: ${response.statusCode}');
    }
  }

  Future<void> uploadFile(String projectPath, String filename, List<int> bytes) async {
    final request = http.Request('POST', Uri.parse('$baseUrl/api/files/${Uri.encodeComponent(projectPath)}'));
    request.headers['Content-Type'] = 'application/octet-stream';
    request.headers['X-File-Name'] = filename;
    request.bodyBytes = bytes;

    final response = await _client.send(request);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw ApiException('Failed to upload file: ${response.statusCode}');
    }
  }

  Future<void> createDirectory(String projectPath, String name) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/api/files/${Uri.encodeComponent(projectPath)}'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'name': name, 'isDirectory': true}),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw ApiException('Failed to create directory: ${response.statusCode}');
    }
  }

  Future<void> deleteItem(String path) async {
    final response = await _client.delete(
      Uri.parse('$baseUrl/api/files/${Uri.encodeComponent(path)}'),
    );

    if (response.statusCode != 200) {
      throw ApiException('Failed to delete: ${response.statusCode}');
    }
  }

  Future<void> renameItem(String oldPath, String newPath) async {
    final response = await _client.put(
      Uri.parse('$baseUrl/api/files/${Uri.encodeComponent(oldPath)}'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'newPath': newPath}),
    );

    if (response.statusCode != 200) {
      throw ApiException('Failed to rename: ${response.statusCode}');
    }
  }

  Future<List<int>> downloadFile(String path) async {
    final response = await _client.get(
      Uri.parse('$baseUrl/api/files/${Uri.encodeComponent(path)}'),
    );

    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else {
      throw ApiException('Failed to download file: ${response.statusCode}');
    }
  }

  Future<String> getThumbnailUrl(String path) {
    return Future.value('$baseUrl/api/thumbnail/${Uri.encodeComponent(path)}');
  }

  Future<void> testConnection() async {
    final response = await _client.get(Uri.parse('$baseUrl/api/projects'));

    if (response.statusCode != 200) {
      throw ApiException('Connection failed: ${response.statusCode}');
    }
  }

  void dispose() {
    _client.close();
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}
