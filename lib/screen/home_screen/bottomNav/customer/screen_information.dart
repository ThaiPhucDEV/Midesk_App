import 'dart:convert';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/contact_bloc/cubit/contact_cubit.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/respository/contacts_repository.dart';
import '../../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../../../components/text_customize.dart';
import '../../../../libs/auths/authorize.dart';
import '../../../../model/user/User.dart';
import '../../../../model/user/user_locator.dart';
import '../../../../service/service_location.dart';
import '../../../../utils/app_string.dart';
import '../../../../utils/preference_utils.dart';
import 'screen_activity.dart';
import 'screen_profile.dart';
import 'screen_tickets_contact.dart';

// ignore: must_be_immutable
class ScreenInformation extends StatefulWidget {
  ScreenInformation(
      {Key? key,
      required this.id,
      this.idKey = '',
      this.contactType = 'contact',
      this.type = typeScreen.fromTicket,
      required this.tContact})
      : super(key: key);
  int id;
  String contactType = 'contact';
  typeScreen? type;
  String idKey;

  typeContact tContact;

  late ContactsRepo contactsRepo;
  @override
  State<ScreenInformation> createState() => _ScreenInformationState();
}

class _ScreenInformationState extends State<ScreenInformation> {
  late ContactsCubit _cubit;
  late TicketsCubit _ticketsCubit;

  final Authorize authorize = Authorize();
  final _dbTab1 = [
    AppString.textProfile,
    AppString.textTicket,
    AppString.textActivity
  ];
  String getTitleTab(String data) {
    if (data == AppString.textProfile) {
      return translation(context).profile;
    } else if (data == AppString.textTicket) {
      return translation(context).ticket;
    } else {
      return translation(context).activity;
    }
  }

  final _dbTab2 = [
    AppString.textProfile,
    AppString.textTicket,
    AppString.textActivity
  ];
  @override
  void initState() {
    _cubit = context.read<ContactsCubit>();
    _ticketsCubit = context.read<TicketsCubit>();
    _cubit.fetchDetailContacts(
        id: widget.id, idKey: widget.idKey, type: widget.tContact);
    super.initState();
    authorize.init(locator.get<UserLocator>().getUserMap());
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      initialIndex: widget.type == typeScreen.fromChat ? 1 : 0,
      // length: (auth.IsView('social')) ? 3 : 2,
      length: 3,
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
              icon: const Icon(
                Icons.keyboard_backspace_rounded,
                color: Colors.white,
              ),
            ),
          ),
          bottom: (authorize.IsView('social'))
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
                          text: getTitleTab(e)))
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
                          text: e))
                      .toList(),
                ),
          // automaticallyImplyLeading: false,
          title: _buildAppBar(context),
        ),
        body: BlocBuilder<ContactsCubit, ContactsState>(
          builder: (context, state) {
            // if (state.status == StateStatusContact.loading) {
            // return ItemLoading();
            // return LoadingShimmer.loadingShimmer(
            //     type: TypeLoading.profileContact);
            // }
            // if (state.status == StateStatusContact.failure) {
            //   return Center(
            //     child: Text(
            //       state.message,
            //       style: TextStyleCustom.dynamicLightTextStyle(
            //           fontStyle: FontStyle.italic,
            //           fontSize: 13,
            //           fontWeight: FontWeight.w300),
            //     ),
            //   );
            // }
            // if (state.status == StateStatusContact.loading) {
            //   return LoadingShimmer.loadingShimmer(
            //       type: TypeLoading.profileContact);
            // }
            return Center(
              child: TabBarView(
                physics: const NeverScrollableScrollPhysics(),
                // onPageChanged: (value) {
                //   context.read<ContactsCubit>().fetchDetailContacts();
                // },
                children: [
                  ScreenProfile(
                      image: state.contact.address,
                      id: widget.id,
                      idKey: widget.idKey,
                      tContact: widget.tContact,
                      // contact: state.contact,
                      type: typeScreen.fromTicket),
                  ScreenTicketsContact(
                      id: widget.id,
                      contact: state.contact,
                      filterTicketStatus: FilterTicketStatus.statusDefault,
                      filterTimeTicketContact: FilterTimeTicketContact.home),
                  // if ((authorize.IsView('social'))
                  ScreenActivity(contact: state.contact)
                  // )
                ],
              ),
            );
            // return ItemLoading(title: AppString.textLoading);
          },
        ),
      ),
    );
  }

  checkPerEdit() {
    return authorize.IsEdit('timeline');
  }

  checkPerDelete() {
    return authorize.IsDelete('timeline');
  }

  buildNameContact(String input) {
    return input.replaceAll(" ", "");
  }

  _buildAppBar(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    var height = MediaQuery.of(context).size.height;
    return BlocBuilder<ContactsCubit, ContactsState>(builder: (context, state) {
      return Container(
          color: kAppBar,
          width: width,
          height: height * 0.07,
          child: Padding(
              padding: const EdgeInsets.only(top: 5.0),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                Expanded(
                    flex: 7,
                    child: Center(
                        child: Text(state.contact.fullname,
                            style: const TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)))),
                if (DefaultTabController.of(context).index == 1)
                  IconButton(
                    icon: const Icon(Icons.filter_alt, color: kWhiteColor),
                    onPressed: () {
                      _filterdialogticket();
                    },
                  ),
                // if (state.status == StateStatusContact.success)
                if (widget.contactType == 'contact')
                  if (DefaultTabController.of(context).index == 0)
                    (authorize.IsEdit('contact') == false &&
                            authorize.IsDelete('contact') == false)
                        ? PopupMenuButton(
                            enabled: false,
                            icon: const Text(''),
                            itemBuilder: (context) {
                              return [];
                            })
                        : PopupMenuButton<int>(
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.0)),
                            itemBuilder: (context) => [
                              if (authorize.IsEdit('contact'))
                                PopupMenuItem(
                                    value: 1,
                                    child: Text(
                                        state.isEdit
                                            ? translation(context).unEdit
                                            : translation(context).edit,
                                        style: const TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w500))),
                              PopupMenuItem(
                                  value: 2,
                                  child: Text(translation(context).delete,
                                      style: const TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w500)))
                            ],
                            onSelected: (int menu) {
                              if (menu == 1) {
                                _cubit.isEdit(state.isEdit);
                              }
                              if (menu == 2) {
                                showDialog(
                                    context: context,
                                    builder: (context) {
                                      return AlertDialog(
                                          shape: const RoundedRectangleBorder(
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(12))),
                                          content: Text(translation(context)
                                              .alertDeleteContentContact),
                                          title: Text(translation(context)
                                              .alertDeleteTitleContact),
                                          actions: [
                                            TextButton(
                                                onPressed: () => _cubit
                                                        .deleteContact(
                                                            widget.id)
                                                        .then((value) {
                                                      Navigator.of(context)
                                                          .popUntil((route) =>
                                                              route.isFirst);
                                                    }),
                                                child: Text(translation(context)
                                                    .delete)),
                                            TextButton(
                                                onPressed: () =>
                                                    Navigator.of(context).pop(),
                                                child: Text(translation(context)
                                                    .cancel))
                                          ]);
                                    });
                              }
                            },
                            icon: const Icon(
                              Icons.more_vert_rounded,
                              color: Colors.white,
                            ),
                            offset: const Offset(40.0, 50.0),
                          ),
                if (DefaultTabController.of(context).index == 2)
                  IconButton(
                    icon: const Icon(null),
                    onPressed: () {},
                  ),
                // if (widget.contactType == 'agent')
                //   if (DefaultTabController.of(context).index == 2)
                //     PopupMenuButton(
                //         enabled: false,
                //         icon: const Text(''),
                //         itemBuilder: (context) {
                //           return [];
                //         })
              ])));
    });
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

  String getTitleItemFilter(String data) {
    switch (data) {
      case "Filter by time":
        return translation(context).filterByTime;
      case "Last week":
        return translation(context).lastWeek;
      case "Last month":
        return translation(context).lastMonth;
      case "Last year":
        return translation(context).lastYear;
      default:
        return translation(context).fail;
    }
  }

  String getTitleItemFilterStatus(String data) {
    switch (data) {
      case "Filter by ticket status":
        return translation(context).filterByStatus;

      default:
        return data;
    }
  }

  void _filterdialogticket() {
    showDialog(
        context: context,
        builder: ((BuildContext context) {
          return BlocBuilder<TicketsCubit, TicketsState>(
              builder: (context, state) {
            {
              return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Dialog(
                      shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(20))),
                      insetPadding: const EdgeInsets.only(
                          top: 10, bottom: 10, left: 10, right: 10),
                      child: Container(
                          // height: EdgeInsets.only().doubl,
                          // width: MediaQuery.of(context).size.width * 0.85,
                          decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius:
                                  BorderRadius.all(Radius.circular(15))),
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                            Padding(
                              padding:
                                  const EdgeInsets.only(bottom: 10, top: 20),
                              child: Text(
                                translation(context).filter,
                                style: TextStyle(
                                    fontSize: textLarge,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                child: SizedBox(
                                    width: MediaQuery.of(context).size.width *
                                        0.75,
                                    child: DropdownButtonHideUnderline(
                                        child: DropdownButton2<
                                                FilterTimeTicketContact>(
                                            buttonDecoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              border: Border.all(
                                                color: Colors.black26,
                                              ),
                                            ),
                                            dropdownDecoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            items: FilterTimeTicketContact
                                                .values
                                                .map((FilterTimeTicketContact
                                                    item) {
                                              return DropdownMenuItem<
                                                  FilterTimeTicketContact>(
                                                value: item,
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          left: 10.0),
                                                  child: Text(
                                                    getTitleItemFilter(item
                                                        .nameTimeTicketContact),
                                                    maxLines: 3,
                                                    style: const TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w500),
                                                  ),
                                                ),
                                              );
                                            }).toList(),
                                            value:
                                                state.filterTimeTicketContact,
                                            onChanged: (value) {
                                              _ticketsCubit.changeFilter(
                                                  filterTicketStatus:
                                                      state.filterTicketStatus,
                                                  filterTimeTicketContact:
                                                      value);
                                            },
                                            itemHeight: 35.0)))),
                            Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                child: SizedBox(
                                    width: MediaQuery.of(context).size.width *
                                        0.75,
                                    child: DropdownButtonHideUnderline(
                                        child: DropdownButton2<
                                                FilterTicketStatus>(
                                            buttonDecoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                border: Border.all(
                                                    color: Colors.black26)),
                                            dropdownDecoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(14)),
                                            items: FilterTicketStatus.values
                                                .map((FilterTicketStatus itemm) =>
                                                    DropdownMenuItem<
                                                            FilterTicketStatus>(
                                                        value: itemm,
                                                        child: SizedBox(
                                                            // width:
                                                            //     MediaQuery.of(context).size.width * 0.3,
                                                            child: Padding(
                                                                padding:
                                                                    const EdgeInsets.only(left: 10.0),
                                                                child: Text(getTitleItemFilterStatus(itemm.nameStatusTicketContact), maxLines: 1, style: const TextStyle(fontSize: 13.0, fontWeight: FontWeight.w500))))))
                                                .toList(),
                                            value: state.filterTicketStatus,
                                            onChanged: (value) {
                                              if (value != null) {
                                                _ticketsCubit.changeFilter(
                                                    filterTicketStatus: value,
                                                    filterTimeTicketContact: state
                                                        .filterTimeTicketContact);
                                              }
                                            },
                                            itemHeight: 35.0)))),
                            Padding(
                                padding: const EdgeInsets.only(
                                    right: 18.0, top: 12.0, bottom: 12.0),
                                child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      ElevatedButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          style: ElevatedButton.styleFrom(
                                              shape: const StadiumBorder(),
                                              disabledBackgroundColor:
                                                  Colors.grey,
                                              backgroundColor: Colors.grey
                                              // side: BorderSide(color: Colors.black, width: 0.6),
                                              ),
                                          child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10),
                                              child: Text(
                                                  translation(context).cancel,
                                                  style: TextStyle(
                                                      color: Colors.black,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      fontSize: textSmall)))),
                                      const SizedBox(width: 12.0),
                                      ElevatedButton(
                                          onPressed: () {
                                            _ticketsCubit.actionChangeFilter(
                                                filterTicketStatus:
                                                    state.filterTicketStatus,
                                                id: state.idcontact,
                                                filterTimeTicket: state
                                                    .filterTimeTicketContact);
                                            Navigator.pop(context);
                                          },
                                          style: ElevatedButton.styleFrom(
                                              shape: const StadiumBorder(),
                                              backgroundColor:
                                                  Colors.green[400]),
                                          child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10.0),
                                              child: Text(
                                                  translation(context).submit,
                                                  style: TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      fontSize: textSmall))))
                                    ]))
                          ]))));
            }
          });
        }));
  }

  void handleSubmitFilter(BuildContext context, TicketsState state) {
    _ticketsCubit.actionChangeFilter(
        filterTicketStatus: state.filterTicketStatus,
        id: state.idcontact,
        filterTimeTicket: state.filterTimeTicketContact);
    Navigator.pop(context);
  }
}
