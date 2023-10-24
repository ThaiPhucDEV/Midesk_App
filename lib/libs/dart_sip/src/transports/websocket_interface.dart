// ignore_for_file: use_rethrow_when_possible, non_constant_identifier_names


import 'package:midesk/libs/dart_sip/src/mifone_helper.dart';

import '../grammar.dart';
import '../logger.dart';
import '../socket.dart';

import 'websocket_dart_impl.dart'
    if (dart.library.js) 'websocket_web_impl.dart';

class WebSocketInterface implements Socket {
  WebSocketInterface(String url,
      {required int messageDelay, WebSocketSettings? webSocketSettings})
      : _messageDelay = messageDelay {
    _url = url;
    dynamic parsed_url = Grammar.parse(url, 'absoluteURI');
    if (parsed_url == -1) {
      throw AssertionError('Invalid argument: $url');
    } else if (parsed_url.scheme != 'wss' && parsed_url.scheme != 'ws') {
      throw AssertionError('Invalid argument: $url');
    } else {
      String transport_scheme = webSocketSettings != null &&
              webSocketSettings.transport_scheme != null
          ? webSocketSettings.transport_scheme!.toLowerCase()
          : parsed_url.scheme;

      String port = parsed_url.port != null ? ':${parsed_url.port}' : '';
      _sip_uri = 'sip:${parsed_url.host}$port;transport=$transport_scheme';
      _via_transport = transport_scheme.toUpperCase();
    }
    _webSocketSettings = webSocketSettings ?? WebSocketSettings();
  }
  final int _messageDelay;

  String? _url;
  String? _sip_uri;
  late String _via_transport;
  final String _websocket_protocol = 'sip';
  WebSocketImpl? _ws;
  bool _closed = false;
  bool _connected = false;
  int? weight;
  int? status;
  late WebSocketSettings _webSocketSettings;

  @override
  void Function()? onconnect;
  @override
  void Function(WebSocketInterface socket, bool error, int? closeCode,
      String? reason)? ondisconnect;
  @override
  void Function(dynamic data)? ondata;
  @override
  String get via_transport => _via_transport;

  @override
  set via_transport(String value) {
    _via_transport = value.toUpperCase();
  }

  @override
  String? get sip_uri => _sip_uri;

  @override
  String? get url => _url;

  @override
  void connect() async {
    logger.d('connect()');

    if (_url == null) {
      throw AssertionError('Invalid argument: _url');
    }

    if (isConnected()) {
      return;
    } else if (isConnecting()) {
      return;
    }
    if (_ws != null) {
      disconnect();
    }
    try {
      _ws = WebSocketImpl(_url!, _messageDelay);

      _ws!.onOpen = () {
        _closed = false;
        _connected = true;
        _onOpen();
      };

      _ws!.onMessage = (dynamic data) {
        _onMessage(data);
      };

      _ws!.onClose = (int? closeCode, String? closeReason) {
        _connected = false;
        _onClose(true, closeCode, closeReason);
      };

      _ws!.connect(
          protocols: <String>[_websocket_protocol],
          webSocketSettings: _webSocketSettings);
    } catch (e, s) {
      logger.e(e.toString(), null, s);
      _connected = false;
    }
  }

  @override
  void disconnect() {
    if (_closed) return;
    // Don't wait for the WebSocket 'close' event, do it now.
    _closed = true;
    _connected = false;
    _onClose(true, 0, 'Client send disconnect');
    try {
      if (_ws != null) {
        _ws!.close();
      }
    } catch (error) {
      logger.e('close() | error closing the WebSocket: $error');
    }
  }

  @override
  bool send(dynamic message) {
    logger.d('send()');
    if (_closed) {
      throw 'transport closed';
    }
    try {
      _ws!.send(message);
      return true;
    } catch (error) {
      logger.e('send() | error sending message: $error');
      throw error;
    }
  }

  bool isConnected() {
    return _connected;
  }

  bool isConnecting() {
    return _ws != null && _ws!.isConnecting();
  }

  void _onOpen() {
    onconnect!();
  }

  void _onClose(bool wasClean, int? code, String? reason) {
    logger.d('WebSocket $_url closed');
    if (wasClean == false) {
      logger.d('WebSocket abrupt disconnection');
    }
    ondisconnect!(this, !wasClean, code, reason);
  }

  void _onMessage(dynamic data) {
    logger.d('Received WebSocket message');
    if (data != null) {
      if (data.toString().trim().length > 0) {
        ondata!(data);
      } else {
        logger.d('Received and ignored empty packet');
      }
    }
  }
}
