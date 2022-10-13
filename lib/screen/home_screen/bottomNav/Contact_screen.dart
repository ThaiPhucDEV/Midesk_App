import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/item_customer/item_contact.dart';

import '../../../bloc/contact_bloc/cubit/contact_cubit.dart';
import 'customer/screen_information.dart';
import 'customer/screen_new_contact.dart';

class CustomerScreen extends StatefulWidget {
  const CustomerScreen({Key? key}) : super(key: key);

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  @override
  void initState() {
    _bloc = BlocProvider.of<ContactsCubit>(context);
    _bloc.fetchCustomers();
    super.initState();
  }

  bool? isVisib = false;
  late ContactsCubit _bloc;
  ValueNotifier<bool> _visibilyty = ValueNotifier<bool>(false);
  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: _buildAppBar(),
        backgroundColor: '#69BC86'.ConvertHextoColor(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context,
              MaterialPageRoute(builder: (context) => ScreenNewContact()));
        },
        child: Icon(Icons.add),
      ),
      body: SafeArea(
        child: Container(
          margin: const EdgeInsets.only(top: 0.0),
          child: ValueListenableBuilder(
            builder: (context, value, child) =>
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: EdgeInsets.only(top: 8.0),
                color: '#69BC86'.ConvertHextoColor(),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(bottom: 8.0),
                      child: Visibility(
                        visible: _visibilyty.value,
                        child: Container(
                          height: SizeExtension.safeBlockHorizontal! * 10,
                          padding:
                              const EdgeInsets.only(left: 10.0, right: 10.0),
                          child: TextFormField(
                            cursorColor: Colors.black,
                            decoration: InputDecoration(
                              hintText: 'Search',
                              hintStyle: TextStyle(
                                  color: '#CFCFCF'.ConvertHextoColor()),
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
                                child: Icon(
                                  Icons.search,
                                  color: Colors.black,
                                ),
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('content')));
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
                    ),
                  ],
                ),
              ),
              // const Divider(
              //   thickness: 1,
              // ),
              Expanded(
                child: Container(
                  child: BlocBuilder<ContactsCubit, ContactsState>(
                    builder: (context, state) {
                      if (state.status == StateStatus.loading)
                        ItemLoading(title: 'Vui lòng đợi...');
                      if (state.status == StateStatus.success)
                        return _buildItem(state);
                      return ItemLoading(title: 'Đang tải dữ liệu...');
                    },
                  ),
                ),
              )
            ]),
            valueListenable: _visibilyty,
          ),
        ),
      ),
    );
  }

  Padding _buildAppBar() {
    return Padding(
      padding: EdgeInsets.only(left: 10.0, bottom: 0.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Contact',
            style: TextStyle(
              color: Colors.black,
            ),
          ),
          Visibility(
            visible: !_visibilyty.value,
            child: Padding(
              padding: EdgeInsets.only(right: 15.0),
              child: IconButton(
                  padding: const EdgeInsets.all(8.0),
                  onPressed: () {
                    setState(() {
                      _visibilyty.value = true;
                    });
                  },
                  icon: Icon(Icons.search, color: Colors.black)),
            ),
          )
        ],
      ),
    );
  }

  _buildItem(ContactsState state) {
    return ListView.builder(
      shrinkWrap: true,
      itemBuilder: (context, index) => InkWell(
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => ScreenInformation(
                        name: state.contacts.data![index],
                      )));
        },
        child: ItemContact(
          name: state.contacts.data![index].fullname ?? "Null Name",
          // nameCircel: data[index].createby![0].toString(),
          nameCircel: '',
          email: 'midesk123@gmail.com',
          date: DateTime.now().toString(),
        ),
      ),
      itemCount: state.contacts.data?.length,
    );
  }
}
