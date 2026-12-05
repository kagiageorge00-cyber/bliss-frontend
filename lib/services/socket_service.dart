import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:flutter/material.dart';
import '../config/app_config.dart';

typedef NotificationCallback = void Function(Map<String, dynamic> data);

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  io.Socket? _socket;
  NotificationCallback? onNotification;

  void connect({String? token}) {
    final url = AppConfig.backendUrl.replaceAll(RegExp(r'/$'), '');
    final options = <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
      'path': '/socket.io',
      'reconnection': true,
      'secure': url.startsWith('https'),
    };

    if (token != null && token.isNotEmpty) {
      options['auth'] = {'token': token};
    }

    if (token != null && token.isNotEmpty) {
      if (kIsWeb) {
        options['auth'] = {'token': token};
      } else {
        options['extraHeaders'] = {'Authorization': 'Bearer $token'};
      }
    }

    try {
      _socket?.disconnect();
      _socket = io.io(url, options);

      _socket?.on('connect', (_) {
        debugPrint('Socket connected: ${_socket?.id}');
      });

      _socket?.on('disconnect', (_) {
        debugPrint('Socket disconnected');
      });

      _socket?.on('notification', (data) {
        debugPrint('Socket notification: $data');
        try {
          if (onNotification != null && data is Map) {
            onNotification!(Map<String, dynamic>.from(data));
          }
        } catch (e) {
          debugPrint('Notification callback error: $e');
        }
      });
    } catch (e) {
      debugPrint('Socket connect error: $e');
    }
  }

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }
}
