import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/item_customer/item_contact.dart';

import 'package:flutter/cupertino.dart';
import 'package:midesk/screen/navigation/router.dart';
import '../../../bloc/contact_bloc/cubit/contact_cubit.dart';
import '../../../utils/app_string.dart';
import '../../navigation/Argument/agrument.dart';
import 'customer/screen_information.dart';
import 'customer/screen_new_contact.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({Key? key}) : super(key: key);

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  bool? isVisib = false;
  late ContactsCubit _bloc;
  TextEditingController _controller = TextEditingController();
  Timer? _debounceTimer;
  @override
  void initState() {
    _controller = TextEditingController();
    // _controller.addListener(_onSearchChange);
    _bloc = BlocProvider.of<ContactsCubit>(context);
    _bloc.fetchContacts();
    super.initState();
  }

  void debouncing({required Function() function, int waitForMs = 1000}) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(Duration(milliseconds: waitForMs), function);
  }

  void _onSearchChange() {
    debouncing(
      function: () {
        print('get search from keyword: ${_controller.text}');
        _bloc.searchContactsCubit(data: _controller.text);
      },
    );
  }

  @override
  void dispose() {
    _controller.removeListener(_onSearchChange);
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: const Text(
          AppString.textContact,
        ),
        centerTitle: true,
        backgroundColor: kAppBar,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: () {
          Navigator.of(context)
              .pushNamed(RoutePaths.screen_NewContact)
              .whenComplete(() => _bloc.fetchContacts());
        },
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<ContactsCubit, ContactsState>(
        builder: (context, state) {
          return SafeArea(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: const EdgeInsets.only(bottom: 5.0),
                color: kAppBar,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Container(
                        height: SizeExtension.safeBlockHorizontal! * 10,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20.0, vertical: 2.0),
                        child: TextFormField(
                          onChanged: (value) {
                            if (value.isEmpty) {
                              _onSearchChange();
                            }
                          },
                          controller: _controller,
                          cursorColor: Colors.black,
                          decoration: InputDecoration(
                            hintText: AppString.textSearch,
                            hintStyle: const TextStyle(color: kCFCFCF),
                            contentPadding:
                                const EdgeInsets.fromLTRB(20.0, 0, 0, 12.0),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.0),
                              borderSide: const BorderSide(
                                color: kF6F6F6,
                                width: 2.0,
                              ),
                            ),
                            suffixIcon: IconButton(
                              onPressed: () {
                                _onSearchChange();
                              },
                              icon: Icon(Icons.search),
                              color: Colors.black,
                            ),

                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.0),
                              borderSide: const BorderSide(
                                color: kF6F6F6,
                                width: 10.0,
                              ),
                            ),
                            fillColor: kF6F6F6,
                            filled: true,
                            // border: OutlineInputBorder(
                            //     borderRadius: BorderRadius.circular(15.0)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<ContactsCubit, ContactsState>(
                  builder: (context, state) {
                    if (state.status == StateStatusContact.failure) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Center(
                          child: Text(
                            state.message,
                            style: TextStyleCustom.dynamicLightTextStyle(
                                fontStyle: FontStyle.italic,
                                fontSize: 13,
                                fontWeight: FontWeight.w300),
                          ),
                        ),
                      );
                    }
                    if (state.status == StateStatusContact.loadingSearch) {
                      return ItemLoading(title: AppString.textLoadingWait);
                    }
                    return _buildItem();
                  },
                ),
              )
            ]),
          );
        },
      ),
    );
  }

  _buildItem() {
    return BlocBuilder<ContactsCubit, ContactsState>(
      builder: (context, state) {
        return Stack(children: [
          RefreshIndicator(
            onRefresh: () async {
              _bloc.fetchContacts();
            },
            child: Scrollbar(
              radius: const Radius.circular(10.0),
              thickness: 6.5,
              thumbVisibility: true,
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 10.0),
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {
                      Navigator.pushNamed(
                          context, RoutePaths.screen_inforContact,
                          arguments: ArgInforContact(
                              contact: state.contact,
                              id: state.contacts.data[index].id));
                    },
                    child: ItemContact(
                      name: state.contacts.data[index].fullname,
                      email: state.contacts.data[index].email == ""
                          ? "No Email"
                          : state.contacts.data[index].email.toString(),
                      date: state.contacts.data[index].dateupdate,
                    ),
                  );
                },
                itemCount: state.contacts.data.length,
              ),
            ),
          ),
          if (state.status == StateStatusContact.loading)
            LoadingWidget(title: AppString.textLoadingWait)
        ]);
      },
    );
  }
}
