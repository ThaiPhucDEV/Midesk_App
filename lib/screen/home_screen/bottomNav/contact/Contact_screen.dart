import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/home/home_cubit.dart';
import 'package:midesk/bloc/home/home_state.dart';
import 'package:midesk/utils/accessories/size/scale_size.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import 'package:midesk/utils/components/text_customize.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/item_customer/item_contact.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/screen_profile.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/component/shimmer.dart';
import 'package:midesk/screen/navigation/router.dart';
import 'package:midesk/utils/funtion_common.dart';
import '../../../../bloc/contact_bloc/cubit/contact_cubit.dart';
import '../../../../lang/l10n/language_constant.dart';
import '../../../../main.dart';
import '../../../../service/call_service.dart';
import '../../../../service/libs/auths/authorize.dart';
import '../../../../utils/components/item_loading.dart';
import '../../../../utils/app_string.dart';
import '../../../../utils/components/widgets/widget_emptydata.dart';
import '../../../../utils/my_navigator.dart';
import '../../../../utils/translateError.dart';
import '../../../call_out/screen_call_out.dart';
import '../../../navigation/Argument/agrument.dart';

class ContactScreen extends StatefulWidget {
  ContactScreen({Key? key, this.scrollController}) : super(key: key);

  ScrollController? scrollController;
  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  late ContactsCubit _cubit;
  // final Authorize authorize = Authorize();
  TextEditingController _controller = TextEditingController();
  @override
  void initState() {
    // authorize.init(locator.get<UserLocator>().getUserMap());
    _controller = TextEditingController();
    _cubit = BlocProvider.of<ContactsCubit>(context);
    _cubit.fetchContacts();
    super.initState();
    widget.scrollController?.addListener(_scrollListener);
  }

  Icon actionIcon = const Icon(Icons.search, color: Colors.white);
  Widget appBarTitle = Text(locateCurrent == 'vi' ? "Liên hệ" : AppString.textContact);
  bool? isVisibi;
  void onSearch() {
    print('get search from keyword: ${_controller.text}');
    _cubit.searchContactsCubit(data: _controller.text);
  }

  void _scrollListener() {
    if (mounted) {
      if (widget.scrollController?.position.pixels == widget.scrollController?.position.maxScrollExtent) {
        print('Pixel ${widget.scrollController?.position.pixels}');
        print('maxScrollExtent ${widget.scrollController?.position.maxScrollExtent}');
        _cubit.loadMoreContacts(_controller.text);
      }
    }
  }

  @override
  void dispose() {
    _controller.removeListener(onSearch);
    // widget.controllerScroll?.removeListener(_scrollListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeScreen().init(context);
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(elevation: 0, title: appBarTitle, centerTitle: true, leadingWidth: 54, actions: <Widget>[
          IconButton(
              icon: actionIcon,
              onPressed: () {
                setState(() {
                  if (this.actionIcon.icon == Icons.search) {
                    this.actionIcon = const Icon(Icons.close);
                    this.appBarTitle = TextField(
                        onSubmitted: (value) {
                          onSearch();
                        },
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
                            hintText: translation(context).search,
                            contentPadding: EdgeInsets.fromLTRB(0, 15.0, 0, 0),
                            hintStyle: const TextStyle(color: Colors.white),
                            enabledBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.white),
                            ),
                            focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white))));
                  } else {
                    actionIcon = const Icon(Icons.search);
                    appBarTitle = Text(translation(context).contact);
                    _controller.text = "";
                    _cubit.fetchContacts(refresh: true);
                    // widget.scrollController?.animateTo(0, duration: const Duration(milliseconds: 1000), curve: Curves.easeInOut);
                  }
                });
              })
        ]),
        floatingActionButton: Authorize().IsAdd('contact')
            ? BlocBuilder<HomeCubit, HomeState>(
                builder: (context, state) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (state.activeCall)
                        if (CallService.getInfoSip()?.extension != null)
                          FloatingActionButton(
                            heroTag: "btn1",
                            backgroundColor: Colors.green,
                            onPressed: () => MyNavigator.pushScreen(context, ScreenCallOut()),
                            child: const Icon(Icons.call),
                          ),
                      Padding(
                        padding: const EdgeInsets.only(top: 10.0),
                        child: FloatingActionButton(
                            backgroundColor: Colors.green,
                            onPressed: () {
                              Navigator.of(context).pushNamed(RoutePaths.screen_NewContact).whenComplete(() => _cubit.fetchContacts());
                            },
                            child: const Icon(Icons.add)),
                      ),
                    ],
                  );
                },
              )
            : null,
        body: BlocConsumer<ContactsCubit, ContactsState>(listener: (context, state) {
          if (state.status == StateContact.handleStatusCode || state.status == StateContact.noInternet) {
            showDialog(
              context: context,
              builder: (context) {
                return Container(
                    color: Colors.black.withOpacity(0.2),
                    child: CupertinoAlertDialog(
                        title: Text(FunctionCommon.getAlert(state.message)),
                        content: Text(TranslateError.changeLanguageError(state.message)),
                        actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK'))]));
              },
            );
          }
          // if (state.status == StateContact.timeOutRequest) {
          //   // showDialog(
          //   //     context: context,
          //   //     builder: (context) => const AlertDialog(
          //   //           title: Text('tiomout'),
          //   //         ));
          // }
        }, builder: (context, state) {
          return SafeArea(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
            Expanded(child: BlocBuilder<ContactsCubit, ContactsState>(builder: (context, state) {
              print('state of contacts ${state.status}');
              if (state.status == StateContact.loading) {
                // return ItemLoading();
                return LoadingShimmer.loadingShimmer(type: TypeLoading.contact);
              }
              // if (state.status == StateContact.success) {
              //   // if (state.status == StateContact.success ||
              //   //     state.status == StateContact.handleStatusCode ||
              //   //     state.status == StateContact.failure ||
              //   //     state.status == StateContact.loadingSearch) {
              //   return Text(state.message);
              // }
              else {
                return itemLoaded();
              }
              // }
              // return LoadingShimmer.loadingShimmer(type: TypeLoading.contact);

              //// return Column(
              ////   children: [
              // //     Expanded(
              ////         child: LoadingShimmer.loadingShimmer(
              ////             type: TypeLoading.contact)),
              ////     Expanded(child: itemLoaded())
              ////  ],
              //// );
            }))
          ]));
        }));
  }

  Widget itemLoaded() {
    return BlocBuilder<ContactsCubit, ContactsState>(builder: (context, state) {
      return Stack(children: [
        RefreshIndicator(
            onRefresh: () async {
              _cubit.fetchContacts(refresh: true);
            },
            child: Column(
              children: [
                (state.contacts.isNotEmpty)
                    ? Expanded(
                        child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            controller: widget.scrollController,
                            padding: const EdgeInsets.only(top: 10.0),
                            shrinkWrap: true,
                            itemBuilder: (context, index) {
                              if (index == state.contacts.length) {
                                if (state.canLoadmore) {
                                  return const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 8.0),
                                      child: Align(alignment: Alignment.center, child: CircularProgressIndicator(color: kThemeApp)));
                                } else {
                                  return Container(
                                      padding: const EdgeInsets.all(10.0),
                                      alignment: Alignment.center,
                                      child: Text(translation(context).noContactToLoad, style: TextStyle(fontSize: 14.0, color: Colors.black54)));
                                }
                              }
                              return InkWell(
                                  onLongPress: () {
                                    print("Longpress");
                                  },
                                  onTap: () async {
                                    await Navigator.pushNamed(context, RoutePaths.screen_inforContact,
                                            arguments: ArgInforContact(id: state.contacts[index].id, tContact: TypeContact.fromMain))
                                        .then((value) {
                                      _controller.text = "";
                                      if (value == false) {
                                        _cubit.fetchContacts(refresh: true);
                                        context.read<TicketsCubit>().onUpdateIdContact(state.contacts[index].id);
                                        return;
                                      }
                                    });
                                    if (!context.mounted) return;
                                  },
                                  child: ItemContact(
                                      name: state.contacts[index].fullname,
                                      phone: state.contacts[index].phone.isEmpty ? "No phone" : state.contacts[index].phone,
                                      email: state.contacts[index].email.toString(),
                                      date: state.contacts[index].datecreate));
                            },
                            itemCount: state.contacts.length + 1),
                      )
                    : Expanded(
                        child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                              height: MediaQuery.of(context).size.height - 260.0,
                              child: Column(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [const SizedBox(), EmptyData(), const SizedBox()]))
                        ],
                      ))
              ],
            )),
        if (state.status == StateContact.failure)
          Visibility(
            visible: state.isVisib,
            child: Container(
              color: Colors.black26.withOpacity(0.2),
              child: CupertinoAlertDialog(
                actions: [
                  TextButton(
                      onPressed: () {
                        _cubit.dismissDialog();
                      },
                      child: const Text("OK"))
                ],
                title: Text(TranslateError.changeLanguageError(state.message),
                    style: TextStyleCustom.dynamicLightTextStyle(
                      fontSize: 13,
                    )),
              ),
            ),
          ),
        if (state.status == StateContact.loadingSearch) LoadingWidget(title: translation(context).searching)

        // if (state.status == StateStatusContact.loading)
        //   LoadingWidget(title: AppString.textLoadingWait)
      ]);
    });
  }
}
