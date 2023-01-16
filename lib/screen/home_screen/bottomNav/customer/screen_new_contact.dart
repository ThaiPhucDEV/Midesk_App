import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticketNew_bloc/ticket_new_cubit.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/utils/app_string.dart';

import '../../../../bloc/contact_bloc/cubit/contact_cubit.dart';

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
  late ContactsCubit cubit;
  var list = [
    'Name',
    'Company',
    'Position',
    'Phone',
    'Email',
    'Facebook',
    'Zalo',
    'Address',
    'Relationship',
    'Group',
    'Tag',
    'Owner',
  ];
  final _formkey = GlobalKey<FormState>();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    cubit = BlocProvider.of<ContactsCubit>(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: Column(children: [
        _buildAppBar(context),
        Expanded(
          child: SingleChildScrollView(
            child: _buildBody(),
          ),
        )
      ])),
    );
  }

  _buildBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_buildAvatar(context), _buildContent(context)],
    );
  }

  _buildAvatar(BuildContext context) {
    return Align(
      child: Container(
        width: 100.0,
        height: 100.0,
        margin: EdgeInsets.only(top: 10.0),
        child: Stack(children: [
          ClipOval(
            child: Image.asset('assets/images/kh1.png'),
            // maxRadius: 70.0,
          ),
          Positioned(
            top: 65.0,
            left: 60.0,
            child: Container(
              width: 35.0,
              height: 35.0,
              decoration: BoxDecoration(
                  color: Color.fromARGB(255, 223, 219, 219),
                  borderRadius: BorderRadius.all(Radius.circular(15.0))),
              child: IconButton(
                icon: Icon(Icons.camera_alt_rounded, size: 20),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('Upload image!'),
                    behavior: SnackBarBehavior.floating,
                  ));
                },
              ),
            ),
          )
        ]),
      ),
    );
  }

  _buildAppBar(BuildContext context) {
    var size = MediaQuery.of(context).size;
    return Column(
      children: [
        Container(
          color: kAppBar,
          width: size.width,
          height: size.height * 0.07,
          child: Row(
            children: [
              Expanded(
                flex: 1,
                child: IconButton(
                  alignment: Alignment.centerLeft,
                  onPressed: () {
                    Navigator.maybePop(context);
                  },
                  icon: Icon(
                    Icons.keyboard_backspace_rounded,
                    color: kWhiteColor,
                  ),
                ),
              ),
              const Expanded(
                flex: 7,
                child: Align(
                  alignment: Alignment.center,
                  child: Text(
                    'New Contact',
                    style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                        color: kWhiteColor),
                  ),
                ),
              ),
              Expanded(
                  flex: 1,
                  child: IconButton(
                    icon: SvgPicture.asset(
                      'assets/icon/send_icon2.svg',
                      height: 25.0,
                      width: 25.0,
                      color: kWhiteColor,
                    ),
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
                  ))
            ],
          ),
        ),
        // Padding(
        //   padding: EdgeInsets.symmetric(horizontal: 10.0),
        //   child: Container(
        //       decoration: BoxDecoration(
        //     border: Border.all(color: Color.fromARGB(255, 223, 223, 223)),
        //   )),
        // )
      ],
    );
  }

  _buildItemRow({required String title, required dynamic txt}) {
    return Padding(
      padding:
          const EdgeInsets.only(left: 0.0, top: 0.0, right: 0.0, bottom: 0.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            child: Text(
              title.toString(),
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: SizedBox(
              width: MediaQuery.of(context).size.width - 40,
              child: txt,
            ),
          )
        ],
      ),
    );
  }

  _buildItemRows() {
    return Padding(
      padding: const EdgeInsets.only(top: 15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: list
            .map((e) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 15.0),
                        child: Text(e,
                            style: TextStyle(fontWeight: FontWeight.w500)),
                      ),
                      Divider()
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }

  _buildContent(BuildContext context) {
    return BlocConsumer<ContactsCubit, ContactsState>(
      listener: (context, state) {
        if (state.status == StateStatus.failure) {
          showDialog(
              context: context,
              builder: (context) {
                return CupertinoAlertDialog(
                  title: Text('Failed, Please try again!'),
                  // content: Text('!'),
                  actions: <Widget>[
                    TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: Text('OK')),
                  ],
                );
              });
        }
        if (state.status == StateStatusContact.submited) {
          Navigator.of(context).pop();
          cubit.fetchContacts();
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
                    Text('*', style: TextStyle(color: kRedColor))
                  ]),
                  _buildTextFormField(
                      controller: editName,
                      validator1: AppString.textPleaseEnterName,
                      validator2: null),
                  Row(children: [
                    _buildStyleTitle(AppString.textPhone),
                    Text('*', style: TextStyle(color: kRedColor))
                  ]),
                  _buildTextFormField(
                      controller: editPhone,
                      validator1: AppString.textPleaseEnterPhone,
                      validator2: null),
                  _buildStyleTitle(AppString.textEmail),
                  _buildTextFormField(
                      controller: editEmail,
                      validator1: null,
                      validator2: null),
                  _buildStyleTitle(AppString.textAddress),
                  _buildTextFormField(
                      controller: editAddress,
                      validator1: null,
                      validator2: null),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  _buildStyleTitle(String title) => Text(title,
      style: TextStyle(fontWeight: FontWeight.bold, color: k9E9E9E));
  _buildTextFormField(
      {required controller, required validator1, required validator2}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
          textInputAction: TextInputAction.next,
          controller: controller,
          style: TextStyle(fontWeight: FontWeight.bold),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter value';
            }
            return null;
          },
          onChanged: (_) {},
          decoration: InputDecoration(
              isDense: true,
              focusedBorder: UnderlineInputBorder(
                  borderSide: new BorderSide(color: Colors.grey[350]!)),
              enabledBorder: UnderlineInputBorder(
                  borderSide: new BorderSide(color: Colors.grey[350]!)))),
    );
  }
}
