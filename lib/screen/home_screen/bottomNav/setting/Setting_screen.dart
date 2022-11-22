import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/utils/preference_utils.dart';

import '../../../../model/user/User.dart';
import '../../../../utils/app_string.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({Key? key}) : super(key: key);

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  var userMap = jsonDecode(PreferenceUtils.getString('profile')!);
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
    return Scaffold(
        appBar: AppBar(
            elevation: 0,
            centerTitle: true,
            title: const Text(AppString.textSetting,
                style: TextStyle(
                    color: Colors.black, fontWeight: FontWeight.bold)),
            backgroundColor: kAppBar),
        body: _buildBody(context));
  }

  Widget info({required String value1, required dynamic widget}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${value1}',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: widget,
            flex: 2,
          )
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    PreferenceUtils.init();
    var user = User.fromJson(userMap);
    var depart = user.departments.map((e) => Text(e.toString() + ",")).toList();
    print('object avata ');
    print(user.data_user.avatar.toString());
    var checkimg = user.data_user.avatar.isNotEmpty ? true : false;
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    checkimg
                        ? Padding(
                            padding: EdgeInsets.only(top: 8.0, bottom: 15.0),
                            child: CircleAvatar(
                              radius: 40.0,
                              backgroundImage:
                                  NetworkImage('${user.data_user.avatar}'),
                            ),
                          )
                        : const Padding(
                            padding: EdgeInsets.only(top: 8.0, bottom: 15.0),
                            child: CircleAvatar(
                              radius: 40.0,
                              backgroundImage: NetworkImage(
                                  'https://dev2022.midesk.vn/upload/images/userthumb/no_user_photo-v1.jpg'),
                            ),
                          ),
                    info(
                        value1: AppString.textName,
                        widget: Text(
                          user.data_user.fullname,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        )),
                    depart.isNotEmpty
                        ? info(
                            value1: AppString.textDepartment,
                            widget: Wrap(
                              children: [...depart],
                            ))
                        : info(
                            value1: AppString.textDepartment,
                            widget: Text('-')),
                    info(
                        value1: AppString.textAccountType,
                        widget: Text(user.data_user.level)),
                    info(
                        value1: AppString.textRoles,
                        widget: Text('${user.roles.nameRoles}')),
                    info(
                        value1: AppString.textExtension,
                        widget: Text(user.data_user.extension)),
                  ],
                ),
                const SizedBox(
                  height: 8.0,
                ),
                const Divider(
                  thickness: 1.5,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // text(data: 'Report'),
                    text(data: AppString.btnChangePassword),
                    text(data: AppString.btnAbout),
                  ],
                ),
              ],
            ),
          ),
          TextButton(
            child: const Text(
              AppString.btnLogout,
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: () {
              BlocProvider.of<AuthenticationBloc>(context).add(LoggedOut());
              PreferenceUtils.remove("profile");
            },
          ),
        ],
      ),
    );
  }

  Padding text({required String data}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Text(
        data.toString(),
        style: TextStyle(
            color: Color.fromARGB(255, 93, 153, 95),
            fontWeight: FontWeight.w600),
      ),
    );
  }
}
