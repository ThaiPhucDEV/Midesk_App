import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/utils/preference_utils.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({Key? key}) : super(key: key);

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
    return Scaffold(
        appBar: AppBar(
          title: const Text('Settings',
              style:
                  TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          backgroundColor: '#69BC86'.ConvertHextoColor(),
        ),
        body: _buildBody(context));
  }

  Widget info({required String value1, required Text widget}) {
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: CircleAvatar(
                      radius: 40.0,
                      child: Image.asset('assets/images/user_4.png'),
                    ),
                  ),
                  info(
                      value1: 'Name',
                      widget: Text(
                        'Nguyễn Hưng',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      )),
                  info(value1: 'Role', widget: Text('Agent')),
                  info(value1: 'Department', widget: Text('RD')),
                  info(value1: 'Extension', widget: Text('101')),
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
                  text(data: 'Report'),
                  text(data: 'Change Password'),
                  text(data: 'About'),
                ],
              ),
            ],
          ),
        ),
        TextButton(
          child: Text(
            'Log Out',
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
    );

    //  BlocProvider.of<AuthenticationBloc>(context)
    //                       .add(LoggedOut());
    //                   PreferenceUtils.remove("profile");
  }

  Padding text({required String data}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Text(
        data.toString(),
        style: TextStyle(color: Colors.green[200], fontWeight: FontWeight.w600),
      ),
    );
  }
}
