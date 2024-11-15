import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_ticket_screen.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/bloc/contact_bloc/contact_new/contact_new_cubit.dart';
import 'package:midesk/bloc/contact_bloc/contact_new/contact_new_state.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/service/status_network/network_service.dart';
import 'package:midesk/main.dart' as App;
import 'package:midesk/utils/app_string.dart';
import 'package:midesk/utils/funtion_common.dart';
import '../../../../utils/components/item_loading.dart';
import '../../../../utils/accessories/size/size.dart';
import '../../../../utils/translateError.dart';
import '../../../../utils/validator/custom_validator.dart';

class EditContact {
  TextEditingController editName = TextEditingController();
  TextEditingController editCompany = TextEditingController();
  TextEditingController editPosition = TextEditingController();
  TextEditingController editPhone = TextEditingController();
  TextEditingController editEmail = TextEditingController();
  TextEditingController editFacebook = TextEditingController();
  TextEditingController editZalo = TextEditingController();
  TextEditingController editAddress = TextEditingController();
  TextEditingController editRelationship = TextEditingController();
  TextEditingController editGroup = TextEditingController();
  TextEditingController editTag = TextEditingController();
  TextEditingController editOwner = TextEditingController();

  void dispose() {
    List<TextEditingController> list = [
      editName,
      editCompany,
      editPosition,
      editEmail,
      editPhone,
      editFacebook,
      editZalo,
      editAddress,
      editRelationship,
      editGroup,
      editTag,
      editOwner
    ];
    for (var e in list) {
      e.dispose();
    }
  }
}

class ScreenNewContact extends StatefulWidget {
  const ScreenNewContact({Key? key}) : super(key: key);

  @override
  State<ScreenNewContact> createState() => _ScreenNewContactState();
}

class _ScreenNewContactState extends State<ScreenNewContact> {
  late ContactNewCubit cubit;
  EditContact controller = EditContact();

  final _formkey = GlobalKey<FormState>();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    cubit = BlocProvider.of<ContactNewCubit>(context);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
            elevation: 0,
            leading: IconButton(
                icon: const Icon(
                  Icons.keyboard_backspace_rounded,
                ),
                onPressed: () => Navigator.of(context).pop()),
            centerTitle: true,
            title: Text(translation(context).newContact, style: TextStyle(fontSize: textMedium, fontWeight: FontWeight.bold)),
            actions: [
              IconButton(
                  onPressed: () {
                    if (App.MyApp.network == NetworkStatus.connect) {
                      if (_formkey.currentState!.validate()) {
                        DataContacts2 data = DataContacts2(
                            fullname: controller.editName.text,
                            phone: controller.editPhone.text,
                            email: controller.editEmail.text,
                            address: controller.editAddress.text);
                        cubit.createContactCubit(contact: data);
                      }
                    } else {
                      FunctionCommon().dialogHandleByStatusCode('noInternet', 'noInternet', () => Navigator.pop(context));
                    }
                  },
                  icon: SvgPicture.asset(AppString.sendIcon, height: 20.0, width: 20.0, color: kWhiteColor))
            ]),
        body: ListView(
          padding: EdgeInsets.zero,
          children: [_buildAvatar(context), _buildContent(context)],
        ));
  }

  _buildAvatar(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      width: 100.0,
      height: 100.0,
      margin: const EdgeInsets.only(top: 50.0, bottom: 20.0),
      child: Stack(children: [
        ClipOval(
          child: Image.asset('assets/images/userunknow.png'),
          // maxRadius: 70.0,
        ),
        // Positioned(
        //   top: 65.0,
        //   left: 60.0,
        //   child: Container(
        //     width: 35.0,
        //     height: 35.0,
        //     decoration: BoxDecoration(
        //         color: Color.fromARGB(255, 223, 219, 219),
        //         borderRadius: BorderRadius.all(Radius.circular(15.0))),
        //     child: IconButton(
        //       icon: Icon(Icons.camera_alt_rounded, size: 20),
        //       onPressed: () {
        //         ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        //           content: Text('Upload image!'),
        //           behavior: SnackBarBehavior.floating,
        //         ));
        //       },
        //     ),
        //   ),
        // )
      ]),
    );
  }

  _buildContent(BuildContext context) {
    return BlocConsumer<ContactNewCubit, ContactNewState>(listener: (context, state) {
      if (state.status == StateNewContact.failure || state.status == StateNewContact.appException) {
        Navigator.pop(context);
        showDialog(
            context: context,
            builder: (context) {
              return CupertinoAlertDialog(
                  title: Text(FunctionCommon.getAlert(state.message)),
                  content: Text(TranslateError.changeLanguageError(state.message)),
                  actions: <Widget>[
                    TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: const Text('OK'))
                  ]);
            });
      } else if (state.status == StateNewContact.submited) {
        Navigator.popUntil(context, (route) => route.isFirst);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            padding: const EdgeInsets.all(12.0),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
            content: Text(translation(context).success),
            behavior: SnackBarBehavior.floating,
            backgroundColor: kThemeApp));
      } else if (state.status == StateNewContact.loading) {
        showDialog(
            context: context,
            builder: (context) {
              return LoadingWidget(title: translation(context).create);
            });
      } else if (state.status == StateNewContact.noInternet) {
        // Navigator.pop(context);
        FunctionCommon().dialogHandleByStatusCode(state.message, state.message, () {
          Navigator.pop(context);
        });
      }
      if (state.message == 'TimeOutException') {
        Navigator.pop(context);
      }
    }, builder: (context, state) {
      if (state.status == StateNewContact.success) {
        return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            child: SingleChildScrollView(
                child: Form(
                    key: _formkey,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [_buildStyleTitle(translation(context).fullname), const Text('*', style: TextStyle(color: kRedColor))]),
                      _buildTextFormField(
                        type: TextInputType.name,
                        controller: controller.editName,
                      ),
                      Row(children: [_buildStyleTitle(translation(context).phone), const Text('*', style: TextStyle(color: kRedColor))]),
                      _buildTextFormFieldPhone(controller: controller.editPhone, type: TextInputType.phone),
                      // _buildTextFormField(
                      //     controller: editPhone, type: TextInputType.phone),
                      _buildStyleTitle(AppString.textEmail),
                      _buildTextFormField(type: TextInputType.text, controller: controller.editEmail),
                      _buildStyleTitle(translation(context).address),
                      _buildTextFormNoCondition(controller: controller.editAddress)
                    ]))));
      }
      return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          child: SingleChildScrollView(
              child: Form(
                  key: _formkey,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [_buildStyleTitle(translation(context).fullname), const Text('*', style: TextStyle(color: kRedColor))]),
                    _buildTextFormField(
                      type: TextInputType.name,
                      controller: controller.editName,
                    ),
                    Row(children: [_buildStyleTitle(translation(context).phone), const Text('*', style: TextStyle(color: kRedColor))]),
                    _buildTextFormFieldPhone(controller: controller.editPhone, type: TextInputType.phone),
                    // _buildTextFormField(
                    //     controller: editPhone, type: TextInputType.phone),
                    _buildStyleTitle(AppString.textEmail),
                    _buildTextFormField(type: TextInputType.text, controller: controller.editEmail),
                    _buildStyleTitle(translation(context).address),
                    _buildTextFormNoCondition(controller: controller.editAddress)
                  ]))));
    });
  }

  _buildStyleTitle(String title) => Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: k9E9E9E));

  _buildTextFormField({required controller, required TextInputType type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
          keyboardType: type,
          textInputAction: TextInputAction.next,
          controller: controller,
          style: const TextStyle(fontWeight: FontWeight.bold),
          validator: (value) {
            if (value == null || value.isEmpty && type == TextInputType.name) {
              return translation(context).alertEmpty;
            } else if (value.length < 10 && type == TextInputType.phone) {
              return translation(context).alertlengthPhone;
            }
            if (type == TextInputType.text && MyValidator.isValidEmail(value) == false && value.isNotEmpty) {
              return translation(context).alertEmailFormat;
            }
          },
          onChanged: (_) {},
          decoration: InputDecoration(
              isDense: true,
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey[350]!)),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey[350]!)))),
    );
  }

  final _numberOnlyRegex = RegExp(r'^[0-9]+$');

  bool containsNonNumeric(String text) {
    return !_numberOnlyRegex.hasMatch(text);
  }

  _buildTextFormFieldPhone({required controller, required TextInputType type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
          ],
          textInputAction: TextInputAction.next,
          controller: controller,
          style: const TextStyle(fontWeight: FontWeight.bold),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return translation(context).alertEmpty;
            } else if (value.length < 10 || value.length > 15) {
              return translation(context).alertlengthPhone;
            }
            bool hasNonNumeric = containsNonNumeric(value);
            if (hasNonNumeric == true) {
              return translation(context).alertContainCharacter;
            }
            if (type == TextInputType.text && !value.contains("@") && value.isNotEmpty) {
              return translation(context).alertEmailContain;
            }
          },
          onChanged: (_) {},
          decoration: InputDecoration(
              isDense: true,
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey[350]!)),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey[350]!)))),
    );
  }

  _buildTextFormNoCondition({required controller}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
          textInputAction: TextInputAction.next,
          controller: controller,
          style: const TextStyle(fontWeight: FontWeight.bold),
          onChanged: (_) {},
          decoration: InputDecoration(
              isDense: true,
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey[350]!)),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey[350]!)))),
    );
  }
}
