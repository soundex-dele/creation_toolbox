import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/models.dart';
import '../services/api_service.dart';

class ProjectState {
  final List<Project> projects;
  final bool isLoading;
  final String? error;

  ProjectState({
    this.projects = const [],
    this.isLoading = false,
    this.error,
  });

  ProjectState copyWith({
    List<Project>? projects,
    bool? isLoading,
    String? error,
  }) {
    return ProjectState(
      projects: projects ?? this.projects,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class ProjectNotifier extends StateNotifier<ProjectState> {
  ApiService? _apiService;

  ProjectNotifier() : super(ProjectState());

  void setApiService(ApiService service) {
    _apiService = service;
  }

  Future<void> loadProjects() async {
    if (_apiService == null) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final projects = await _apiService!.getProjects();
      state = state.copyWith(projects: projects, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> createProject(String name) async {
    if (_apiService == null) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final project = await _apiService!.createProject(name);
      state = state.copyWith(
        projects: [...state.projects, project],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }
}

final projectProvider = StateNotifierProvider<ProjectNotifier, ProjectState>(
  (ref) => ProjectNotifier(),
);
