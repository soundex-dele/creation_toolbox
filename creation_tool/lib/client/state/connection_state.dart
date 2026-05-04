import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ConnectionStatus {
  disconnected,
  connecting,
  connected,
  error,
}

class ConnectionState {
  final String? serverUrl;
  final ConnectionStatus status;
  final String? errorMessage;

  ConnectionState({
    this.serverUrl,
    this.status = ConnectionStatus.disconnected,
    this.errorMessage,
  });

  ConnectionState copyWith({
    String? serverUrl,
    ConnectionStatus? status,
    String? errorMessage,
  }) {
    return ConnectionState(
      serverUrl: serverUrl ?? this.serverUrl,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class ConnectionNotifier extends StateNotifier<ConnectionState> {
  ConnectionNotifier() : super(ConnectionState());

  void setServerUrl(String url) {
    state = state.copyWith(serverUrl: url);
  }

  void setConnecting() {
    state = state.copyWith(status: ConnectionStatus.connecting, errorMessage: null);
  }

  void setConnected() {
    state = state.copyWith(status: ConnectionStatus.connected, errorMessage: null);
  }

  void setError(String message) {
    state = state.copyWith(status: ConnectionStatus.error, errorMessage: message);
  }

  void disconnect() {
    state = ConnectionState();
  }
}

final connectionProvider = StateNotifierProvider<ConnectionNotifier, ConnectionState>(
  (ref) => ConnectionNotifier(),
);
