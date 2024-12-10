import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:midesk/bloc/home/home_cubit.dart';
import 'package:midesk/bloc/home/home_state.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_new_ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_ticket_screen.dart';
import 'package:midesk/screen/home_screen/export_home.dart';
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
import '../../../../model/home/contacts/contacts.dart';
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
  final myFocusNode = FocusNode();
  // final Authorize authorize = Authorize();
  TextEditingController _controller = TextEditingController();
  final TextEditingController _controllerSearchMerge = TextEditingController();
  final ScrollController mergeScrollController = ScrollController();
  @override
  void initState() {
    // authorize.init(locator.get<UserLocator>().getUserMap());
    _controller = TextEditingController();
    _cubit = BlocProvider.of<ContactsCubit>(context);
    _cubit.fetchContacts();
    super.initState();
    widget.scrollController?.addListener(_scrollListener);
    mergeScrollController.addListener(_scrollListenerMerge);
  }

  Icon actionIcon = const Icon(Icons.search, color: Colors.white);
  Widget appBarTitle = Text(locateCurrent == 'vi' ? "Liên hệ" : AppString.textContact);
  bool? isVisibi;
  void onSearch() {
    print('get search from keyword: ${_controller.text}');
    widget.scrollController!.animateTo(0.0, duration: 200.ms, curve: Curves.bounceIn);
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

  void _scrollListenerMerge() {
    if (mounted) {
      if (mergeScrollController.position.pixels == mergeScrollController.position.maxScrollExtent) {
        print('Pixel ${mergeScrollController.position.pixels}');
        print('maxScrollExtent ${mergeScrollController.position.maxScrollExtent}');
        _cubit.searchMerge(_controllerSearchMerge.text, isLoadMore: true);
      }
    }
  }

  @override
  void dispose() {
    _controller.removeListener(onSearch);
    // widget.controllerScroll?.removeListener(_scrollListener);
    super.dispose();
  }

  DataContacts? isSelectContact;
  @override
  Widget build(BuildContext context) {
    SizeScreen().init(context);
    return BlocBuilder<ContactsCubit, ContactsState>(
      builder: (context, state) {
        return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(elevation: 0, title: appBarTitle, centerTitle: true, leadingWidth: 54, actions: <Widget>[
              IconButton(
                  icon: actionIcon,
                  onPressed: () {
                    setState(() {
                      if (actionIcon.icon == Icons.search) {
                        actionIcon = const Icon(Icons.close);
                        appBarTitle = TextField(
                            focusNode: myFocusNode,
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
                                    myFocusNode.unfocus();
                                  },
                                  color: Colors.white,
                                ),
                                hintText: translation(context).search,
                                contentPadding: const EdgeInsets.fromLTRB(0, 15.0, 0, 0),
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
                  }),
              if (isSelectItem)
                IconButton(
                    icon: const Icon(Icons.more_vert),
                    onPressed: () {
                      if (state.contactsMerge.length < 2) {
                        MySnackBar.showSnackBar(context, title: 'Vui lòng chọn ít nhất hai liên hệ.', color: kredAccent);
                      } else {
                        dialogMergeContact(context).whenComplete(() => setState(() {
                              isSelectContact = null;
                              _controllerSearchMerge.clear();
                            }));
                      }
                    }).animate().fadeIn(duration: 500.ms).then(),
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
      },
    );
  }

  Future<dynamic> dialogMergeContact(BuildContext context) {
    return showDialog(
        context: context,
        useRootNavigator: false, //Dialog
        builder: (context) => BlocProvider.value(
              value: _cubit,
              child: Center(child: BlocBuilder<ContactsCubit, ContactsState>(
                builder: (context, state) {
                  return StatefulBuilder(
                      builder: (context, setState) => AlertDialog(
                              actions: [
                                TextButton(
                                    child: Text(translation(context).merge),
                                    onPressed: () {
                                      if (state.contactsMerge.length < 2 || isSelectContact == null) return;
                                      showDialog(
                                          context: context,
                                          builder: (context) => Container(
                                              margin: const EdgeInsets.all(14.0),
                                              child: AlertDialog(
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                                  title: const Text('Gộp liên hệ'),
                                                  content: const Text('Bạn có chắc chắn sẽ gộp liên hệ đã chọn không?'),
                                                  actions: [
                                                    TextButton(
                                                        onPressed: () {
                                                          if (isSelectContact != null) {
                                                            List<String> idList = [];
                                                            for (var item in state.contactsMerge) {
                                                              idList.add("${item.id}");
                                                            }
                                                            _cubit.mergeContact(mainID: "${isSelectContact!.id}", subID: idList).then((value) {
                                                              setState(() {
                                                                isSelectItem = false;
                                                                selectedItem = {};
                                                              });
                                                              Navigator.pop(context);
                                                              Navigator.pop(context);
                                                              if (value == false) return;
                                                              _cubit.fetchContacts();
                                                              MySnackBar.showSnackBar(context, title: "Gộp liên hệ thành công !", color: kThemeApp);
                                                            });
                                                          }
                                                        },
                                                        child: const Text("OK")),
                                                    TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL"))
                                                  ])));
                                    }),
                                TextButton(child: Text(translation(context).cancel), onPressed: () => MyNavigator.pop(context))
                              ],
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                              title: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text("Gộp liên hệ"),
                                  const SizedBox(height: 15.0),
                                  TextFormField(
                                    onFieldSubmitted: (data) => _cubit.searchMerge(_controllerSearchMerge.text),
                                    controller: _controllerSearchMerge,
                                    decoration: InputDecoration(
                                        isDense: true,
                                        suffixIcon: _controllerSearchMerge.text.isNotEmpty
                                            ? IconButton(
                                                onPressed: () {
                                                  setState(() => _controllerSearchMerge.text = '');
                                                  _cubit.resetMerge();
                                                },
                                                icon: const Icon(Icons.highlight_remove_rounded))
                                            : null,
                                        prefixIcon: IconButton(
                                            splashRadius: 20,
                                            onPressed: () {
                                              if (_controllerSearchMerge.text.isNotEmpty) {
                                                _cubit.searchMerge(_controllerSearchMerge.text);
                                              }
                                            },
                                            icon: const Icon(Icons.search)),
                                        hintText: translation(context).search,
                                        border:
                                            OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(width: 0.5))),
                                  )
                                ],
                              ),
                              content: Column(mainAxisSize: MainAxisSize.min, children: [
                                Flexible(
                                    child: SizedBox(
                                        height: 250,
                                        width: 300,
                                        child: Scrollbar(
                                            controller: mergeScrollController,
                                            thumbVisibility: true,
                                            child: ListView.builder(
                                                controller: mergeScrollController,
                                                itemCount: _controllerSearchMerge.text.isNotEmpty
                                                    ? state.listSearchMerge.length
                                                    : state.contactsMerge.length,
                                                itemBuilder: (context, item) {
                                                  var index = _controllerSearchMerge.text.isNotEmpty
                                                      ? state.listSearchMerge[item]
                                                      : state.contactsMerge[item];
                                                  if (_controllerSearchMerge.text.isEmpty) {
                                                    selectedItem[state.contactsMerge[item]] = selectedItem[state.contactsMerge[item]] ?? false;
                                                  }
                                                  return (state.contactsMerge.isEmpty)
                                                      ? EmptyData()
                                                      : ClipRect(
                                                          child: Slidable(
                                                              enabled: _controllerSearchMerge.text.isEmpty,
                                                              endActionPane: ActionPane(motion: const ScrollMotion(), extentRatio: 0.3, children: [
                                                                SlidableAction(
                                                                    onPressed: (context) async {
                                                                      var dd =
                                                                          _cubit.removeMerge(index, isSelectContact ?? const DataContacts.empty());
                                                                      if (dd) setState(() => isSelectContact = null);
                                                                      removeItemMerge(state, index, setState);
                                                                    },
                                                                    backgroundColor: Colors.redAccent,
                                                                    foregroundColor: Colors.white,
                                                                    borderRadius: BorderRadius.circular(14.0),
                                                                    icon: Icons.highlight_remove_rounded,
                                                                    label: translation(context).delete)
                                                              ]),
                                                              child: InkWell(
                                                                  onTap: _controllerSearchMerge.text.isNotEmpty
                                                                      ? () {
                                                                          handleAddItemMerge(state, index, setState);
                                                                          _cubit.addItemMerge(index);
                                                                          setState(() => _controllerSearchMerge.clear());
                                                                          _cubit.resetMerge();
                                                                        }
                                                                      : () {
                                                                          print("abc");
                                                                        },
                                                                  child: Padding(
                                                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                                                                      child: Row(children: [
                                                                        CircleAvatar(
                                                                            child: ClipOval(child: Image.asset('assets/images/userunknow.png'))),
                                                                        const SizedBox(width: 10),
                                                                        Expanded(
                                                                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                                                          if (index.fullname.isNotEmpty)
                                                                            Text(index.fullname,
                                                                                style: Theme.of(context)
                                                                                    .textTheme
                                                                                    .titleMedium
                                                                                    ?.copyWith(fontWeight: FontWeight.w500)),
                                                                          if (index.email.isNotEmpty)
                                                                            Text(index.email, style: Theme.of(context).textTheme.bodyMedium),
                                                                          if (index.phone.isNotEmpty)
                                                                            Text(index.phone, style: Theme.of(context).textTheme.bodyMedium)
                                                                        ])),
                                                                        Checkbox(
                                                                            value: isSelectContact == index,
                                                                            onChanged: (data) {
                                                                              setState(() => isSelectContact = index);
                                                                              if (_controllerSearchMerge.text.isNotEmpty) {
                                                                                handleAddItemMerge(state, index, setState);
                                                                                _cubit.addItemMerge(index);
                                                                                setState(() => _controllerSearchMerge.clear());
                                                                                _cubit.resetMerge();
                                                                              }
                                                                            })
                                                                      ])))));
                                                })))),
                                AnimatedOpacity(
                                  duration: const Duration(milliseconds: 400),
                                  opacity: isSelectContact == null ? 1.0 : 0.0,
                                  child: const Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text("*Vui lòng chọn liên hệ chính", style: TextStyle(fontSize: 12, color: Colors.red))),
                                ),
                                AnimatedOpacity(
                                    duration: const Duration(milliseconds: 400),
                                    opacity: state.contactsMerge.length < 2 ? 1.0 : 0.0,
                                    child: const Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text("*Vui lòng chọn ít nhất 2 liên hệ", style: TextStyle(fontSize: 12, color: Colors.red))))
                              ])));
                },
              )),
            ));
  }

  void handleAddItemMerge(ContactsState state, DataContacts index, StateSetter setState) {
    for (int it = 0; it < state.contacts.length; it++) {
      if (state.contacts[it].id == index.id) {
      } else {
        Map<DataContacts, bool> data = {index: true};
        selectedItem.addAll(data);
      }
    }
  }

  void removeItemMerge(ContactsState state, DataContacts index, StateSetter setState) {
    for (int it = 0; it < state.contacts.length; it++) {
      if (state.contacts[it].id == index.id) {
        setState(() => selectedItem[state.contacts[it]] = !selectedItem[state.contacts[it]]!);
      }
    }
  }

  Map<DataContacts, bool> selectedItem = {};
  bool isSelectItem = false;
  Widget itemLoaded() {
    return BlocBuilder<ContactsCubit, ContactsState>(builder: (context, state) {
      return Stack(children: [
        RefreshIndicator(
            onRefresh: () async {
              _cubit.fetchContacts(refresh: true);
              setState(() {
                _controller.clear();
                actionIcon = const Icon(Icons.search);
                appBarTitle = Text(translation(context).contact);
                isSelectItem = false;
                selectedItem = {};
              });
            },
            child: Column(
              children: [
                (state.contacts.isNotEmpty)
                    ? Expanded(
                        child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                            controller: widget.scrollController,
                            padding: const EdgeInsets.only(top: 10.0),
                            shrinkWrap: true,
                            itemCount: state.contacts.length + 1,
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
                                      child:
                                          Text(translation(context).noContactToLoad, style: const TextStyle(fontSize: 14.0, color: Colors.black54)));
                                }
                              }
                              selectedItem[state.contacts[index]] = selectedItem[state.contacts[index]] ?? false;
                              bool? isSelected = selectedItem[state.contacts[index]] ?? true;
                              for (var item in selectedItem.entries) {
                                if (item.value == true) {
                                  if (state.contacts[index].fullname == item.key.fullname) {
                                    print('equal name ${state.contacts[index].fullname}');
                                  }
                                }
                              }
                              return InkWell(
                                  onLongPress: () {
                                    //reset list contact
                                    _cubit.clearContactsMerge();

                                    setState(() {
                                      selectedItem = {};
                                      isSelectItem = false;

                                      selectedItem[state.contacts[index]] = !isSelected;

                                      isSelectItem = selectedItem.containsValue(true);
                                    });
                                    _cubit.getListId(state.contacts[index]);
                                    print("Longpress :: ${selectedItem.entries.length}");
                                  },
                                  onTap: () async {
                                    if (isSelectItem) {
                                      setState(() {
                                        selectedItem[state.contacts[index]] = !isSelected;
                                        isSelectItem = selectedItem.containsValue(true);
                                        _cubit.getListId(state.contacts[index]);
                                      });
                                      print("Longpress2 :: ${selectedItem.entries.length}");
                                    } else {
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
                                    }
                                  },
                                  child: ItemContact(
                                      isSelected: isSelected,
                                      name: state.contacts[index].fullname,
                                      phone: state.contacts[index].phone.isEmpty ? "No phone" : state.contacts[index].phone,
                                      email: state.contacts[index].email.toString(),
                                      date: state.contacts[index].datecreate));
                            }),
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
