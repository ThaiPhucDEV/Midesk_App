import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/contact_bloc/cubit/contact_cubit.dart';
import 'package:midesk/bloc/tickets_bloc.dart/cubit/tickets_cubit.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/respository/contacts_repository.dart';

import '../../../../model/home/contacts/contact.dart';
import 'screen_activity.dart';
import 'screen_profile.dart';
import 'screen_tickets_contact.dart';

class ScreenInformation extends StatefulWidget {
  ScreenInformation({Key? key, required this.id, required this.contact})
      : super(key: key);
  int id;
  Contact contact;
  late ContactsRepo contactsRepo;
  @override
  State<ScreenInformation> createState() => _ScreenInformationState();
}

class _ScreenInformationState extends State<ScreenInformation> {
  late ContactsCubit _cubit;
  @override
  void initState() {
    _cubit = context.read<ContactsCubit>();
    _cubit.fetchDetailContacts(id: widget.id);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var _dbTab = ['Profile', 'Ticket', 'Activity'];
    var ticket = Ticket.fakeData.first;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          leading: Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: IconButton(
              alignment: Alignment.centerLeft,
              onPressed: () {
                Navigator.pop(context);
              },
              icon: Icon(
                Icons.keyboard_backspace_rounded,
                color: Colors.black,
              ),
            ),
          ),
          bottom: TabBar(
            // indicator: BoxDecoration(
            //   color: Colors.grey,
            // ),
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.black,
            tabs: _dbTab
                .map((e) => Tab(
                      // height: 10.0,
                      text: e,
                    ))
                .toList(),
          ),
          backgroundColor: '#69BC86'.ConvertHextoColor(),
          // automaticallyImplyLeading: false,
          title: _buildAppBar(context),
        ),
        body: BlocBuilder<ContactsCubit, ContactsState>(
          builder: (context, state) {
            if (state.status == StateStatusContact.loading) {
              return ItemLoading(title: 'Vui lòng chờ...');
            }
            if (state.status == StateStatusContact.success) {
              return Center(
                child: TabBarView(
                  physics: NeverScrollableScrollPhysics(),
                  // onPageChanged: (value) {
                  //   context.read<ContactsCubit>().fetchDetailContacts();
                  // },
                  children: [
                    ScreenProfile(contact: state.contact),
                    ScreenTicketsContact(
                      contact: state.contact,
                      filterTicketStatus: FilterTicketStatus.statusDefault,
                      filterTimeTicketContact: FilterTimeTicketContact.home,
                    ),
                    ScreenActivity(
                      ticket: state.contact,
                    )
                  ],
                ),
              );
            }
            return ItemLoading(title: 'Đang tải dữ liệu...');
          },
        ),
      ),
    );
  }

  _buildAppBar(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    var height = MediaQuery.of(context).size.height;
    return BlocBuilder<ContactsCubit, ContactsState>(
      builder: (context, state) {
        return Container(
          color: '#69BC86'.ConvertHextoColor(),
          width: width,
          height: height * 0.07,
          child: Padding(
            padding: EdgeInsets.only(top: 5.0),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 7,
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          state.contact.fullname,
                          style: TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.bold,
                              color: Colors.black),
                        ),
                      ),
                    ),
                    Expanded(
                        flex: 1,
                        child: IconButton(
                          icon: Image.asset(
                            'assets/images/pen-edit.png',
                            width: 14.0,
                            height: 14.0,
                          ),
                          onPressed: () {},
                        ))
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
