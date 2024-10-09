import 'package:flutter/material.dart';
import 'package:midesk/bloc/sip/cubit.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import 'package:permission_handler/permission_handler.dart';

class AppDialog {
  static void requestOverlay({
    required BuildContext context,
    void Function()? onOk,
    void Function()? onCancel,
    void Function()? onRequested,
  }) {
    final alertRequestLaunch = AlertDialog(
      surfaceTintColor: Colors.white,
      backgroundColor: Colors.white,
      content: Wrap(
        children: [
          Container(
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(200)),
              color: Colors.white,
            ),
            alignment: Alignment.center,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  translation(context).notification,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  translation(context).requestLaunchApp,
                  style: const TextStyle(
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        if(onCancel!=null) onCancel();
                        PreferenceUtils.setBool(
                            PrefKey.isAllowLaunchApp, false);
                      },
                      child: Text(
                        translation(context).cancel,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                    const SizedBox(width: 24),
                    TextButton(
                      onPressed: () async {
                        if(onOk != null) onOk();
                        SipCubit.instance.isBlockLife = true;
                        PermissionStatus status =
                            await Permission.systemAlertWindow.request();
                        PreferenceUtils.setBool(
                            PrefKey.isAllowLaunchApp, status.isGranted);
                        Future.delayed(const Duration(milliseconds: 500),(){
                          SipCubit.instance.isBlockLife = false;
                        });
                        if (status.isGranted) {
                          if(onRequested != null) onRequested();
                          Navigator.pop(context);
                        }
                      },
                      child: Text(
                        translation(context).gotIt,
                        style: const TextStyle(color: Colors.blue),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return alertRequestLaunch;
      },
    );
  }

  static void warningLaunchApp({
    required BuildContext context,
    required void Function() onOk,
    required void Function() onCancel,
  }) {
    final warningAutoLaunch = AlertDialog(
      alignment: Alignment.center,
      surfaceTintColor: Colors.white,
      backgroundColor: Colors.white,
      content: Container(
        height: 170,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(200)),
          color: Colors.white,
        ),
        alignment: Alignment.center,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: Text(
                translation(context).warning,
                style: const TextStyle(
                    color: Colors.orange,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const Padding(padding: EdgeInsets.only(top: 8)),
            Text(translation(context).warningLaunchApp),
            const Padding(padding: EdgeInsets.only(top: 18)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                InkWell(
                  onTap: () {
                    onCancel();
                    Navigator.pop(context);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius:
                            const BorderRadius.all(Radius.circular(12))),
                    padding:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                    child: Text(translation(context).cancel),
                  ),
                ),
                InkWell(
                  onTap: () {
                    PreferenceUtils.setBool(PrefKey.isAllowLaunchApp, false);
                    onOk();
                    Navigator.pop(context);
                  },
                  child: Container(
                    decoration: const BoxDecoration(
                      color: kMainColor,
                      borderRadius: BorderRadius.all(
                        Radius.circular(8),
                      ),
                    ),
                    padding:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                    child: Text(
                      translation(context).gotIt,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return warningAutoLaunch;
      },
    );
  }
}
