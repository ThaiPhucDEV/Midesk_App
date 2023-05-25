import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/libs/widgets/widget_emptydata.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/item_customer/item_contact.dart';

import 'package:flutter/cupertino.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/component/shimmer.dart';
import 'package:midesk/screen/navigation/router.dart';
import '../../../bloc/contact_bloc/cubit/contact_cubit.dart';
import '../../../libs/debounce.dart';
import '../../../libs/src/sip_ua_helper.dart';
import '../../../utils/app_string.dart';
import '../../navigation/Argument/agrument.dart';

class ContactScreen extends StatefulWidget {
  final SIPUAHelper? _helper;
  ContactScreen(this._helper, {Key? key, this.controllerScroll})
      : super(key: key);
  ScrollController? controllerScroll;
  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen>
    implements SipUaHelperListener {
  bool? isVisib = false;
  late ContactsCubit _bloc;
  TextEditingController _controller = TextEditingController();
  SIPUAHelper? get helper => widget._helper;
  late RegistrationState registerState;

  Icon actionIcon = const Icon(Icons.search, color: Colors.white);
  Widget appBarTitle = const Text(
    AppString.textContact,
    style: TextStyle(color: Colors.white),
  );

  @override
  void initState() {
    _controller = TextEditingController();
    _bloc = BlocProvider.of<ContactsCubit>(context);
    _bloc.fetchContacts();
    super.initState();
    widget.controllerScroll?.addListener(_scrollListener);
    // helper!.addSipUaHelperListener(this);
    // initialRegister();
  }

  @override
  deactivate() {
    super.deactivate();
    helper!.removeSipUaHelperListener(this);
  }

  void initialRegister() {
    final Map<String, String> _wsExtraHeaders = {
      'Origin': ' https://sipproxy02-2020.mipbx.vn',
      'Host': 'sipproxy03-2020.mipbx.vn:4533'
    };
    UaSettings settings = UaSettings();
    settings.webSocketUrl = "wss://sipproxy03-2020.mipbx.vn:4533/ws";
    settings.webSocketSettings.extraHeaders = _wsExtraHeaders;
    settings.webSocketSettings.allowBadCertificate = true;
    settings.uri = "sip:1223@pbx57.mipbx.vn";
    settings.authorizationUser = "1223";
    settings.password = "5353bc6962959e2a10e449ca642a5ac";
    settings.displayName = "1223";
    settings.userAgent = 'Sip Client';
    settings.dtmfMode = DtmfMode.RFC2833;
    helper!.start(settings);
  }

  @override
  void registrationStateChanged(RegistrationState state) {
    print("[TAG] + $state");
    setState(() {
      registerState = state;
    });
  }

  var _debounce = Debouncer();
  void onSearch() {
    print('get search from keyword: ${_controller.text}');
    _bloc.searchContactsCubit(data: _controller.text);
  }

  void _scrollListener() {
    print(widget.controllerScroll?.position.extentAfter);
    if (widget.controllerScroll?.position.pixels ==
        widget.controllerScroll?.position.maxScrollExtent) {
      _bloc.loadMoreContacts();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(onSearch);
    _debounce.dispose();
    widget.controllerScroll?.removeListener(_scrollListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: kAppBar,
        title: appBarTitle,
        centerTitle: true,
        leadingWidth: 54,
        actions: <Widget>[
          IconButton(
              icon: actionIcon,
              onPressed: () {
                setState(() {
                  if (this.actionIcon.icon == Icons.search) {
                    this.actionIcon = const Icon(Icons.close);
                    this.appBarTitle = TextField(
                      controller: _controller,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: IconButton(
                          icon: const Icon(Icons.search),
                          onPressed: () {
                            onSearch();
                          },
                          color: Colors.white,
                        ),
                        hintText: "Search...",
                        contentPadding: EdgeInsets.fromLTRB(0, 15.0, 0, 0),
                        hintStyle: const TextStyle(color: Colors.white),
                        enabledBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.white),
                        ),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.white),
                        ),
                      ),
                    );
                  } else {
                    actionIcon = const Icon(Icons.search);
                    appBarTitle = const Text(AppString.textContact);
                    _controller.text = "";
                    _bloc.fetchContacts();
                  }
                });
              })
        ],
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
              // Container(
              //   padding: const EdgeInsets.only(bottom: 5.0),
              //   color: kAppBar,
              //   child: Column(
              //     children: [
              //       Padding(
              //         padding: const EdgeInsets.only(bottom: 8.0),
              //         child: Container(
              //           height: SizeExtension.safeBlockHorizontal! * 10,
              //           padding: const EdgeInsets.symmetric(
              //               horizontal: 20.0, vertical: 2.0),
              //           child: TextFormField(
              //             onChanged: (value) {
              //               if (value.isEmpty) {
              //                 onSearch();
              //               }
              //             },
              //             controller: _controller,
              //             cursorColor: Colors.black,
              //             decoration: InputDecoration(
              //               hintText: AppString.textSearch,
              //               hintStyle: const TextStyle(color: kCFCFCF),
              //               contentPadding:
              //                   const EdgeInsets.fromLTRB(20.0, 0, 0, 12.0),
              //               focusedBorder: OutlineInputBorder(
              //                 borderRadius: BorderRadius.circular(16.0),
              //                 borderSide: const BorderSide(
              //                   color: kF6F6F6,
              //                   width: 2.0,
              //                 ),
              //               ),
              //               suffixIcon: IconButton(
              //                 onPressed: () {
              //                   if (_controller.text.isNotEmpty) {
              //                     onSearch();
              //                   }
              //                   return;
              //                 },
              //                 icon: const Icon(Icons.search),
              //                 color: Colors.black,
              //               ),

              //               enabledBorder: OutlineInputBorder(
              //                 borderRadius: BorderRadius.circular(16.0),
              //                 borderSide: const BorderSide(
              //                   color: kF6F6F6,
              //                   width: 10.0,
              //                 ),
              //               ),
              //               fillColor: kF6F6F6,
              //               filled: true,
              //               // border: OutlineInputBorder(
              //               //     borderRadius: BorderRadius.circular(15.0)),
              //             ),
              //           ),
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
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
                    if (state.status == StateStatusContact.loading) {
                      // return ItemLoading();
                      return LoadingShimmer.loadingShimmer(
                          type: TypeLoading.contact);
                    }
                    if (state.status == StateStatusContact.loadingSearch) {
                      return ItemLoading();
                    }
                    if (state.status == StateStatusContact.success) {
                      return itemLoaded();
                    }
                    return LoadingShimmer.loadingShimmer(
                        type: TypeLoading.contact);

                    // return Column(
                    //   children: [
                    //     Expanded(
                    //         child: LoadingShimmer.loadingShimmer(
                    //             type: TypeLoading.contact)),
                    //     Expanded(child: itemLoaded())
                    //   ],
                    // );
                  },
                ),
              )
            ]),
          );
        },
      ),
    );
  }

  itemLoaded() {
    return BlocBuilder<ContactsCubit, ContactsState>(
      builder: (context, state) {
        return Stack(children: [
          RefreshIndicator(
            onRefresh: () async {
              _bloc.fetchContacts(refresh: true);
            },
            child: (state.contacts.isNotEmpty)
                ? ListView.builder(
                    controller: widget.controllerScroll,
                    padding: const EdgeInsets.only(top: 10.0),
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      if (index == state.contacts.length) {
                        if (state.canLoadmore) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0),
                            child: Align(
                                alignment: Alignment.center,
                                child: CircularProgressIndicator(
                                  color: kThemeApp,
                                )),
                          );
                        } else {
                          return Container(
                              padding: const EdgeInsets.all(10.0),
                              alignment: Alignment.center,
                              child: const Text(
                                'No more ticket to load!',
                                style: TextStyle(
                                    fontSize: 14.0, color: Colors.black54),
                              ));
                        }
                      }
                      return InkWell(
                        onTap: () {
                          Navigator.pushNamed(
                              context, RoutePaths.screen_inforContact,
                              arguments: ArgInforContact(helper,
                                  contact: state.contact,
                                  id: state.contacts[index].id));
                          context
                              .read<TicketsCubit>()
                              .changeIdcontact(state.contacts[index].id);
                        },
                        child: ItemContact(
                          name: state.contacts[index].fullname,
                          phone: state.contacts[index].phone.isEmpty
                              ? "No phone"
                              : state.contacts[index].phone,
                          email: state.contacts[index].email == ""
                              ? "No email"
                              : state.contacts[index].email.toString(),
                          date: state.contacts[index].dateupdate,
                        ),
                      );
                    },
                    itemCount: state.contacts.length + 1,
                  )
                : EmptyDataWidget(),
          ),
          // if (state.status == StateStatusContact.loading)
          //   LoadingWidget(title: AppString.textLoadingWait)
        ]);
      },
    );
  }

  @override
  void callStateChanged(Call call, CallState state) {
    //NO OP
  }

  @override
  void transportStateChanged(TransportState state) {}

  @override
  void onNewMessage(SIPMessageRequest msg) {
    // NO OP
  }

  @override
  void onNewNotify(Notify ntf) {
    // NO OP
  }
}
