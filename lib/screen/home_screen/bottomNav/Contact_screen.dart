import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/item_customer/item_contact.dart';
import 'package:midesk/utils/magic_search.dart';

import '../../../bloc/contact_bloc/cubit/contact_cubit.dart';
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

  @override
  void initState() {
    _bloc = BlocProvider.of<ContactsCubit>(context);
    _bloc.fetchContacts();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: _buildAppBar(),
        centerTitle: true,
        backgroundColor: ColorHex.kAppBar.ConvertHextoColor(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const ScreenNewContact()));
        },
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<ContactsCubit, ContactsState>(
        builder: (context, state) {
          return SafeArea(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: EdgeInsets.only(bottom: 5.0),
                color: ColorHex.kAppBar.ConvertHextoColor(),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(bottom: 8.0),
                      child: Container(
                        height: SizeExtension.safeBlockHorizontal! * 10,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20.0, vertical: 2.0),
                        child: TextFormField(
                          cursorColor: Colors.black,
                          decoration: InputDecoration(
                            hintText: 'Search',
                            hintStyle:
                                TextStyle(color: '#CFCFCF'.ConvertHextoColor()),
                            contentPadding:
                                const EdgeInsets.fromLTRB(20.0, 0, 0, 12.0),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(50.0),
                              borderSide: BorderSide(
                                color: '#F6F6F6'.ConvertHextoColor(),
                                width: 2.0,
                              ),
                            ),
                            suffixIcon: InkWell(
                              child: const Icon(
                                Icons.search,
                                color: Colors.black,
                              ),
                              onTap: () {
                                var data = state.contacts.data;
                                showSearch(
                                    context: context,
                                    delegate: MagicSearch(data: data));
                              },
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(50.0),
                              borderSide: BorderSide(
                                color: '#F6F6F6'.ConvertHextoColor(),
                                width: 10.0,
                              ),
                            ),
                            fillColor: '#F6F6F6'.ConvertHextoColor(),
                            filled: true,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(45)),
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
                    if (state.status == StateStatusContact.loading) {
                      ItemLoading(title: 'Vui lòng đợi...');
                    }
                    if (state.status == StateStatusContact.success) {
                      return _buildItem(state);
                    }
                    return ItemLoading(title: 'Đang tải dữ liệu...');
                  },
                ),
              )
            ]),
          );
        },
      ),
    );
  }

  _buildAppBar() {
    return const Text(
      'Contact',
      style: TextStyle(
        color: Colors.black,
      ),
    );
  }

  _buildItem(ContactsState state) {
    return ListView.builder(
      padding: EdgeInsets.only(top: 10.0),
      shrinkWrap: true,
      itemBuilder: (context, index) => InkWell(
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) {
            return BlocProvider.value(
              value: BlocProvider.of<ContactsCubit>(context),
              child: ScreenInformation(
                contact: state.contact,
                id: state.contacts.data[index].id,
              ),
            );
          }));
        },
        child: ItemContact(
          name: state.contacts.data[index].fullname ?? "Null Name",
          email: state.contacts.data[index].email == ""
              ? "No Email"
              : state.contacts.data[index].email,
          date: state.contacts.data[index].dateupdate,
        ),
      ),
      itemCount: state.contacts.data.length,
    );
  }
}
