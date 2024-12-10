// ignore_for_file: unnecessary_null_comparison, non_constant_identifier_names, constant_identifier_names
import 'dart:async';

import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:logger/logger.dart';

import 'config.dart';
import 'constants.dart' as MiFoneSIP_C;
import 'event_manager/event_manager.dart';
import 'event_manager/subscriber_events.dart';
import 'logger.dart';
import 'map_helper.dart';
import 'message.dart';
import 'rtc_session.dart';
import 'rtc_session/refer_subscriber.dart';
import 'sip_message.dart';
import 'stack_trace_nj.dart';
import 'subscriber.dart';
import 'transports/websocket_interface.dart';
import 'ua.dart';

class MiFoneHelper extends EventManager {
  MiFoneHelper({Logger? customLogger}) {
    if (customLogger != null) {
      logger = customLogger;
    }
  }

  UA? _ua;
  Settings _settings = Settings();
  UaSettings? _uaSettings;
  final Map<String?, Call> _calls = <String?, Call>{};

  RegistrationState _registerState =
      RegistrationState(state: RegistrationStateEnum.NONE);

  bool get registered {
    if (_ua != null) {
      return _ua!.isRegistered();
    }
    return false;
  }

  bool get connected {
    if (_ua != null) {
      return _ua!.isConnected();
    }
    return false;
  }

  bool get connecting {
    if (_ua != null && _ua!.transport != null) {
      return _ua!.transport!.isConnecting();
    }
    return false;
  }

  RegistrationState get registerState => _registerState;

  void stop() async {
    if (_ua != null) {
      _ua!.stop();
    } else {
      logger.w('ERROR: stop called but not started, call start first.');
    }
  }

  void register() {
    assert(_ua != null,
        'register called but not started, you must call start first.');
    _ua!.register();
  }

  void unregister([bool all = true]) {
    if (_ua != null) {
      assert(registered, 'ERROR: you must call register first.');
      _ua!.unregister(all: all);
    } else {
      logger.e('ERROR: unregister called, you must call start first.');
    }
  }

  Future<bool> call(String target,
      {bool voiceonly = false,
      MediaStream? mediaStream,
      List<String>? headers,
      Map<String, dynamic>? customOptions}) async {
    if (_ua != null && _ua!.isConnected()) {
      Map<String, dynamic> options = buildCallOptions(voiceonly);
      if (customOptions != null) {
        options = MapHelper.merge(options, customOptions);
      }
      if (mediaStream != null) {
        options['mediaStream'] = mediaStream;
        options['earlyMedia'] = true;
      }
      List<dynamic> extHeaders = options['extraHeaders'] as List<dynamic>;
      extHeaders.addAll(headers ?? <String>[]);
      _ua!.call(target, options);
      return true;
    } else {
      logger.e(
          'Not connected, you will need to register.', null, StackTraceNJ());
    }
    return false;
  }

  Call? findCall(String id) {
    return _calls[id];
  }

  RegistrationState getRegistrationState() {
    return _registerState;
  }

  Future<void> start(UaSettings uaSettings) async {
    if (_ua != null) {
      logger.w('UA instance already exist!, stopping UA and creating a one...');
      _ua!.stop();
    }

    _uaSettings = uaSettings;

    _settings = Settings();
    WebSocketInterface socket = WebSocketInterface(uaSettings.webSocketUrl,
        messageDelay: _settings.sip_message_delay,
        webSocketSettings: uaSettings.webSocketSettings);
    _settings.sockets = <WebSocketInterface>[socket];
    _settings.uri = uaSettings.uri;
    _settings.sip_message_delay = uaSettings.sip_message_delay;
    _settings.realm = uaSettings.realm;
    _settings.password = uaSettings.password;
    _settings.ha1 = uaSettings.ha1;
    _settings.display_name = uaSettings.displayName;
    _settings.authorization_user = uaSettings.authorizationUser;
    _settings.user_agent = uaSettings.userAgent ?? MiFoneSIP_C.USER_AGENT;
    _settings.register = uaSettings.register;
    _settings.register_expires = uaSettings.register_expires;
    _settings.register_extra_headers = uaSettings.registerParams.extraHeaders;
    _settings.register_extra_contact_uri_params =
        uaSettings.registerParams.extraContactUriParams;
    _settings.dtmf_mode = uaSettings.dtmfMode;
    _settings.session_timers = uaSettings.sessionTimers;
    _settings.ice_gathering_timeout = uaSettings.iceGatheringTimeout;
    _settings.domain = uaSettings.domain;
    _settings.via_host = uaSettings.domain;

    try {
      _ua = UA(_settings);
      _ua!.on(EventSocketConnecting(), (EventSocketConnecting event) {
        logger.d('connecting => $event');
        _notifyTransportStateListeners(
            TransportState(TransportStateEnum.CONNECTING));
      });

      _ua!.on(EventSocketConnected(), (EventSocketConnected event) {
        logger.d('connected => $event');
        _notifyTransportStateListeners(
            TransportState(TransportStateEnum.CONNECTED));
      });

      _ua!.on(EventSocketDisconnected(), (EventSocketDisconnected event) {
        logger.d('disconnected => ${event.cause}');
        _notifyTransportStateListeners(TransportState(
            TransportStateEnum.DISCONNECTED,
            cause: event.cause));
      });

      _ua!.on(EventRegistered(), (EventRegistered event) {
        logger.d('registered => ${event.cause}');
        _registerState = RegistrationState(
            state: RegistrationStateEnum.REGISTERED, cause: event.cause);
        _notifyRegistrationStateListeners(_registerState);
      });

      _ua!.on(EventUnregister(), (EventUnregister event) {
        logger.d('unregistered => ${event.cause}');
        _registerState = RegistrationState(
            state: RegistrationStateEnum.UNREGISTERED, cause: event.cause);
        _notifyRegistrationStateListeners(_registerState);
      });

      _ua!.on(EventRegistrationFailed(), (EventRegistrationFailed event) {
        logger.d('registrationFailed => ${event.cause}');
        _registerState = RegistrationState(
            state: RegistrationStateEnum.REGISTRATION_FAILED,
            cause: event.cause);
        _notifyRegistrationStateListeners(_registerState);
      });

      _ua!.on(EventNewRTCSession(), (EventNewRTCSession event) {
        logger.d('newRTCSession => $event');
        RTCSession session = event.session!;
        if (session.direction == 'incoming') {
          // Set event handlers.
          session.addAllEventHandlers(
              buildCallOptions()['eventHandlers'] as EventManager);
        }
        _calls[event.id] =
            Call(event.id, session, CallStateEnum.CALL_INITIATION);
        _notifyCallStateListeners(
            event, CallState(CallStateEnum.CALL_INITIATION));
      });

      _ua!.on(EventNewMessage(), (EventNewMessage event) {
        logger.d('newMessage => $event');
        //Only notify incoming message to listener
        if (event.message!.direction == 'incoming') {
          MiFoneMessageRequest message = MiFoneMessageRequest(
              event.message, event.originator, event.request);
          _notifyNewMessageListeners(message);
        }
      });

      _ua!.start();
    } catch (event, s) {
      logger.e(event.toString(), null, s);
    }
  }

  Map<String, dynamic> buildCallOptions([bool voiceonly = false]) =>
      _options(voiceonly);

  Map<String, dynamic> _options([bool voiceonly = false]) {
    // Register callbacks to desired call events
    EventManager handlers = EventManager();
    handlers.on(EventCallConnecting(), (EventCallConnecting event) {
      logger.d('call connecting');
      _notifyCallStateListeners(event, CallState(CallStateEnum.CONNECTING));
    });
    handlers.on(EventCallProgress(), (EventCallProgress event) {
      logger.d('call is in progress');
      _notifyCallStateListeners(event,
          CallState(CallStateEnum.PROGRESS, originator: event.originator));
    });
    handlers.on(EventCallFailed(), (EventCallFailed event) {
      logger.d('call failed with cause: ${event.cause}');
      _notifyCallStateListeners(
          event,
          CallState(CallStateEnum.FAILED,
              originator: event.originator, cause: event.cause));
      _calls.remove(event.id);
    });
    handlers.on(EventCallEnded(), (EventCallEnded event) {
      logger.d('call ended with cause: ${event.cause}');
      _notifyCallStateListeners(
          event,
          CallState(CallStateEnum.ENDED,
              originator: event.originator, cause: event.cause));
      _calls.remove(event.id);
    });
    handlers.on(EventCallAccepted(), (EventCallAccepted event) {
      logger.d('call accepted');
      _notifyCallStateListeners(event, CallState(CallStateEnum.ACCEPTED));
    });
    handlers.on(EventCallConfirmed(), (EventCallConfirmed event) {
      logger.d('call confirmed');
      _notifyCallStateListeners(event, CallState(CallStateEnum.CONFIRMED));
    });
    handlers.on(EventCallHold(), (EventCallHold event) {
      logger.d('call hold');
      _notifyCallStateListeners(
          event, CallState(CallStateEnum.HOLD, originator: event.originator));
    });
    handlers.on(EventCallUnhold(), (EventCallUnhold event) {
      logger.d('call unhold');
      _notifyCallStateListeners(
          event, CallState(CallStateEnum.UNHOLD, originator: event.originator));
    });
    handlers.on(EventCallMuted(), (EventCallMuted event) {
      logger.d('call muted');
      _notifyCallStateListeners(
          event,
          CallState(CallStateEnum.MUTED,
              audio: event.audio, video: event.video));
    });
    handlers.on(EventCallUnmuted(), (EventCallUnmuted event) {
      logger.d('call unmuted');
      _notifyCallStateListeners(
          event,
          CallState(CallStateEnum.UNMUTED,
              audio: event.audio, video: event.video));
    });
    handlers.on(EventStream(), (EventStream event) async {
      // Waiting for callscreen ready.
      Timer(const Duration(milliseconds: 100), () {
        _notifyCallStateListeners(
            event,
            CallState(CallStateEnum.STREAM,
                stream: event.stream, originator: event.originator));
      });
    });
    handlers.on(EventCallRefer(), (EventCallRefer refer) async {
      logger.d('Refer received, Transfer current call to => ${refer.aor}');
      _notifyCallStateListeners(
          refer, CallState(CallStateEnum.REFER, refer: refer));
      //Always accept.
      refer.accept((RTCSession session) {
        logger.d('session initialized.');
      }, buildCallOptions(true));
    });

    Map<String, dynamic> defaultOptions = <String, dynamic>{
      'eventHandlers': handlers,
      'extraHeaders': <dynamic>[],
      'pcConfig': <String, dynamic>{
        'sdpSemantics': 'unified-plan',
        'iceServers': _uaSettings?.iceServers
      },
      'mediaConstraints': <String, dynamic>{
        'audio': true,
        'earlyMedia': true,
        'video': voiceonly
            ? false
            : <String, dynamic>{
                'mandatory': <String, dynamic>{
                  'minWidth': '640',
                  'minHeight': '480',
                  'minFrameRate': '30',
                },
                'facingMode': 'user',
                'optional': <dynamic>[],
              },
      },
      'rtcOfferConstraints': <String, dynamic>{
        'mandatory': <String, dynamic>{
          'OfferToReceiveAudio': true,
          'OfferToReceiveVideo': !voiceonly,
        },
        'optional': <dynamic>[],
      },
      'rtcAnswerConstraints': <String, dynamic>{
        'mandatory': <String, dynamic>{
          'OfferToReceiveAudio': true,
          'OfferToReceiveVideo': !voiceonly,
        },
        'optional': <dynamic>[],
      },
      'rtcConstraints': <String, dynamic>{
        'mandatory': <dynamic, dynamic>{},
        'optional': <Map<String, dynamic>>[
          <String, dynamic>{'DtlsSrtpKeyAgreement': true, 'ipv6': false},
        ],
      },
      'sessionTimersExpires': 3600
    };
    return defaultOptions;
  }

  Message sendMessage(String target, String body,
      [Map<String, dynamic>? options, Map<String, dynamic>? params]) {
    return _ua!.sendMessage(target, body, options, params);
  }

  void subscribe(String target, String event, String contentType) {
    Subscriber s = _ua!.subscribe(target, event, contentType);

    s.on(EventNotify(), (EventNotify event) {
      _notifyNotifyListeners(event);
    });

    s.subscribe();
  }

  void terminateSessions(Map<String, dynamic> options) {
    _ua!.terminateSessions(options);
  }

  final Set<MiFoneHelperListener> _sipMiFoneHelperListeners =
      <MiFoneHelperListener>{};

  // final Set<MiFoneListenerCallState> _sipMiFoneListenerCallState =
  //     <MiFoneListenerCallState>{};

  void addMiFoneHelperListener(MiFoneHelperListener listener) {
    _sipMiFoneHelperListeners.add(listener);
  }

  void removeMiFoneHelperListener(MiFoneHelperListener listener) {
    _sipMiFoneHelperListeners.remove(listener);
  }

  // void addMiFoneListenerCallState(MiFoneListenerCallState listener) {
  //   _sipMiFoneListenerCallState.add(listener);
  // }

  // void removeMiFoneListenerCallState(MiFoneListenerCallState listener) {
  //   _sipMiFoneListenerCallState.remove(listener);
  // }

  void _notifyTransportStateListeners(TransportState state) {
    // Copy to prevent concurrent modification exception
    List<MiFoneHelperListener> listeners = _sipMiFoneHelperListeners.toList();
    for (MiFoneHelperListener listener in listeners) {
      listener.transportStateChanged(state);
    }
  }

  void _notifyRegistrationStateListeners(RegistrationState state) {
    // Copy to prevent concurrent modification exception
    List<MiFoneHelperListener> listeners = _sipMiFoneHelperListeners.toList();
    for (MiFoneHelperListener listener in listeners) {
      listener.registrationStateChanged(state);
    }

    // List<MiFoneListenerCallState> isteners = _sipMiFoneListenerCallState.toList();
    // for (MiFoneListenerCallState listener in isteners) {
    //   listener.registrationStateChanged(state);
    // }
  }

  void _notifyCallStateListeners(CallEvent event, CallState state) {
    Call? call = _calls[event.id];
    if (call == null) {
      logger.e('Call ${event.id} not found!');
      return;
    }
    call.state = state.state;
    // Copy to prevent concurrent modification exception
    List<MiFoneHelperListener> listeners = _sipMiFoneHelperListeners.toList();
    for (MiFoneHelperListener listener in listeners) {
      listener.callStateChanged(call, state);
    }

    // List<MiFoneListenerCallState> isteners = _sipMiFoneListenerCallState.toList();
    // for (MiFoneListenerCallState listener in isteners) {
    //   listener.callStateChanged(call, state);
    // }
  }

  void _notifyNewMessageListeners(MiFoneMessageRequest msg) {
    // Copy to prevent concurrent modification exception
    List<MiFoneHelperListener> listeners = _sipMiFoneHelperListeners.toList();
    for (MiFoneHelperListener listener in listeners) {
      listener.onNewMessage(msg);
    }
  }

  void _notifyNotifyListeners(EventNotify event) {
    // Copy to prevent concurrent modification exception
    List<MiFoneHelperListener> listeners = _sipMiFoneHelperListeners.toList();
    for (MiFoneHelperListener listener in listeners) {
      listener.onNewNotify(Notify(request: event.request));
    }
  }
}

enum CallStateEnum {
  NONE,
  STREAM,
  UNMUTED,
  MUTED,
  CONNECTING,
  PROGRESS,
  FAILED,
  ENDED,
  ACCEPTED,
  CONFIRMED,
  REFER,
  HOLD,
  UNHOLD,
  CALL_INITIATION
}

class Call {
  Call(this._id, this._session, this.state);
  final String? _id;
  CallStateEnum state;

  @override
  String toString() {
    return 'Call{_id: $_id, state: $state, _session: $_session}';
  }

  final RTCSession _session;

  String? get id => _id;
  RTCPeerConnection? get peerConnection => _session.connection;
  RTCSession get session => _session;

  void answer(Map<String, dynamic> options, {MediaStream? mediaStream = null}) {
    assert(_session != null, 'ERROR(answer): rtc session is invalid!');
    if (mediaStream != null) {
      options['mediaStream'] = mediaStream;
    }
    _session.answer(options);
  }

  void refer(String target) {
    assert(_session != null, 'ERROR(refer): rtc session is invalid!');
    ReferSubscriber refer = _session.refer(target)!;
    refer.on(EventReferTrying(), (EventReferTrying data) {});
    refer.on(EventReferProgress(), (EventReferProgress data) {});
    refer.on(EventReferAccepted(), (EventReferAccepted data) {
      _session.terminate();
    });
    refer.on(EventReferFailed(), (EventReferFailed data) {});
  }

  void hangup([Map<String, dynamic>? options]) {
    assert(_session != null, 'ERROR(hangup): rtc session is invalid!');
    _session.terminate(options);
  }

  void hold() {
    assert(_session != null, 'ERROR(hold): rtc session is invalid!');
    _session.hold();
  }

  void unhold() {
    assert(_session != null, 'ERROR(unhold): rtc session is invalid!');
    _session.unhold();
  }

  void mute([bool audio = true, bool video = true]) {
    assert(_session != null, 'ERROR(mute): rtc session is invalid!');
    _session.mute(audio, video);
  }

  void unmute([bool audio = true, bool video = true]) {
    assert(_session != null, 'ERROR(unmute): rtc session is invalid!');
    _session.unmute(audio, video);
  }

  void renegotiate(Map<String, dynamic> options) {
    assert(_session != null, 'ERROR(renegotiate): rtc session is invalid!');
    _session.renegotiate(options);
  }

  void sendDTMF(String tones, [Map<String, dynamic>? options]) {
    assert(_session != null, 'ERROR(sendDTMF): rtc session is invalid!');
    _session.sendDTMF(tones, options);
  }

  void sendInfo(String contentType, String body, Map<String, dynamic> options) {
    assert(_session != null, 'ERROR(sendInfo): rtc session is invalid');
    _session.sendInfo(contentType, body, options);
  }

  void sendMessage(String body, [Map<String, dynamic>? options]) {
    assert(_session != null, 'ERROR(sendMessage): rtc session is invalid');

    options?.putIfAbsent('body', () => body);

    _session.sendRequest(MiFoneSIP_C.SipMethod.MESSAGE,
        options ?? <String, dynamic>{'body': body});
  }

  String? get remote_display_name {
    assert(_session != null,
        'ERROR(get remote_identity): rtc session is invalid!');
    if (_session.remote_identity != null &&
        _session.remote_identity!.display_name != null) {
      return _session.remote_identity!.display_name;
    }
    return '';
  }

  String? get remote_identity {
    assert(_session != null,
        'ERROR(get remote_identity): rtc session is invalid!');
    if (_session.remote_identity != null &&
        _session.remote_identity!.uri != null &&
        _session.remote_identity!.uri!.user != null) {
      return _session.remote_identity!.uri!.user;
    }
    return '';
  }

  String? get local_identity {
    assert(
        _session != null, 'ERROR(get local_identity): rtc session is invalid!');
    if (_session.local_identity != null &&
        _session.local_identity!.uri != null &&
        _session.local_identity!.uri!.user != null) {
      return _session.local_identity!.uri!.user;
    }
    return '';
  }

  String get direction {
    assert(_session != null, 'ERROR(get direction): rtc session is invalid!');
    if (_session.direction != null) {
      return _session.direction!.toUpperCase();
    }
    return '';
  }

  String get callId {
    assert(_session != null, 'ERROR(get direction): rtc session is invalid!');
    if (_session.id != null) {
      return _session.id.toString();
    }
    return '';
  }

  bool get remote_has_audio => _peerHasMediaLine('audio');

  bool get remote_has_video => _peerHasMediaLine('video');

  bool _peerHasMediaLine(String media) {
    assert(
        _session != null, 'ERROR(_peerHasMediaLine): rtc session is invalid!');
    if (_session.request == null) {
      return false;
    }

    bool peerHasMediaLine = false;
    Map<String, dynamic> sdp = _session.request.parseSDP();
    // Make sure sdp['media'] is an array, not the case if there is only one media.
    if (sdp['media'] is! List) {
      sdp['media'] = <dynamic>[sdp['media']];
    }
    // Go through all medias in SDP to find offered capabilities to answer with.
    for (Map<String, dynamic> m in sdp['media']) {
      if (media == 'audio' && m['type'] == 'audio') {
        peerHasMediaLine = true;
      }
      if (media == 'video' && m['type'] == 'video') {
        peerHasMediaLine = true;
      }
    }
    return peerHasMediaLine;
  }

  Future<List<StatsReport>>? getStats([MediaStreamTrack? track]) {
    return peerConnection?.getStats(track);
  }
}

class CallState {
  CallState(this.state,
      {this.originator,
      this.audio,
      this.video,
      this.stream,
      this.cause,
      this.refer});
  CallStateEnum state;
  ErrorCause? cause;
  String? originator;
  bool? audio;
  bool? video;
  MediaStream? stream;
  EventCallRefer? refer;
}

enum RegistrationStateEnum {
  NONE,
  REGISTRATION_FAILED,
  REGISTERED,
  UNREGISTERED,
}

class RegistrationState {
  RegistrationState({this.state, this.cause});
  RegistrationStateEnum? state;
  ErrorCause? cause;
}

enum TransportStateEnum {
  NONE,
  CONNECTING,
  CONNECTED,
  DISCONNECTED,
}

class TransportState {
  TransportState(this.state, {this.cause});
  TransportStateEnum state;
  ErrorCause? cause;
}

class MiFoneMessageRequest {
  MiFoneMessageRequest(this.message, this.originator, this.request);
  dynamic request;
  String? originator;
  Message? message;
}

/// observer
abstract class MiFoneHelperListener {
  void transportStateChanged(TransportState state);
  void registrationStateChanged(RegistrationState state);
  void callStateChanged(Call call, CallState state);
  void onNewMessage(MiFoneMessageRequest msg);
  void onNewNotify(Notify ntf);
}

class Notify {
  Notify({this.request});
  IncomingRequest? request;
}

class RegisterParams {
  Map<String, dynamic> extraHeaders = {};
  Map<String, dynamic> extraContactUriParams = <String, dynamic>{};
}

class WebSocketSettings {
  Map<String, dynamic> extraHeaders = {};

  String? userAgent;

  bool allowBadCertificate = false;

  String? transport_scheme;
}

enum DtmfMode { INFO, RFC2833, RFC8599 }

class UaSettings {
  late String webSocketUrl;
  WebSocketSettings webSocketSettings = WebSocketSettings();
  bool? register;
  int? register_expires;
  RegisterParams registerParams = RegisterParams();
  String? userAgent;
  String? uri;
  String? realm;
  String? authorizationUser;
  String? password;
  String? ha1;
  String? displayName;
  String? domain;
  DtmfMode dtmfMode = DtmfMode.INFO;
  bool sessionTimers = true;
  int iceGatheringTimeout = 500;
  int sip_message_delay = 0;
  List<Map<String, String>> iceServers = <Map<String, String>>[
    <String, String>{'url': 'stun:stun.l.google.com:19302'},
  ];
}
