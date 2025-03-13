import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:midesk/screen/login/screen_reset_password.dart';
import '../../lang/l10n/language_constant.dart';
import '../home_screen/bottomNav/ticket/export/export_main.dart';
import 'login_form.dart';

class ScreenSendOTP extends StatefulWidget {
  @override
  State<ScreenSendOTP> createState() => _ScreenSendOTPState();
}

class _ScreenSendOTPState extends State<ScreenSendOTP> {
  VersionKey? valueSelected;
  String? valueVersion;
  List<VersionKey> keyDatas = [VersionKey('Midesk Portal'), VersionKey('Midesk Omni'), VersionKey('Midesk Omni v3')];
  bool sending = false;

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      appBar: AppBar(
        title: Text("Verification"),
        elevation: 0,
      ),
      body: Container(
        margin: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
                padding: const EdgeInsets.symmetric(vertical: 30),
                child: Text("Vui lòng nhập email của bạn ở vào đây để bắt đầu quá trình khôi phục mật khẩu",
                    style: TextStyle(color: Colors.grey, fontSize: 16))),
            TextFormField(
                style: TextStyle(fontSize: 18),
                decoration: InputDecoration(
                    isDense: true,
                    // border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(width: 0.2, color: Colors.grey)),
                    label: Text("Nhập email", style: TextStyle(fontSize: 14)))),
            Container(
                margin: const EdgeInsets.only(top: 20.0, right: 0, left: 0),
                child: DropdownButtonHideUnderline(
                    child: DropdownButtonFormField2<VersionKey>(
                        // buttonPadding: EdgeInsets.zero,
                        // itemPadding: EdgeInsets.zero,
                        // offset: const Offset(0.0, -10),
                        decoration: InputDecoration(
                          labelText: translation(context).version,
                          contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 1),
                          isDense: true,
                        ),
                        // dropdownPadding: EdgeInsets.only(left: 10),
                        // dropdownDecoration: BoxDecoration(
                        //   borderRadius: BorderRadius.circular(10),
                        //   color: kF4F4F4,
                        // ),
                        // dropdownPadding: EdgeInsets.only(left: 10),
                        dropdownStyleData: DropdownStyleData(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        buttonStyleData: ButtonStyleData(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        iconStyleData: const IconStyleData(
                          icon: Padding(
                            padding: EdgeInsets.only(right: 0.0),
                            child: Icon(Icons.keyboard_arrow_down, color: kBlackColor),
                          ),
                        ),
                        hint: Text(
                          "${translation(context).choose} ${translation(context).version.toLowerCase()}",
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                        value: valueSelected,
                        // icon: const Padding(
                        //   padding: EdgeInsets.only(right: 0.0),
                        //   child: Icon(Icons.keyboard_arrow_down, color: kBlackColor),
                        // ),
                        items: keyDatas.map((VersionKey data) {
                          return DropdownMenuItem(
                            value: data,
                            child: Row(children: [Text(data.name)]),
                          );
                        }).toList(),
                        onChanged: (VersionKey? newValue) {
                          if (newValue != null) {
                            switch (newValue?.name) {
                              case "Midesk Portal":
                                valueVersion = 'midesk-omni-uat';
                              case "Midesk Omni":
                                valueVersion = 'midesk-omni';
                              case "Midesk Omni v3":
                                valueVersion = 'midesk-omni-v3';
                            }
                          }
                          print('data cyy $valueVersion');
                        }))),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 200,
                  child: OutlinedButton(
                    onPressed: () async {
                      setState(() {
                        sending = true;
                      });
                      await Future.delayed(Duration(seconds: 2), () {
                        setState(() {
                          sending = false;
                        });
                      });
                      if (mounted) {
                        Navigator.push(context, CupertinoPageRoute(
                          builder: (context) {
                            return const ScreenResetPassWord();
                          },
                        ));
                      }
                    },
                    style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all(kThemeApp),
                        shape: MaterialStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)))),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text("Continue", style: TextStyle(color: Colors.white)),
                        if (sending) Padding(padding: const EdgeInsets.only(left: 4.0), child: CupertinoActivityIndicator())
                      ],
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
