import 'dart:convert';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:midesk/bloc/call/bloc_call_event.dart';
import 'package:midesk/bloc/call/bloc_call_state.dart';
import 'package:midesk/libs/dart_sip/src/mifone_helper.dart';
import 'package:midesk/respository/firebase_push_token.dart';
import 'package:midesk/service/mifone_service.dart';
import 'package:midesk/utils/aes_cruypto.dart';
import 'package:midesk/utils/common.dart';
import 'package:midesk/utils/preference_utils.dart';

class CallBloc extends Bloc<CallBlocEvent, CallBlocState> {
  MiFoneHelper? helper;
  

  CallBloc({required this.helper}) : super(InitState()) {
    MifoneService.init();
    on<FetchConfigEvent>(registerConfig);
    on<FetchRegisterEvent>(checkStatusRegister);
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
  }

  getConfigSIP(String value, Emitter<CallBlocState> emit) async {
    String platformDevice = await Common().getPlatform();
    String parseData = DecryptionUtil.DecryptAES(value);
    Map<String, dynamic> decodedData = jsonDecode(parseData);
    String sipProxy = decodedData['pr'];
    String port = decodedData['wss'];
    String ext = decodedData['u'];
    String password = decodedData['p'];
    String domain = decodedData['d'];
    String platform = platformDevice;
    String appId = 'mitek.midesk.omi.build';
    String? token = PreferenceUtils.getString('key-tokenVOIP');
    String? deviceName = await Common().getDeviceName();

    print('\n=================================================\n');
    print("TOKEN:::   $token");
    print("DATA PARSE:::   $decodedData");
    MifoneService.instance.configSettings(sipProxy: sipProxy,
        port: port,
        ext: ext,
        password: password,
        domain: domain,
        deviceName: deviceName!,
        isPush: true,
        platform: platform,
        appId: appId,
        token: token!);
  }
}
