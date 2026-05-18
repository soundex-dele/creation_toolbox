import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/copywriting_service.dart';
import '../../shared/models/models.dart';

class CopywritingState {
  final List<Copywriting> copywritings;
  final bool isGenerating;
  final Copywriting? currentCopywriting;
  final String? error;

  CopywritingState({
    this.copywritings = const [],
    this.isGenerating = false,
    this.currentCopywriting,
    this.error,
  });

  CopywritingState copyWith({
    List<Copywriting>? copywritings,
    bool? isGenerating,
    Copywriting? currentCopywriting,
    String? error,
  }) {
    return CopywritingState(
      copywritings: copywritings ?? this.copywritings,
      isGenerating: isGenerating ?? this.isGenerating,
      currentCopywriting: currentCopywriting ?? this.currentCopywriting,
      error: error ?? this.error,
    );
  }
}

class CopywritingNotifier extends StateNotifier<CopywritingState> {
  final CopywritingService _service;

  CopywritingNotifier(this._service) : super(CopywritingState());

  Future<void> generate(String topic, CopywritingStyle style) async {
    state = state.copyWith(isGenerating: true, error: null);
    try {
      final copywriting = await _service.generateCopywriting(topic, style);
      state = state.copyWith(
        isGenerating: false,
        currentCopywriting: copywriting,
        copywritings: [...state.copywritings, copywriting],
      );
    } catch (e) {
      state = state.copyWith(isGenerating: false, error: e.toString());
    }
  }

  Future<void> loadCopywritings() async {
    final copywritings = await _service.getCopywritings();
    state = state.copyWith(copywritings: copywritings);
  }

  Future<void> save(Copywriting copywriting) async {
    await _service.saveCopywriting(copywriting);
  }

  Future<void> delete(String id) async {
    await _service.deleteCopywriting(id);
    state = state.copyWith(
      copywritings: state.copywritings.where((c) => c.id != id).toList(),
    );
  }

  void select(Copywriting copywriting) {
    state = state.copyWith(currentCopywriting: copywriting);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final copywritingProvider = StateNotifierProvider<CopywritingNotifier, CopywritingState>(
  (ref) => CopywritingNotifier(CopywritingService()),
);
