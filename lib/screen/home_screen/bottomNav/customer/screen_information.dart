import 'dart:convert';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/contact_bloc/cubit/contact_cubit.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/respository/contacts_repository.dart';
import '../../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../../../components/text_customize.dart';
import '../../../../libs/src/auths/authorize.dart';
import '../../../../model/home/contacts/contact.dart';
import '../../../../utils/app_string.dart';
import '../../../../utils/preference_utils.dart';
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
  var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
  var auth = Authorize();
  final _dbTab1 = [
    AppString.textProfile,
    AppString.textTicket,
    // AppString.textActivity
  ];
  final _dbTab2 = [AppString.textProfile, AppString.textTicket];
  @override
  void initState() {
    _cubit = context.read<ContactsCubit>();
    _cubit.fetchDetailContacts(id: widget.id);
    super.initState();
    bool Editmode = false;
  }

  @override
  Widget build(BuildContext context) {
    auth.init(userMap);
    return DefaultTabController(
      // length: (auth.IsView('social')) ? 3 : 2,
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          centerTitle: true,
          leading: Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: IconButton(
              alignment: Alignment.centerLeft,
              onPressed: () {
                Navigator.pop(context);
              },
              icon: Icon(
                Icons.keyboard_backspace_rounded,
                color: Colors.white,
              ),
            ),
          ),
          bottom: (auth.IsView('social'))
              ? TabBar(
                  onTap: (value) {
                    setState(() {});
                  },
                  // indicator: BoxDecoration(
                  //   color: Colors.grey,
                  // ),
                  indicatorColor: Colors.white,
                  labelColor: Colors.white, indicatorWeight: 4.0,
                  unselectedLabelColor: Colors.black,
                  tabs: _dbTab1
                      .map((e) => Tab(
                            // height: 10.0,
                            text: e,
                          ))
                      .toList(),
                )
              : TabBar(
                  onTap: (value) {
                    setState(() {});
                  },
                  // indicator: BoxDecoration(
                  //   color: Colors.grey,
                  // ),
                  indicatorColor: Colors.white,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.black,
                  tabs: _dbTab2
                      .map((e) => Tab(
                            // height: 10.0,
                            text: e,
                          ))
                      .toList(),
                ),
          backgroundColor: kAppBar,
          // automaticallyImplyLeading: false,
          title: _buildAppBar(context),
        ),
        body: BlocBuilder<ContactsCubit, ContactsState>(
          builder: (context, state) {
            if (state.status == StateStatusContact.loading) {
              return ItemLoading(title: AppString.textLoadingWait);
            }
            if (state.status == StateStatusContact.failure) {
              return Center(
                child: Text(
                  state.message,
                  style: TextStyleCustom.dynamicLightTextStyle(
                      fontStyle: FontStyle.italic,
                      fontSize: 13,
                      fontWeight: FontWeight.w300),
                ),
              );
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
                    // if ((auth.IsView('social')))
                    //   ScreenActivity(
                    //     ticket: state.contact,
                    //   )
                  ],
                ),
              );
            }
            return ItemLoading(title: AppString.textLoading);
          },
        ),
      ),
    );
  }

  checkPerEdit() {
    return auth.IsEdit('timeline');
  }

  checkPerDelete() {
    return auth.IsDelete('timeline');
  }

  _buildAppBar(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    var height = MediaQuery.of(context).size.height;
    return BlocBuilder<ContactsCubit, ContactsState>(
      builder: (context, state) {
        return Container(
          color: kAppBar,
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
                      child: Center(
                        child: Text(
                          state.contact.fullname,
                          style: TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ),
                    ),
                    if (DefaultTabController.of(context)?.index == 1)
                      IconButton(
                        icon: SvgPicture.asset(
                          "assets/icon/filter.svg",
                          height: 20.0,
                          color: kWhiteColor,
                        ),
                        onPressed: () {
                          _filterdialogticket();
                        },
                      ),
                    if (DefaultTabController.of(context)?.index == 0)
                      PopupMenuButton(
                        offset: const Offset(-10, 50.0),
                        itemBuilder: (BuildContext context) => [
                          if (checkPerEdit())
                            PopupMenuItem(
                                onTap: () {},
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.mode_edit_outlined,
                                      color: kBlackColor,
                                    ),
                                    Text('Edit'),
                                  ],
                                )),
                          if (checkPerDelete())
                            PopupMenuItem(
                                onTap: () {
                                  Future.delayed(const Duration(seconds: 0),
                                      () => _dialogDelete(context));
                                },
                                child: Row(
                                  children: const [
                                    Icon(
                                      Icons.delete_forever_outlined,
                                      color: kBlackColor,
                                    ),
                                    Text('Delete'),
                                  ],
                                )),
                        ],
                      ),
                    if (DefaultTabController.of(context)?.index == 2)
                      const IconButton(
                        onPressed: null,
                        icon: Icon(null),
                      )
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  _dialogDelete(BuildContext context) {
    return showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text(AppString.textAlertDeleteContract),
            content: const Text(AppString.textContentAlertDeleteContract),
            actions: [
              Padding(
                padding: const EdgeInsets.only(bottom: 15, right: 25),
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    AppString.textCancel,
                    style: TextStyle(
                        color: kBlueColor,
                        fontWeight: FontWeight.bold,
                        fontSize: textSmall),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 25, bottom: 15),
                child: GestureDetector(
                  onTap: () {
                    // _onSearchChanged(state, edittitleController.text);
                    Navigator.pop(context);
                  },
                  child: Text(
                    'OK',
                    style: TextStyle(
                        color: kBlueColor,
                        fontWeight: FontWeight.bold,
                        fontSize: textSmall),
                  ),
                ),
              )
            ],
          );
        });
  }

  void _filterdialogticket() {
    showDialog(
        context: context,
        builder: ((BuildContext context) {
          return BlocBuilder<TicketsCubit, TicketsState>(
            builder: (context, state) {
              {
                return Dialog(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(20))),
                    insetPadding: EdgeInsets.only(
                        top: 10, bottom: 10, left: 10, right: 10),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.3,
                      width: MediaQuery.of(context).size.width * 0.8,
                      decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.all(Radius.circular(15))),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10, top: 20),
                            child: Text(
                              'Filter',
                              style: TextStyle(
                                  fontSize: textLarge,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Container(
                              width: MediaQuery.of(context).size.width * 0.75,
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton2<FilterTimeTicketContact>(
                                  buttonDecoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: Colors.black26,
                                    ),
                                  ),
                                  dropdownDecoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  items: FilterTimeTicketContact.values
                                      .map((FilterTimeTicketContact item) {
                                    return DropdownMenuItem<
                                        FilterTimeTicketContact>(
                                      value: item,
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(left: 10.0),
                                        child: Text(
                                          '${item.nameTimeTicketContact}',
                                          maxLines: 3,
                                          style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                  value: state.filterTimeTicketContact,
                                  onChanged: (value) {
                                    if (value != null) {
                                      context.read<TicketsCubit>().changeFilter(
                                          id: widget.contact.id,
                                          filterTicketStatus:
                                              state.filterTicketStatus,
                                          filterTimeTicket: value);
                                    }
                                  },
                                  itemHeight: 35,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Container(
                              width: MediaQuery.of(context).size.width * 0.75,
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton2<FilterTicketStatus>(
                                  buttonDecoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: Colors.black26,
                                    ),
                                  ),
                                  dropdownDecoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  items: FilterTicketStatus.values
                                      .map((FilterTicketStatus itemm) =>
                                          DropdownMenuItem<FilterTicketStatus>(
                                            value: itemm,
                                            child: SizedBox(
                                              // width:
                                              //     MediaQuery.of(context).size.width * 0.3,
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                    left: 10.0),
                                                child: Text(
                                                  '${itemm.nameStatusTicketContact}',
                                                  maxLines: 3,
                                                  style: const TextStyle(
                                                      fontSize: 13.0,
                                                      fontWeight:
                                                          FontWeight.w500),
                                                ),
                                              ),
                                            ),
                                          ))
                                      .toList(),
                                  value: state.filterTicketStatus,
                                  onChanged: (value) {
                                    if (value != null) {
                                      context.read<TicketsCubit>().changeFilter(
                                          filterTicketStatus: value,
                                          id: widget.contact.id,
                                          filterTimeTicket:
                                              state.filterTimeTicketContact);
                                    }
                                  },
                                  itemHeight: 35,
                                ),
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                    right: 20, top: 10, bottom: 8),
                                child: ElevatedButton(
                                  onPressed: () {
                                    context.read<TicketsCubit>().changeFilter(
                                        id: widget.contact.id,
                                        filterTicketStatus:
                                            FilterTicketStatus.statusDefault,
                                        filterTimeTicket:
                                            FilterTimeTicketContact.home);
                                    Navigator.pop(context);
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10),
                                    child: Text(
                                      'Cancel',
                                      style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w500,
                                          fontSize: textSmall),
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    shape: StadiumBorder(),
                                    // side: BorderSide(color: Colors.black, width: 0.6),
                                    primary: Colors.grey[400],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                    top: 10, bottom: 8, right: 20, left: 7),
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  child: Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 20),
                                    child: Text(
                                      AppString.textSubmit,
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                          fontSize: textSmall),
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                      shape: StadiumBorder(),
                                      primary: Colors.green[400]),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ));
              }
            },
          );
        }));
  }
}

// all change