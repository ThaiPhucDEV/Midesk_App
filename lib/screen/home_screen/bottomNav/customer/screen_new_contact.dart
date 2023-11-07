import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/contact_bloc/contact_new/contact_new_cubit.dart';
import 'package:midesk/bloc/contact_bloc/contact_new/contact_new_state.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/utils/app_string.dart';

import '../../../../accessories/size/size.dart';

class ScreenNewContact extends StatefulWidget {
  const ScreenNewContact({Key? key}) : super(key: key);

  @override
  State<ScreenNewContact> createState() => _ScreenNewContactState();
}

class _ScreenNewContactState extends State<ScreenNewContact> {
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
  late ContactNewCubit cubit;

  final _formkey = GlobalKey<FormState>();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    cubit = BlocProvider.of<ContactNewCubit>(context);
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
            title: Text(AppString.textNewcontact,
                style: TextStyle(
                    fontSize: textMedium, fontWeight: FontWeight.bold)),
            backgroundColor: kAppBar,
            actions: [
              IconButton(
                  onPressed: () {
                    if (_formkey.currentState!.validate()) {
                      DataContacts2 data = DataContacts2(
                          fullname: editName.text,
                          phone: editPhone.text,
                          email: editEmail.text,
                          address: editAddress.text);
                      cubit.createContactCubit(contact: data);
                    }
                  },
                  icon: SvgPicture.asset(AppString.sendIcon,
                      height: 20.0, width: 20.0, color: kWhiteColor))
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
          child: Image.asset('assets/images/kh1.png'),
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
    return BlocConsumer<ContactNewCubit, ContactNewState>(
      listener: (context, state) {
        if (state.status == StateNewContact.failure) {
          Navigator.pop(context);
          showDialog(
              context: context,
              builder: (context) {
                return CupertinoAlertDialog(
                    title: const Text('Duplicates!'),
                    content: Text(state.message),
                    actions: <Widget>[
                      TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: const Text('OK'))
                    ]);
              });
        }
        if (state.status == StateNewContact.submited) {
          Navigator.popUntil(context, (route) => route.isFirst);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text(AppString.textSuccessfully),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.green));
        }
        if (state.status == StateNewContact.loading) {
          showDialog(
              context: context,
              builder: (context) {
                return loadingWidget(title: 'Creating...');
              });
        }
      },
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          child: SingleChildScrollView(
            child: Form(
              key: _formkey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    _buildStyleTitle(AppString.textFullName),
                    const Text('*', style: TextStyle(color: kRedColor))
                  ]),
                  _buildTextFormField(
                    type: TextInputType.name,
                    controller: editName,
                  ),
                  Row(children: [
                    _buildStyleTitle(AppString.textPhone),
                    const Text('*', style: TextStyle(color: kRedColor))
                  ]),
                  _buildTextFormFieldPhone(
                      controller: editPhone, type: TextInputType.phone),
                  // _buildTextFormField(
                  //     controller: editPhone, type: TextInputType.phone),
                  _buildStyleTitle(AppString.textEmail),
                  _buildTextFormField(
                      type: TextInputType.text, controller: editEmail),
                  _buildStyleTitle(AppString.textAddress),
                  _buildTextFormNoCondition(controller: editAddress),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  _buildStyleTitle(String title) => Text(title,
      style: const TextStyle(fontWeight: FontWeight.bold, color: k9E9E9E));
  bool isValidEmail(String email) {
    String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
    RegExp regExp = RegExp(emailPattern);
    return regExp.hasMatch(email);
  }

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
              return 'Please enter value';
            } else if (value.length < 10 && type == TextInputType.phone) {
              return 'Phone must be more than 9 characters';
            }
            if (type == TextInputType.text &&
                isValidEmail(value) == false &&
                value.isNotEmpty) {
              return "Email format is wrong, Please check again !";
            }
          },
          onChanged: (_) {},
          decoration: InputDecoration(
              isDense: true,
              focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey[350]!)),
              enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey[350]!)))),
    );
  }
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
            return 'Please enter value';
          } else if (value.length < 10 || value.length > 15) {
            return 'Phone must be more than 10 characters and less than 15';
          }
          if (type == TextInputType.text &&
              !value.contains("@") &&
              value.isNotEmpty) {
            return "Email must contain @";
          }
        },
        onChanged: (_) {},
        decoration: InputDecoration(
            isDense: true,
            focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.grey[350]!)),
            enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.grey[350]!)))),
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
            focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.grey[350]!)),
            enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.grey[350]!)))),
  );
}
