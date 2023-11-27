import 'dart:ffi';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/setting_bloc/cubit/setting_state.dart';
import 'package:midesk/lang/l10n/language_constant.dart';

import '../../../../../../bloc/setting_bloc/cubit/setting_cubit.dart';
import '../../../../../../libs/item_loading.dart';
import '../../../../../../utils/app_string.dart';
import 'build_textfield.dart';
import 'build_textfieldConfirm.dart';

class BodyChangePassword extends StatefulWidget {
  const BodyChangePassword({super.key});

  @override
  State<BodyChangePassword> createState() => _BodyChangePasswordState();
}

class _BodyChangePasswordState extends State<BodyChangePassword> {
  bool isHide = true;
  late SettingCubit cubit;
  @override
  void initState() {
    super.initState();
    cubit = context.read<SettingCubit>();
  }

  final formkey = GlobalKey<FormState>();
  TextEditingController oldPassCtroller = TextEditingController();
  TextEditingController newPassCtroller = TextEditingController();
  TextEditingController confirmPassCtroller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        child: BlocConsumer<SettingCubit, SettingState>(
          listener: (context, state) {
            if (state.status == StatusSetting.successUpdate) {
              showDialog(
                barrierDismissible: false,
                context: context,
                builder: (context) {
                  return Dialog(
                    shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(20))),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20.0),
                      child: buildDialogSuccess(context),
                    ),
                  );
                },
              );
            } else if (state.status == StatusSetting.updateFailed) {
              showDialog(
                barrierDismissible: false,
                context: context,
                builder: (context) {
                  return Dialog(
                    shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(20))),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20.0),
                      child: buildDialogFailed(context, state.messager),
                    ),
                  );
                },
              );
            }
          },
          builder: (context, state) {
            return Stack(children: [
              // Container(
              //   padding: const EdgeInsets.only(top: 30.0),
              //   child: Column(
              //     mainAxisSize: MainAxisSize.min,
              //     children: [
              //       Platform.isIOS
              //           ? const Icon(
              //               Icons.lock_reset,
              //               size: 60,
              //               color: Colors.green,
              //             )
              //           : SvgPicture.asset(
              //               'assets/icon/unlockuser.svg',
              //               width: 80,
              //               height: 80,
              //             ),
              //       const SizedBox(height: 12.0),
              //       const Text(
              //         'Change Password',
              //         style: TextStyle(
              //             color: Color.fromARGB(255, 82, 82, 82),
              //             fontSize: 18.0,
              //             fontWeight: FontWeight.bold),
              //       ),
              //       const Padding(
              //         padding: EdgeInsets.only(top: 12.0),
              //         child: Text('Enter your new password to reset the old'),
              //       ),
              //       const Text('password'),
              //       Padding(
              //         padding: const EdgeInsets.symmetric(
              //             vertical: 12.0, horizontal: 24),
              //         child: Form(
              //           key: formkey,
              //           child: Column(
              //             mainAxisSize: MainAxisSize.min,
              //             children: [
              //               BuildTextField(
              //                   title: 'Current Password',
              //                   controller: oldPassCtroller),
              //               BuildTextField(
              //                   title: 'New Password',
              //                   controller: newPassCtroller),
              //               BuildTextFieldConfirm(
              //                   title: 'Confirm Password',
              //                   controller: confirmPassCtroller,
              //                   controller2: newPassCtroller),
              //               // BuildTextField(
              //               //     title: 'Confirm Password',
              //               //     controller: confirmPassCtroller),
              //               Container(
              //                 margin: const EdgeInsets.only(top: 24.0),
              //                 width: 200,
              //                 height: 35,
              //                 child: ElevatedButton(
              //                     style: ButtonStyle(
              //                         backgroundColor:
              //                             MaterialStateProperty.all(kThemeApp),
              //                         shape: MaterialStateProperty.all<
              //                                 RoundedRectangleBorder>(
              //                             RoundedRectangleBorder(
              //                           borderRadius:
              //                               BorderRadius.circular(18.0),
              //                         ))),
              //                     onPressed: () async {
              //                       if (formkey.currentState!.validate()) {
              //                         // cubit.init();
              //                         await cubit.updatePassword(
              //                             oldPassCtroller.text,
              //                             newPassCtroller.text);
              //                       }
              //                     },
              //                     child: const Text('UPDATE PASSWORD')),
              //               )
              //             ],
              //           ),
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
              (state.status == StatusSetting.loading)
                  ? AbsorbPointer(
                      absorbing: true,
                      child: buildBody(
                          formkey: formkey,
                          oldPassCtroller: oldPassCtroller,
                          newPassCtroller: newPassCtroller,
                          confirmPassCtroller: confirmPassCtroller,
                          cubit: cubit),
                    )
                  : buildBody(
                      formkey: formkey,
                      oldPassCtroller: oldPassCtroller,
                      newPassCtroller: newPassCtroller,
                      confirmPassCtroller: confirmPassCtroller,
                      cubit: cubit),
              if (state.status == StatusSetting.loading)
                Container(
                    margin: const EdgeInsets.only(top: 180),
                    child: loadingWidget(title: AppString.textUpdating)),
            ]);
          },
        ),
      ),
    );
  }

  Column buildDialogSuccess(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/images/checksuccess.png'),
        const SizedBox(height: 12.0),
        Text(
          translation(context).congratulations,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(
          height: 20,
        ),
        Text(
          translation(context).updatedPass,
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                  onPressed: () {
                    Navigator.popUntil(
                      context,
                      (route) => route.isFirst,
                    );
                  },
                  child: Text(translation(context).submit)),
              TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    oldPassCtroller.clear();
                    newPassCtroller.clear();
                    confirmPassCtroller.clear();
                  },
                  child: Text(translation(context).cancel))
            ],
          ),
        )
      ],
    );
  }

  Column buildDialogFailed(BuildContext context, String mess) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/images/failed.png'),
        const SizedBox(height: 12.0),
        const Text(
          'Failed !',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Text(
            mess,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('OK')),
            ],
          ),
        )
      ],
    );
  }
}

class buildBody extends StatelessWidget {
  const buildBody({
    super.key,
    required this.formkey,
    required this.oldPassCtroller,
    required this.newPassCtroller,
    required this.confirmPassCtroller,
    required this.cubit,
  });

  final GlobalKey<FormState> formkey;
  final TextEditingController oldPassCtroller;
  final TextEditingController newPassCtroller;
  final TextEditingController confirmPassCtroller;
  final SettingCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 40.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/images/reset_password.png',
              color: kThemeApp, width: 100, height: 100),
          const SizedBox(height: 12.0),
          Text(
            translation(context).changePassword,
            style: const TextStyle(
                color: Colors.black,
                fontSize: 18.0,
                fontWeight: FontWeight.bold),
          ),
          Padding(
            padding: EdgeInsets.only(top: 12.0),
            child: Text(translation(context).welcomeChangePassword),
          ),
          Text(translation(context).passwords),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 24),
            child: Form(
              key: formkey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BuildTextField(
                      title: translation(context).currentPassword,
                      controller: oldPassCtroller),
                  BuildTextField(
                      title: translation(context).newPassword,
                      controller: newPassCtroller),
                  BuildTextFieldConfirm(
                      title: translation(context).confirmPassword,
                      controller: confirmPassCtroller,
                      controller2: newPassCtroller),
                  // BuildTextField(
                  //     title: 'Confirm Password',
                  //     controller: confirmPassCtroller),
                  Container(
                    margin: const EdgeInsets.only(top: 24.0),
                    width: 200,
                    height: 35,
                    child: ElevatedButton(
                        style: ButtonStyle(
                            backgroundColor:
                                MaterialStateProperty.all(kThemeApp),
                            shape: MaterialStateProperty.all<
                                RoundedRectangleBorder>(RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18.0),
                            ))),
                        onPressed: () async {
                          if (formkey.currentState!.validate()) {
                            // cubit.init();
                            await cubit.updatePassword(
                                oldPassCtroller.text, newPassCtroller.text);
                          }
                        },
                        child: Text(translation(context).submit)),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
