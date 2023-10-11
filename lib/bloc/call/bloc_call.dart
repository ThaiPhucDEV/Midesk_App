import 'dart:convert';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:midesk/bloc/call/bloc_call_event.dart';
import 'package:midesk/bloc/call/bloc_call_state.dart';
import 'package:midesk/libs/dart_sip/src/mifone_helper.dart';
import 'package:midesk/respository/firebase_push_token.dart';
import 'package:midesk/service/call_service.dart';
import 'package:midesk/service/mifone_service.dart';
import 'package:midesk/utils/aes_cruypto.dart';
import 'package:midesk/utils/preference_utils.dart';

class CallBloc extends Bloc<CallBlocEvent, CallBlocState> {
  MiFoneHelper? helper;
  

  CallBloc({required this.helper}) : super(InitState()) {
    MifoneService.init();
    // MifoneSdkFlutter.instance.setEventListener((event) async {
    //   print("check state: ${event.state.toString()}");
    //   if (event.state.toString() == "CallStateEnum.CALL_INITIATION") {
    //     String remoteCall = MifoneSdkFlutter.instance.getRemoteIdentity();
    //     add(CallIncomingEvent(callModel: remoteCall));
    //   }
    // });
    on<FetchConfigEvent>(registerConfig);
    on<FetchRegisterEvent>(checkStatusRegister);
    on<CallOutgoingEvent>(makeOutGoingCall);
    on<CallIncomingEvent>(receivedIncomingCall);

  }

  void registerConfig(
      FetchConfigEvent event, Emitter<CallBlocState> emit) async {
    emit(FetchConfigLoading());
    try {
      await FirebaseTokenRepository().fetchUserConfig().then((value) => {
            print("[PRINT VALUE CONFIG]  $value"),
            if (value == null)
              {
                print("Can't connection with SIP"),
                emit(FetchConfigFailure(error: "Can't connection with SIP"))
              }
            else
              {
                getConfigSIP(value['data']['encrypted'], emit),
                PreferenceUtils.setString(
                    "key-sip", value['data']['encrypted']),
                emit(FetchConfigSuccess()),
              },
          });
    } catch (e) {
      print('Error:  ${e.toString()}');
      emit(FetchConfigFailure(error: e.toString()));
    }
  }

  void checkStatusRegister(
      FetchRegisterEvent event, Emitter<CallBlocState> emit) {
    emit(RegisterCallLoading());
    // MifoneSdkFlutter.instance
    //     .setRegistrationStateEventListener((eventRegister) {
    //   print('checkStatusRegister:  ${emit.toString()}');
    //   if (eventRegister.state.toString() ==
    //       'RegistrationStateEnum.REGISTERED') {
    //     add(FetchRegisterEvent(
    //       checkRegister: true,
    //     ));
    //     emit(RegisterCallLoaded(checkRegister: true));
    //   } else {
    //     add(FetchRegisterEvent(
    //       checkRegister: false,
    //     ));
    //     emit(RegisterCallLoaded(checkRegister: false));
    //   }
    // });
  }

  getConfigSIP(String value, Emitter<CallBlocState> emit) async {
    String platformDevice = await getPlatform();
    String parseData = DecryptionUtil.DecryptAES(value);
    Map<String, dynamic> decodedData = jsonDecode(parseData);
    String sipProxy = decodedData['pr'];
    String port = decodedData['wss'];
    String ext = decodedData['u'];
    String password = decodedData['p'];
    String domain = decodedData['d'];
    String platform = platformDevice;
    String appId = 'mitek.midesk.omi.build';
    String token = "null";
    String? deviceName = await _getDeviceName();
    print('\n=================================================\n');
    print("TOKEN:::   $token");
    print("DATA PARSE:::   $decodedData");
    MifoneService.instance.configSettings(sipProxy: sipProxy,
        port: port,
        ext: ext,
        password: password,
        domain: domain,
        deviceName: deviceName!,
        isPush: false,
        platform: platform,
        appId: appId,
        token: token);
  }

  Future<bool> configSettings(
      {required String ext,
      required String sipProxy,
      required String port,
      required String domain,
      required String password,
      required String deviceName,
      required bool isPush,
      required String platform,
      required String appId,
      required String token}) async {
    bool _pushHeader = false;
    try {
      final Map<String, String> _wsExtraHeaders = {
        'Origin': 'https://$sipProxy',
        'Host': '$sipProxy:$port'
      };
      UaSettings settings = UaSettings();
      settings.webSocketUrl = "wss://$sipProxy:$port/wss";
      settings.webSocketSettings.extraHeaders = _wsExtraHeaders;
      if (isPush != _pushHeader) {
        if (platform.contains('android')) {
          settings.registerParams.extraContactUriParams = <String, String>{
            'pn-provider': 'fcm',
            'pn-param': appId,
            'pn-prid': token
          };
        } else {
          settings.registerParams.extraContactUriParams = <String, String>{
            'pn-provider': 'apns',
            'pn-param': appId,
            'pn-prid': token
          };
        }
      }
      settings.dtmfMode = DtmfMode.RFC2833;
      settings.webSocketSettings.allowBadCertificate = true;
      settings.uri = "sip:$ext@$domain";
      settings.authorizationUser = ext;
      settings.password = password;
      settings.domain = domain;
      settings.displayName = ext;
      settings.userAgent = deviceName;
      helper!.start(settings);
      return Future.value(true);
    } catch (exception) {
      return Future.error(exception);
    }
  }

  void makeOutGoingCall(CallOutgoingEvent event, Emitter<CallBlocState> emit) {
    //MifoneSdkFlutter.instance.makeCall(event.callModel);
    emit(OutgoingCallState(event.callModel));
  }

  void receivedIncomingCall(
      CallIncomingEvent event, Emitter<CallBlocState> emit) async {
    // MifoneSdkFlutter.instance.setEventListener((events) {
    //   print("Nhận trạng thái ${events.toString()}");
    // });
    // String remoteCall = MifoneSdkFlutter.instance.getRemoteIdentity();
    //emit(IncomingCallState(remoteCall));
  }

  Future getPlatform() async {
    if (Platform.isAndroid) {
      print("Platform Android");
      return "Android";
    } else if (Platform.isIOS) {
      print("Platform IOS");
      return "IOS";
    }
  }

  Future<String?> _getDeviceName() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      var iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.name;
    } else if (Platform.isAndroid) {
      var androidDeviceInfo = await deviceInfo.androidInfo;
      return androidDeviceInfo.device;
    }
    return null;
  }
}
