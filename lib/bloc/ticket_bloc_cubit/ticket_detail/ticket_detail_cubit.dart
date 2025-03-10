import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/main.dart';
import 'package:midesk/model/home/ticket/ticket/ticket_model.dart' as mod;
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/repositories/seemore_repository.dart';
import 'package:midesk/repositories/ticket_repository.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import 'package:midesk/service/status_network/network_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../model/home/contacts/contacts.dart';
import '../../../model/home/contacts/ticket_contact.dart';
import '../../../model/home/ticket/new_ticket/department.dart';
import '../../../model/home/ticket/ticket/category.dart';
import '../../../model/home/ticket/ticket/event_ticket.dart';
import '../../../model/home/ticket/ticket/item_event.dart';
import '../../../model/home/ticket/ticket/macros.dart';
import '../../../model/home/ticket/ticket/tags.dart';
import '../../../model/home/ticket/ticket/ticket_socket.dart';
import '../../../model/home/ticket/ticket/tickets.dart';
import '../../../model/user/user_locator.dart';
import '../../../screen/home_screen/home_screen.dart';
import '../../../service/file_local_txt/read_write_category.dart';
import '../../../service/file_local_txt/read_write_label.dart';
import '../../../service/file_local_txt/read_write_tag.dart';
import '../../../service/service_singleton.dart';
import '../../../service/socket/socket_service_chat.dart';
import '../../../utils/app_string.dart';
import '../../../utils/components/widgets/advanced_search.dart';
import '../../../utils/components/widgets/nested_menu_dialog.dart';

part 'ticket_detail_state.dart';

class TicketDetailCubit extends Cubit<TicketDetailState> {
  late SocketChat socketChat;
  final TicketRepository ticketRepo;
  final SeemoreRepository seemoreRepo;
  static bool isRegistered = false;
  Timer? _debounce;
  int ticketId = 0;

  TicketDetailCubit(this.ticketRepo, this.seemoreRepo, this.socketChat) : super(TicketDetailState()) {
    print('init initSocketChat Detail Cubit');

    initSocketChat();
  }
  bool _isDisposed = false;

  //this function will close emit state
  disposeState(bool data) {
    _isDisposed = data;
    print("close dispose $_isDisposed");
  }

//init service socket
  void initSocketChat() {
    socketChat.connect();
    socketChat.removeTicket((data) {
      if (data['ticketid'][0] == state.ticket.id.toString()) {
        if (_debounce?.isActive ?? false) _debounce?.cancel();
        _debounce = Timer(const Duration(milliseconds: 1000), () {
          emit(state.copyWith(ticketStatus: StatusDetail.removeFromServer));
          print('removeFromServer');
          // do something with query
        });
      }
    });
    socketChat.openTicket((p0) {
      /////handle update when call
      print("open ticket DETAIL $p0");
      // int id = 7638;
      int id = p0['id'];
      print('ticket id called $id');
      String room = p0['room'];
      emit(state.copyWith(idTicketCalled: '$id', roomCalled: room));
    });
    socketChat.handleListentView(
      (p0) {
        if (_isDisposed) return;
        if (p0['data']['ticket_id'] == state.ticket.id.toString()) {
          if (p0['type'] == 'add') {
            // if (p0['view'].values.length > 1) {
            if (p0['view'] != null) {
              emit(state.copyWith(ticketStatus: StatusDetail.success, isView: true, dataIsView: [p0['view'].values.toString()]));
            }
            // else
            // {
            //   emit(state.copyWith(isView: true, dataIsView: [p0['fullname'].toString()]));
            // }
            // } else if (p0['view'].values.length == 1 || p0['view'].values.toString().isEmpty) {
            //   emit(state.copyWith(isView: false));
            // }
          } else if (p0['type'] == 'remove') {
            emit(state.copyWith(ticketStatus: StatusDetail.success, isView: true, dataIsView: [p0['view'].values.toString()]));
            // if (p0['view'].values.length > 1) {
            //   emit(state.copyWith(dataIsView: [p0['view'].values.toString()]));
            // } else if (p0['view'].values.length <= 1) {
            //   emit(state.copyWith(isView: false));
            // }
          }
        }
      },
    );
    //listen event called ,when called -> fetch api update ticket detail + local
    socketChat.handleUpdate(
      (data) {
        if (_isDisposed) return;
        var input = jsonDecode(data[0]['content']);
        log('data[0] ${data[0]}');
        ticketId = data[0]['ticket_id'];

        if (input['from'] == null) {
          // var rs = Content.fromJson(input);
          // String idAccount = "${locator.get<UserLocator>().getId()}";
          //
          // print('type id :: ${rs.createby.id is int}');
          // String getIdRequester = rs.createby.id is int ? "${rs.createby.id}" : "${rs.createby.id}";
          // print('getID:: $getIdRequester change $idAccount ');

          if (ticketId == state.ticket.id && !updateByMySelf) {
            //&& getIdRequester != idAccount
            emit(state.copyWith(checkLoad: true, ticketStatus: StatusDetail.success));
          }
        } else {
          var rs = ContentCall.fromJson(input);
          int idAccount = locator.get<UserLocator>().getId();

          if (ticketId == state.ticket.id && idAccount != rs.createby.id) {
            emit(state.copyWith(checkLoad: true, ticketStatus: StatusDetail.success));
          } else {
            fetchTicket(id: state.ticket.id.toString());
          }
        }
      },
    );
    socketChat.listenOn(
      (p0) => log('data from namtest $p0'),
    );
  }

  initAddView() {
    var user = locator.get<UserLocator>().getUser().data_user;
    socketChat.handleViewAdd({
      "user_id": "${user.agent_id}",
      "fullname": user.fullname,
      "ticket_id": "${state.ticket.id}",
      "room": 'room_${locator.get<UserLocator>().getGroupId()}',
      "type": "add",
    });
  }

// action restore
  onRestoreTicket() {
    String idUser = locator.get<UserLocator>().getId().toString();
    String groupid = locator.get<UserLocator>().getGroupId().toString();
    socketChat.onSendRestore(idUser, state.ticket.id.toString(), groupid);
  }

// reset all state changed of ticket
  resetChangeState() {
    emit(state.copyWith(
        ticketStatus: StatusDetail.success,
        changeSubject: false,
        changeStatus: false,
        changePriority: false,
        changeAssign: false,
        changeRequester: false,
        changeReply: false,
        changeFiles: false,
        changeCategory: false));
  }

// count number changed
  int countChanges() {
    int count = 0;
    List<bool> list = [
      state.changeSubject,
      state.changeStatus,
      state.changePriority,
      state.changeAssign,
      state.changeRequester,
      state.changeCategory,
      state.changeReply,
      state.changeFiles,
    ];
    for (var item in list) {
      if (item) {
        count = count + 1;
      }
    }
    print('sum counted $count');
    return count;
  }

// notify network (disconnect,connected)
  void notifyChangeNetwork() {
    if (MyApp.network == NetworkStatus.connect) {
      if (state.ticket.ticketId.contains("*")) {
        emit(state.copyWith(ticketStatus: StatusDetail.reconnect, mess: 'change status internet'));
      }
    }
  }

  Future<String?> _getDeviceName() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      // import 'dart:io'
      var iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.name;
    } else if (Platform.isAndroid) {
      var androidDeviceInfo = await deviceInfo.androidInfo;
      return androidDeviceInfo.device;
    }
    return null;
  }

  isRegisterToServer(bool data) async {
    SharedPreferences share = await SharedPreferences.getInstance();
    isRegistered = data;
    emit(state.copyWith(isRegistrantionSuccess: state.isRegistrantionSuccess = data));
    share.setBool('isTurnOn', data);
    bool oldData = share.getBool('isTurnOn') ?? false;
    print('data from state ==>Server<== SharePreferences $oldData');
  }

//close alert load
  closeAlert() {
    emit(state.copyWith(ticketStatus: StatusDetail.success, checkLoad: false));
  }

//action alert update
  actionAlertUpdate(String id) {
    fetchTicket(id: id);
  }

//init service socket
  initSocketTicket(int data) async {
    emit(state.copyWith(ticket: state.ticket.copyWith(id: data)));
  }

  //close socket
  closeSocket() async {
    var user = locator.get<UserLocator>().getUser().data_user;
    await socketChat.handleViewRemove({
      "user_id": "${user.agent_id}",
      "fullname": user.fullname,
      "ticket_id": "${state.ticket.id}",
      "room": 'room_${locator.get<UserLocator>().getGroupId()}',
      "type": "remove",
    });
    // socketChat.dispose();
  }

//get list event
  Future<void> fetchListEvent(String idTicket, {String? filter}) async {
    if (filter != null) {
      emit(state.copyWith(ticketStatus: StatusDetail.success, loadingEvent: true));
    }
    final data = await ticketRepo.fetchListEventRepo(idTicket, filter: filter);
    state.sumEvents = state.events.eventTicket.length;
    emit(state.copyWith(
        ticketStatus: StatusDetail.success,
        sumEvents: int.tryParse(state.events.totalEvent.total) ?? 0,
        mess: 'fetch event',
        events: data,
        loadingEvent: false));
  }

//get list event
  Future<void> fetchEventForm() async {
    //{{url}}api/v3/eventTicket/6976
    final data = await ticketRepo.fetchEventFormRepo();
    print('event form ${data.runtimeType}');
    emit(state.copyWith(ticketStatus: StatusDetail.success, eventForms: data, loadingEvent: false));
  }

//change Selected event
  changeSelectEvent({EventTicket event = const EventTicket.empty()}) {
    emit(state.copyWith(ticketStatus: StatusDetail.success, selectedEvent: event));
    print('changed ${state.selectedEvent}');
  }

  //on , off mode create event
  onOffModeCreateEvent(bool value) {
    emit(state.copyWith(isModeAddEvent: value, mess: "on/off data "));
  }

//create new event ticket
  Future<void> createEvent(NewEvent data, {bool update = false, bool changeState = false}) async {
    try {
      await ticketRepo.createEventRepo(data, update: update, changeState: changeState);
      emit(state.copyWith(ticketStatus: StatusDetail.createSuccess, mess: 'Successfully'));
    } catch (e) {
      emit(state.copyWith(ticketStatus: StatusDetail.createFailed, mess: 'Create Failed'));
    }
  }

//delete event ticket
  Future<void> deleteEvent(String id) async {
    try {
      await ticketRepo.deleteEventRepo(id);
      emit(state.copyWith(
        ticketStatus: StatusDetail.deleteSuccess,
        mess: 'Successfully',
      ));
    } catch (e) {
      emit(state.copyWith(ticketStatus: StatusDetail.deleteFail, mess: 'Create Failed'));
    }
  }

//updateEventRepo event ticket
  Future<void> updateEvent(NewEvent data) async {
    final rs = await ticketRepo.updateEventRepo(data);
  }

//action create phone for contact
  createPhoneContact(String phone, int id) async {
    await ticketRepo.createPhoneContact(phone, id).then((value) {
      // emit(state.copyWith(ticketstatus: StatusDetail.createPhoneSuccess));
      emit(state.copyWith(
          ticketStatus: StatusDetail.createSuccess,
          mess: AppString.textCreateSuccess,
          ticket: state.ticket.copyWith(requesterInfo: state.ticket.requesterInfo.copyWith(phone: phone))));
      emit(state.copyWith(ticketStatus: StatusDetail.success));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(ticketStatus: StatusDetail.createFailed, mess: error));
      emit(state.copyWith(ticketStatus: StatusDetail.success));
    });
  }

//get list departments
  Future fetchDepartmentsCubit({String? name}) async {
    // emit(state.copyWith(ticketStatus: StatusDetail.loadedMacro));
    var data = await ticketRepo.fetchDepartmentsRepoNewTicket(name: name);
    List<Departments> dataJson = (data['data']['data'] as List).map((e) => Departments.fromJson(e)).toList();
    emit(state.copyWith(ticketStatus: StatusDetail.success, departments: dataJson));
    // emit(state.copyWith(ticketStatus: StatusDetail.success, departments: data, mess: 'test'));
  }

//change state loading
  setLoading(bool load) {
    emit(state.copyWith(loading: load));
  }

//get requesters
  Future fetchRequester() async {
    // emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    var data = await ticketRepo.fetchRequester();
    emit(state.copyWith(contacts: data, ticketStatus: StatusDetail.success, contactsCopy: data));
  }

  //get list parent-child of ticket
  Future fetchParentChild(int id) async {
    var data = await ticketRepo.fetchParentChild(id);
    emit(state.copyWith(tickestParent: data, ticketStatus: StatusDetail.success));
  }

//search contact
  Future searchContactsCubit({required String data}) async {
    emit(state.copyWith(ticketStatus: StatusDetail.success, mess: 'search contact'));
    await ticketRepo.searchContactsRepo(data).then((value) {
      emit(state.copyWith(ticketStatus: StatusDetail.success, contacts: value, mess: 'empty data'));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(ticketStatus: StatusDetail.failureSearch, mess: error));
    });
  }

//init value for cubit
  init(String id) async {
    await Future.wait([
      fetchTicket(id: id),
      fetchRequester(),
      // this.getCategorysCubit(),
      fetchDepartmentsCubit(),
    ]).then((value) {
      emit(state.copyWith(ticketStatus: StatusDetail.success));
    }).onError((error, stackTrace) {
      emit(state.copyWith(ticketStatus: StatusDetail.failure, mess: error.toString()));
    });
  }

// change id of label ticket
  changeIdLabel({int id = 0}) {
    emit(state.copyWith(idLabel: id));
  }

  /*
  _cubit
    //     .fetchTicket(id: widget.id.toString())
    //     .whenComplete(() {
    //       _cubit.fetchRequester();
    //     })
    //     .whenComplete(() => _cubit.getCategorysCubit())
    //     .whenComplete(() => _cubit.fetchDepartmentsCubit());
    // titleController.text = widget.titleTicket;
    // edittitleController.text = titleController.text;
    // _cubit.changeStateIsShowOption(false);
  */

  //init value for screen seemore
  initSeemore(String id) async {
    IsarService().getTicketDetail(int.parse(id)).then((valueIsar) async {
      if (valueIsar != const mod.Ticketdetail.empty()) {
        emit(state.copyWith(ticketStatus: StatusDetail.success, ticket: valueIsar, changeTag: false, changeLabel: false));
      } else {
        await fetchTicket(id: id, refresh: true).then((value) {
          emit(state.copyWith(ticketStatus: StatusDetail.success, changeTag: false, changeLabel: false));
        });
      }
    });
  }

  //Change requester information
  Future changeRequest({required mod.Ticketdetail ticket, int? idRequester, String? name}) async {
    emit(state.copyWith(
        ticket: ticket.copyWith(requesterInfo: ticket.requesterInfo.copyWith(fullname: name)),
        ticketStatus: StatusDetail.success,
        isSend: true,
        isSendRequester: true,
        idRequester: idRequester));
    bool change = state.originalTicket.requesterInfo.fullname != state.ticket.requesterInfo.fullname;
    emit(state.copyWith(ticketStatus: StatusDetail.success, changeRequester: change));
  }

  //change id of agent to request api
  Future changeIdAgent({int? idAgent}) async {
    emit(state.copyWith(ticketStatus: StatusDetail.success, idAgent: idAgent));
  }

  //ticket-detail

  //change id of Requester to request api
  changeIdRequester({int idRequest = 0}) {
    emit(state.copyWith(idRequester: idRequest));
  }

  //change name of assignee
  Future changeName({required mod.Ticketdetail ticket, String name = ''}) async {
    emit(state.copyWith(ticket: ticket.copyWith(getTicketAssign: ticket.getTicketAssign.copyWith(fullname: name))));
    bool change = state.ticket.getTicketAssign.fullname != state.originalTicket.getTicketAssign.fullname;

    emit(state.copyWith(
        ticketStatus: StatusDetail.success, changeAssign: change, idAgent: change ? state.idAgent : null, isSend: change ? true : false));
    print('ca2 ${state.isSend}');
    countChanges();
  }

// action send file to serve //submit file,img
  Future sendFileToServe(int id) async {
    List<XFile> value = state.files.toList();
    List<XFile> images = state.images;
    value.addAll(images);

    emit(state.copyWith(ticketStatus: StatusDetail.loadingImage, images: [], files: []));
    // await ticketRepo.uploadImage(dataImage, id).whenComplete(() async {
    print('POST IMAGE');
    return await ticketRepo.uploadFile(value, id).whenComplete(() async {
      emit(state.copyWith(isSendFile: false));
      mod.Ticketdetail data = await ticketRepo.fetchTicketDetail(id.toString());

      emit(state.copyWith(images: [], files: [], ticketStatus: StatusDetail.success, ticket: data));
    });
  }

//loading image
  loadingImages(List<XFile> imagePatch) async {
    var dataImage = state.images.toList();
    dataImage.addAll(imagePatch);
    emit(state.copyWith(images: dataImage, ticketStatus: StatusDetail.success, isSend: true, changeFiles: true));
    countChanges();
  }

//loading file
  loadingFile(List<XFile>? imagePatch) async {
    var dataImage = state.files.toList();
    dataImage.addAll(imagePatch!);
    emit(state.copyWith(isSendFile: true));
    emit(state.copyWith(files: dataImage, ticketStatus: StatusDetail.success, isSend: true, changeFiles: true));
  }

//loading image from camera
  loadingImageCamera({required XFile imagePatch}) async {
    var dataImage = state.images.toList();
    dataImage.add(imagePatch);
    emit(state.copyWith(images: dataImage, ticketStatus: StatusDetail.success, isSend: true, changeFiles: true));
    print(state.images);
  }

// fetch list agent from department
  Future fetchAgentByDepartmentsCubit({required int id}) async {
    emit(state.copyWith(mess: 'loading'));
    var data = await ticketRepo.fetchAgentByDepartmentRepo(id: id);
    emit(state.copyWith(ticketStatus: StatusDetail.success, agents: data, mess: ''));
  }

  // late bool dataSharedCall;
  //init share preferences
  initSharedPreferences() async {
    final share = await SharedPreferences.getInstance();
    bool oldData = share.getBool('isTurnOn') ?? false;
    print('old data SharedPreferences ' + oldData.toString());
    // dataSharedCall = oldData;
    return oldData;
  }

//get ticket of contact
  Future getTicketContact(int id) async {
    try {
      await ticketRepo.getTicketContact(id).then((value) {
        emit(state.copyWith(ticketStatus: StatusDetail.success, tickets: value, mergesCopy: value));
        int idTicket = state.ticket.id;
        List<Datas2> listLinks = state.tickets.dataLinks.toList();
        if (value != const Datas1.empty()) {
          listLinks.removeWhere((element) => element.id == idTicket);
          emit(state.copyWith(ticketStatus: StatusDetail.success, dataLinks: listLinks));
        } else {
          emit(state.copyWith(ticketStatus: StatusDetail.success, tickets: const Datas1.empty(), dataLinks: const []));
        }
      }).onError((String error, stackTrace) {
        print("EERORR $error");
        emit(state.copyWith(ticketStatus: StatusDetail.failure, mess: error));
      });
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

// search ticket merge
  void searchMergeTicket({String id = '', bool reset = false, String requester = '', bool isLink = false}) async {
    if (reset) {
      emit(state.copyWith(tickets: state.mergesCopy, isOpenSearch: false));
      if (isLink) {
        emit(state.copyWith(ticketStatus: StatusDetail.success, dataLinks: state.mergesCopy.data, isOpenSearch: false));
      }
    }
    if (isLink) {
      if (id != '') {
        try {
          await ticketRepo.searchMergeTicket(id: int.parse(id), requester: requester).then((value) {
            emit(state.copyWith(tickets: value));
            List<Datas2> listLinks = state.tickets.dataLinks.toList();
            emit(state.copyWith(ticketStatus: StatusDetail.success, dataLinks: listLinks));
          });
        } catch (e) {
          emit(state.copyWith(tickets: Datas1.empty(), ticketStatus: StatusDetail.success));
        }
      } else if (requester != '') {
        emit(state.copyWith(tickets: Datas1.empty()));
        await ticketRepo.searchMergeTicket(requester: requester).then((value) {
          emit(state.copyWith(tickets: value));
          List<Datas2> listLinks = state.tickets.dataLinks.toList();
          emit(state.copyWith(ticketStatus: StatusDetail.success, tickets: value, dataLinks: listLinks));
        });
      }
    } else {
      if (id != '') {
        emit(state.copyWith(tickets: Datas1.empty()));
        await ticketRepo.searchMergeTicket(id: int.parse(id), requester: requester).then((value) {
          emit(state.copyWith(ticketStatus: StatusDetail.success, tickets: value));
        });
      } else if (requester != '') {
        emit(state.copyWith(tickets: Datas1.empty()));
        await ticketRepo.searchMergeTicket(requester: requester).then((value) {
          emit(state.copyWith(ticketStatus: StatusDetail.success, tickets: value));
        });
      }
    }

    // emit(state.copyWith(ticketStatus: StatusDetail.success, checkItemMergeFirst: data));
  }

// refresh fist item merge
  refreshChangeFistItemMerge({bool data = false}) {
    emit(state.copyWith(ticketStatus: StatusDetail.success, checkItemMergeFirst: data));
  }

//reset data to merge
  resetMerge() {
    emit(state.copyWith(merges: []));
  }

//change item main of ticket when merge
  changeItemMainTicket(Datas2 data) {
    emit(state.copyWith(selected: data));
  }

// open search requester
  void openSearchRequester(bool data) {
    emit(state.copyWith(isOpenSearch: data, ticketStatus: StatusDetail.success));
  }

// handle logic action merge
  handleActionMerge(Datas2 indexs) {
    //List<Datas2> dataInt, Datas2 indexs, List<Datas2> value, TicketDetailState state
    var list = state.merges.toList();
    String idTicket = state.ticket.ticketId.replaceAll("#", "");
    int idTickets = int.parse(idTicket);
    if (list.isEmpty || !list.any((element) => element.id == indexs.id)) {
      list.add(indexs);
      alertSelectMerge(true);
      print('ID select add ${state.selected}');
      emit(state.copyWith(merges: list));
    } else {
      list.removeWhere((element) => element.id == indexs.id);
      if (state.selected == indexs) {
        state.selected = const Datas2.empty();
        print('ID select remove ${state.selected}');
      }
      emit(state.copyWith(merges: list));
    }
    state.merges = list;
    for (var i in list) {
      if (i.ticketId == idTickets) {
        state.selected = i;
        alertSelectMerge(true);
      }
    }
    print("ID list $list");

    // if (state.merges.contains(indexs)) {
    //   list.remove(indexs);
    //   if (state.selected == indexs) {
    //     state.selected = const Datas2.empty();
    //     // _cubit.alertSelectMerge(false);
    //   }
    //   print('ID select remove ${state.selected}');
    // } else {
    //   list.add(indexs);
    //   alertSelectMerge(true);
    //   print('ID select add ${state.selected}');
    // }
  }

  String idTicket = '';
// Get ticket show one
  Future fetchTicket({required String id, bool refresh = false}) async {
    idTicket = id;
    // emit(state.copyWith(ticketStatus: StatusDetail.loading));
    if (refresh == true) {
      emit(state.copyWith(ticketStatus: StatusDetail.loading));
    }
    if (state.checkLoad == true || refresh == false) {
      try {
        await ticketRepo.fetchTicketDetail(id).then((value) async {
          log('LOG fetchTicketDetail $value');
          await IsarService().saveTicketDetail(value);
          emit(state.copyWith(ticketStatus: StatusDetail.success, ticket: value, originalTicket: value));
          await getTicketContact(state.ticket.requester);
        });
      } on AppException catch (e) {
        tryCatchError(e);
      }
    } else {
      IsarService().getTicketDetail(int.parse(id)).then((valueIsar) async {
        // get data from isar and not null
        if (valueIsar != const mod.Ticketdetail.empty()) {
          print('abcs');
          // if (valueIsar.ticketId.contains('*')) {
          //   mod.GetTicketsCreator ss = valueIsar.getTicketsDetail.first.getTicketCreator.copyWith(fullname: 'hando');
          //   List<mod.GetTicketsDetail> ds = [mod.GetTicketsDetail(getTicketCreator: ss, audio: 'null', content: 'valueIsar.t')];
          //   emit(state.copyWith(
          //       ticketStatus: StatusDetail.success,
          //       ticket: valueIsar.copyWith(getTicketsDetail: [ds.first.copyWith(getTicketsCreator: ss)]),
          //       ticketCopy: valueIsar));
          // }
          emit(state.copyWith(ticketStatus: StatusDetail.success, ticket: valueIsar, originalTicket: valueIsar));
          //If disconnected, the disconnected warning will not be displayed-> do not call this function, will try to catch the error (showDialogError)
          // Future.delayed(const Duration(milliseconds: 500), () {
          //   ticketRepo.fetchTicketDetail(id).then((value) async {
          //     log('log detail $value');
          //     await IsarService().saveTicketDetail(value);
          //     emit(state.copyWith(ticketStatus: StatusDetail.success, ticket: value, originalTicket: value));
          //   });
          // });
          if (MyApp.network == NetworkStatus.connect) {
            await getTicketContact(state.ticket.requester);
          }
        } else {
          try {
            emit(state.copyWith(ticketStatus: StatusDetail.loading));
            await ticketRepo.fetchTicketDetail(id).then((value) async {
              log('log detail $value');
              await IsarService().saveTicketDetail(value);
              emit(state.copyWith(ticketStatus: StatusDetail.success, ticket: value, originalTicket: value));
              await getTicketContact(state.ticket.requester);
            });
          } on AppException catch (e) {
            tryCatchError(e);
            if (MyApp.network != NetworkStatus.connect) {
              emit(state.copyWith(ticketStatus: StatusDetail.noInternet, mess: "noInternet"));
            }
          }
          //     .onError((String error, stackTrace) {
          //   emit(state.copyWith(ticketStatus: StatusDetail.failure, mess: error));
          // });
        }
        // await getTicketContact(state.ticket.requester, state.ticket.id);
      });
      initDropdown();
    }
  }

  static bool isClick2Call = false;
  //check click to call ->update ticket if response 200
  Future click2Call(String phone) async {
    print('init isClick2Call $isClick2Call');
    String ticketId = state.ticket.id.toString();
    String extension = locator<UserLocator>().getUser().data_user.extension;
    try {
      await ticketRepo.click2Call(ticketId, extension, phone);
      isClick2Call = true;
    } on AppException catch (e) {
      isClick2Call = false;
      tryCatchError(e);
    }
  }

//try catch error , show error by status code
  void tryCatchError(AppException e) async {
    log('tryCatchError $e');
    if (e is NoInternet) {
      emit(state.copyWith(ticketStatus: StatusDetail.noInternet, mess: 'NoInternet'));
    }
    // if (e is NoInternet) {
    //   emit(state.copyWith(ticketStatus: StatusDetail.noInternet, mess: 'offlineNetwork'));
    // }
    else if (e is TimeOutException) {
      // fetchTicket(id: idTicket);
    } else if (e is PageNotFoundException) {
      emit(state.copyWith(ticketStatus: StatusDetail.handleByStatus, mess: 'PageNotFoundException'));
    } else if (e is ManyRequestException) {
      emit(state.copyWith(ticketStatus: StatusDetail.handleByStatus, mess: 'ManyRequestException'));
    } else if (e is UnauthorisedException) {
      emit(state.copyWith(ticketStatus: StatusDetail.handleByStatus, mess: 'UnauthorisedException'));
    } else if (e is BadRequestException) {
      if (e.message.toString().contains('Please closed child ticket')) {
        emit(state.copyWith(ticketStatus: StatusDetail.cannotSolvedTicketParent, mess: 'BadRequestException'));
      } else {
        emit(state.copyWith(ticketStatus: StatusDetail.handleByStatus, mess: 'BadRequestException'));
      }
    }
  }

  //reset data of macros
  resetMacros({bool reset = false}) {
    emit(state.copyWith(
      ticket: reset ? state.originalTicket : null,
      ticketStatus: StatusDetail.success, // selectedCategories: []
    ));
  }

  changeTitleMacros(String? title) {
    emit(state.copyWith(ticketStatus: StatusDetail.success, isSelected: title));
  }

//handle logic restore ticket
  Future restoreTicket(int id) async {
    emit(state.copyWith(ticketStatus: StatusDetail.loadingImage));
    await ticketRepo.reStoreTicketRepo(id).then((value) {
      if (value['status'].toString() == 'true') {
        emit(state.copyWith(ticketStatus: StatusDetail.reStoreSuccess));
        IsarService().deleteTicketDetail(id);
      } else if (value['status'].toString() == 'false') {
        emit(state.copyWith(ticketStatus: StatusDetail.failure, mess: state.mess));
      }
    }).onError((String error, stackTrace) {
      emit(state.copyWith(ticketStatus: StatusDetail.failure, mess: error));
    });
  }

//open or close show option
  void changeStateIsShowOption(bool isCheck) {
    emit(state.copyWith(isShowOption: isCheck));
  }

// show,hidden , count change of ticket
  isSend({bool reset = false, bool isRequester = false, bool isSend = false}) {
    if (isSend) {
      emit(state.copyWith(isSend: true, ticketStatus: StatusDetail.success, changeReply: true));
    }
    if (reset) {
      resetChangeState();
      emit(state.copyWith(isSend: false, ticket: state.originalTicket, mess: 'reset'));
    } else {
      emit(state.copyWith(isSend: countChanges() != 0, isSendRequester: isRequester, mess: 'count state change'));
    }
  }

  resetSend() => emit(state.copyWith(isSend: false));
// reset notify dot textfield reply
  void resetReply({bool reset = false}) {
    emit(state.copyWith(ticketStatus: StatusDetail.success, mess: 'reset change reply', changeReply: reset));
    countChanges();
  }

  clearSelectCategories() {
    emit(state.copyWith(ticketStatus: StatusDetail.success, selectedCategories: []));
  }

//change visible,open ,close Collapse
  Future openCollapse({bool payload = false}) async {
    emit(state.copyWith(isVisible: payload));
  }

//remove image in list
  removeImage({int index = 0, bool clear = false}) {
    if (clear) {
      emit(state.copyWith(ticketStatus: StatusDetail.success, images: [], changeFiles: false));
    }
    if (state.images.isNotEmpty) {
      var images = state.images.toList();
      images.removeAt(index);
      emit(state.copyWith(
        ticketStatus: StatusDetail.success,
        images: images,
        isSend: images.isEmpty ? false : true,
        changeFiles: images.isEmpty ? false : true,
      ));
      // countChanges();
    }
  }

  ///remove file in list
  removeFiles({int index = 0, bool clear = false}) {
    if (clear) {
      emit(state.copyWith(ticketStatus: StatusDetail.success, files: [], changeFiles: false));
    }
    if (state.files.isNotEmpty) {
      List<XFile> files = state.files;
      files.removeAt(index);
      emit(state.copyWith(
        files: files,
        ticketStatus: StatusDetail.success,
        isSend: files.isEmpty ? false : true,
        changeFiles: files.isEmpty ? false : true,
      ));
    }
  }

//handle action remove ticket
  Future removeTicket({required int id}) async {
    await IsarService().deleteDetailTicket(id);
    await ticketRepo.removeTicketRepo(id: id).then((value) async {
      print('================== removeTicket =================');
      print(value);
      if (value['status'] == true) {
        // await IsarService().updateDeleteTicket(id);
        // socketChat.connect();
        socketChat.sendRemoveTicket(
            createby: locator.get<UserLocator>().getId().toString(), groupid: locator.get<UserLocator>().getGroupId().toString(), ticketid: id);
        emit(state.copyWith(ticketStatus: StatusDetail.removeSuccess));
      }
    }).onError((String error, stackTrace) {
      emit(state.copyWith(ticketStatus: StatusDetail.failure, mess: error));
    });
  }

//change state from text to html
  changeTextFieldAnswer(String data, String dataType) {
    if (dataType.contains('public_reply_template')) {
      emit(state.copyWith(ticketStatus: StatusDetail.success, isAnswerText: false, changeReply: true));
    } else {
      if (data.isNotEmpty) {
        emit(state.copyWith(ticketStatus: StatusDetail.success, isAnswerText: true, changeReply: true));
      }
    }
    print('isAnswerText ${state.isAnswerText}');
    for (var i in state.macros) {
      if (i.macros.action.value == data) {
        return i.macros.answer;
      }
      emit(state.copyWith(ticketStatus: StatusDetail.success, isSend: true));
    }
  }

// update title of ticket
  Future changeTitle(String title, {bool change = false}) async {
    emit(state.copyWith(ticketStatus: StatusDetail.success, ticket: state.ticket.copyWith(title: title)));
    var original = state.originalTicket.title;
    var current = state.ticket.title;
    bool change = original != current;
    emit(state.copyWith(ticketStatus: StatusDetail.success, ticket: state.ticket.copyWith(title: title), changeSubject: change));
  }

  //classify comment
  Future classifyCommentCubit({required ClassifyComment classifyComment, required String content, required String id, required int idTicket}) async {
    emit(state.copyWith(ticketStatus: StatusDetail.loadingImage));
    await ticketRepo
        .classComment(classifyComment: classifyComment, content: content, idTicket: idTicket)
        .whenComplete(() => emit(state.copyWith(isComment: false)));
    fetchTicket(id: idTicket.toString(), refresh: false);
    print('action Comment no IMAGE');
    emit(state.copyWith(ticketStatus: StatusDetail.success));
  }

//update status ticket
  void changeStatus() {
    emit(state.copyWith(
      ticket: state.ticket.copyWith(status: state.dataStatus),
      ticketStatus: StatusDetail.success,
    ));
    bool change = state.ticket.status != state.originalTicket.status;
    emit(state.copyWith(ticketStatus: StatusDetail.success, changeStatus: change));
    countChanges();
  }

// update reply ( to count the number of changed states )
  void changeReply(bool data) {
    emit(state.copyWith(ticketStatus: StatusDetail.success, changeReply: data));
    countChanges();
  }

//to count the number of changed states of priority
  void changePriority() {
    emit(state.copyWith(ticket: state.ticket.copyWith(priority: state.dataPriority)));
    bool change = state.ticket.priority != state.originalTicket.priority;
    emit(state.copyWith(ticketStatus: StatusDetail.success, changePriority: change));
    countChanges();
  }

// update state of priority and status
  updateStatusPriority({String? dataStatus, int? dataPriority}) {
    emit(state.copyWith(
        ticketStatus: StatusDetail.success, dataStatus: dataStatus ?? state.dataStatus, dataPriority: dataPriority ?? state.dataPriority));
  }

//update id category when onTap
  changeIdCategory(int category) {
    emit(state.copyWith(idCategory: category));
  }

// update info category
  Future updateCategory({
    required int id,
    int? idCategory,
    mod.Ticketdetail? ticket,
  }) async {
    emit(state.copyWith(ticketStatus: StatusDetail.loadingImage));
    await ticketRepo.updateTicketRepo(id: id, idCategory: idCategory).then((value) async {
      mod.Ticketdetail data = await ticketRepo.fetchTicketDetail(id.toString());
      emit(state.copyWith(ticketStatus: StatusDetail.success, ticket: data, idCategory: idCategory));
    }).onError((AppException error, stackTrace) {
      emit(state.copyWith(ticketStatus: StatusDetail.failure, mess: 'Please check data!'));
    });
  }

//change internal - public
  changeClassifyComment(ClassifyComment classifys) async {
    print('------------classity data------------');
    print(classifys.toString());
    emit(state.copyWith(classify: classifys, ticketStatus: StatusDetail.success));
  }

  printTime() {
    print("Time current:: ${DateTime.now().millisecondsSinceEpoch}");
  }

  static bool updateByMySelf = false;
//handle update ticket
  Future updateTicketAll(
      {String? title,
      required String content,
      int? priority,
      String? status,
      int? category,
      int? idRequester,
      int? idAgent,
      required int idTicket}) async {
    var dataImage = state.images.toList();
    var value = state.files;
    var db = <XFile>[];

    dataImage.addAll(value);
    db = dataImage;
    emit(state.copyWith(ticketStatus: StatusDetail.loadingImage));
    try {
      updateByMySelf = true;
      await ticketRepo
          .updateTicket(
              files: db,
              classifys: state.classify,
              category: category ?? state.ticket.category,
              content: content,
              idAgent: idAgent ?? state.ticket.assignAgent,
              idRequester: idRequester ?? state.ticket.requester,
              idTicket: idTicket,
              priority: priority ?? state.ticket.priority,
              status: status ?? state.ticket.status,
              title: title ?? "")
          .then((value) async {
        resetChangeState();
        emit(state.copyWith(images: [], files: []));
        var data = await ticketRepo.fetchTicketDetail('$idTicket');
        IsarService().saveTicketDetail(data);
        emit(state.copyWith(ticketStatus: StatusDetail.success, ticket: data, originalTicket: data));
        // fetchTicket(id: '$idTicket');
      }).onError((String error, stackTrace) {
        emit(state.copyWith(ticketStatus: StatusDetail.failure, mess: error));
      });
    } on AppException catch (e) {
      tryCatchError(e);
    } finally {
      Future.delayed(const Duration(milliseconds: 1500), () => updateByMySelf = false);
    }
  }

//fetch list tag
  Future getTagsCubit() async {
    // var tags = await ticketRepo.getTagsRepo();
    // // db.add(tags['id']);
    // print('===============id=============');
    // emit(state.copyWith(tags: tags, ticketstatus: StatusDetail.success));

    var readData = await TagService().readFile();
    if (readData.isEmpty) {
      return await ticketRepo.getTagsRepo().then((value) async {
        List<Tags> data = value;
        await TagService().writeFile(data);
        var readData = await TagService().readFile();
        emit(state.copyWith(ticketStatus: StatusDetail.success, tags: readData));
        // return readData;
      });
    } else {
      var readData = await TagService().readFile();
      emit(state.copyWith(ticketStatus: StatusDetail.success, tags: readData));
      // return readData;
    }
  }

  //-get labels data
  Future getLabelsCubit({int parent = 0}) async {
    var readData = await LabelSerivce().readFile();
    if (readData.isEmpty) {
      try {
        await ticketRepo.getLabels(idParent: parent).then((value) async {
          List<NestedMenuItem> data = value;
          await LabelSerivce().writeFile(data);
          var readData = await LabelSerivce().readFile();
          emit(state.copyWith(ticketStatus: StatusDetail.success, labels: readData));
          return readData;
        });
      } on AppException catch (e) {
        tryCatchError(e);
      }
    } else {
      var readData = await LabelSerivce().readFile();
      emit(state.copyWith(ticketStatus: StatusDetail.success));
      return readData;
    }
  }

//remove label
  removeLabels() {
    emit(state.copyWith(selectedLabels: [], tabLevelLabel: 1));
  }

// onSelected label
  selectLabel(String lables) {
    var label = state.selectedLabels.toList();
    if (!label.contains(lables)) {
      label.add(lables);
      emit(state.copyWith(selectedLabels: label));
      print('changeLabel ${state.changeLabel}');
    }
  }

  //search label
  Future searchLabelsCubit(String data) async {
    emit(state.copyWith(ticketStatus: StatusDetail.loadingTag));
    await seemoreRepo.searchLabelsRepo(data, state.tabLevelLabel, state.idLabel).then((value) {
      emit(state.copyWith(labels: value, ticketStatus: StatusDetail.success));
    }).onError((error, stackTrace) {
      emit(state.copyWith(ticketStatus: StatusDetail.failureSearch));
    });
  }

//search tag
  Future searchTagCubit(String query) async {
    List<Tags> searchResult = [];
    emit(state.copyWith(ticketStatus: StatusDetail.loadingTag));

    for (var i = 0; i < AdvancedSearch.vietnamese.length; ++i) {
      query = query.replaceAll(AdvancedSearch.vietnameseRegex[i], AdvancedSearch.vietnamese[i]).toLowerCase();
      print('=QUERY=$query');
    }
    for (var element in state.tags) {
      var data = element.name.toLowerCase();
      for (var i = 0; i < AdvancedSearch.vietnamese.length; ++i) {
        data = data.replaceAll(AdvancedSearch.vietnameseRegex[i], AdvancedSearch.vietnamese[i]);
      }
      print('=DATA ELEMENT $data');
      if (data.contains(query)) {
        searchResult.add(element);
      }
    }
    if (searchResult.isEmpty) {
      var readData = await TagService().readFile();
      emit(state.copyWith(ticketStatus: StatusDetail.failureSearch, tags: readData));
    } else {
      emit(state.copyWith(tags: searchResult, ticketStatus: StatusDetail.success));
    }
  }

  //-get category
  Future getCategorysCubit({int idParent = 0, String name = ''}) async {
    var readData = await CategorySerivce().readFile();
    if (readData.isEmpty) {
      return await ticketRepo.getCategorys(idParent: idParent).then((value) async {
        List<NestedCategoryItem> data = value;
        await CategorySerivce().writeFile(data);
        var readData = await CategorySerivce().readFile();
        emit(state.copyWith(ticketStatus: StatusDetail.success));
        return readData;
      });
    } else {
      var readData = await CategorySerivce().readFile();
      emit(state.copyWith(ticketStatus: StatusDetail.success));
      return readData;
    }
  }

//search category
  Future searchCategoryCubit({String name = ''}) async {
    emit(state.copyWith(loadingCategory: true));
    var categorys = await ticketRepo.searchCategorys(name: name, level: state.tabLevel);
    print('state.tabLevel.toString()');
    print(state.tabLevel.toString());

    emit(state.copyWith(searchedCategories: categorys, loadingCategory: false));
    print('state.searchedCategories');
    print(
      state.searchedCategories,
    );
    //  categorys;
  }

//clear data search category
  clearSearchCategory() {
    emit(state.copyWith(searchedCategories: []));
  }

//clear search label
  clearSearchLabel() {
    emit(state.copyWith(labels: []));
  }

  //change update title
  changeUpdate({bool? isComment, bool? isUpdateTitle}) {
    emit(state.copyWith(isComment: isComment, isUpdateTitle: isUpdateTitle));
  }

// clear data html
  Future<void> clearHtml() async {
    emit(state.copyWith(
        isAnswerText: true,
        ticketStatus: StatusDetail.success,
        isSelectMacro: false,
        dataMic: state.dataMic.copyWith(action: ActionMacro(type: 'public_reply'))));
  }

//action notify success  merge
  alertSelectMerge(bool data) {
    emit(state.copyWith(alertSelectMerge: data, ticketStatus: StatusDetail.success));
  }

//handle logic merge ticket
  Future onMergeTicket(List<Datas2> listId, bool isGetContent, bool eventIdd, Datas2 selected) async {
    //handle Merge Ticket
    String content, event = '';
    isGetContent == true ? content = "1" : content = "0";
    eventIdd == true ? event = "1" : event = "0";
    List<int> values = [];
    for (var i in listId) {
      if (i.id != selected.id) {
        values.add(i.id);
      }
    }
    //call api
    await ticketRepo.mergeTicket(values, content, event, selected.id).then((value) {
      if (value["status"] == true) {
        for (var i in value['data']['sub']['id_sub']) {
          IsarService().deleteTicketDetail(i);
          log('data delete $i');
        }
      }
      emit(state.copyWith(ticketStatus: StatusDetail.createSuccess, mess: "Successfully"));
    }).onError((String error, stackTrace) {
      print('this is bug mergeticket cubit $error');
      emit(state.copyWith(ticketStatus: StatusDetail.createFailed, mess: error));
      return Future.error(error);
    });
  }

//change list data merge
  changeSizeTicketMerge(bool data) {
    emit(state.copyWith(sizeTicketMerge: data, ticketStatus: StatusDetail.success));
  }

// handle action link ticket
  Future onLinkTicket(List<Datas2> listId, int selected) async {
    //handle value

    List<int> list1 = [];
    for (var i in listId) {
      if (i.id != state.ticket.id) {
        list1.add(i.id);
      }
    }
    await ticketRepo.linkTicket(list1, selected).then((value) {
      // if (value["status"] == true) {
      //   // for (var i in value['data']['sub']['id_sub']) {
      //   //   IsarService().deleteTicketDetail(i);
      //   //   log('data delete $i');
      //   // }
      // }
      emit(state.copyWith(ticketStatus: StatusDetail.createSuccess, mess: "Successfully"));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(ticketStatus: StatusDetail.createFailed, mess: "Failed"));
    });
  }

//get list macros
  Future getMacros() async {
    try {
      var data = await ticketRepo.getMacros();
      var listMacro = (data['data']['data'] as List).map((e) => ParentMacro.fromJson(e)).toList();
      // macrosValue.removeWhere((e) => e.action.value.isEmpty);
      emit(state.copyWith(macros: listMacro, ticketStatus: StatusDetail.success, titleFirst: state.ticket.title));
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

//init dropdown data (macros)
  initDropdown() {
    // emit(state.copyWith(ticketStatus: StatusDetail.loading));
    Macros data = Macros(action: ActionMacro(type: 'public_reply', value: ""));
    emit(state.copyWith(ticketStatus: StatusDetail.success, dataMic: data));
  }

//handle when onSelected Macros
  changeDataMacro(Macros macro) async {
    resetMacros();
    for (var item in state.macros) {
      // if (state.macros.contains(macro))
      if (item.macros == macro) {
        var dataCate = macro.category.titleCate.reversed.toList();
        print('CATEGORY $dataCate');
        late int idCate;
        String statusTicket = state.ticket.status;
        macro.category == const Category.empty() ? idCate = state.ticket.category : idCate = int.parse(macro.category.id);
        emit(state.copyWith(
            classify: ClassifyComment.internal,
            ticket: state.ticket.copyWith(
                priority: macro.priority.id == -1 ? state.ticket.priority : macro.priority.id,
                title: macro.title == "" ? state.ticket.title : macro.title,
                status: macro.status == ""
                    ? state.dataStatus.isNotEmpty
                        ? state.dataStatus
                        : statusTicket
                    : macro.status,
                category: idCate,
                getTicketAssign: macro.assignee.agent.nameAgent != ""
                    ? mod.GetTicketAssign(fullname: macro.assignee.agent.nameAgent, id: macro.assignee.agent.id)
                    : mod.GetTicketAssign(fullname: state.ticket.getTicketAssign.fullname, id: state.ticket.getTicketAssign.id)),
            selectedCategories: dataCate,
            dataMic: macro,
            // department: data.assignee.agent.nameAgent,
            idAgent: macro.assignee.agent.id == -1 ? state.ticket.assignAgent : macro.assignee.agent.id,
            idCategory: idCate,
            ticketStatus: StatusDetail.success));

        bool changePri = state.ticket.priority != state.originalTicket.priority;
        bool changeStatus = state.ticket.status.toLowerCase() != state.originalTicket.status.toLowerCase();
        bool changeAss = state.ticket.getTicketAssign.fullname != state.originalTicket.getTicketAssign.fullname;
        var original = state.originalTicket.title;
        var current = state.ticket.title;
        bool changeSubject = original != current;
        bool changeCate = false;
        String origin = '';
        String selectedCate = '';

        var categories = dataCate.toList();
        if (categories.isNotEmpty) {
          List<String> nameOriginal = [
            state.originalTicket.getTicketCategory.childrenLevel1.name,
            state.originalTicket.getTicketCategory.childrenLevel2.name,
            state.originalTicket.getTicketCategory.childrenLevel3.name
          ];
          for (var i in nameOriginal) {
            origin = origin + i;
          }
          for (var i in categories) {
            selectedCate = selectedCate + i;
          }
          changeCate = origin != selectedCate;
          // emit(state.copyWith(ticketStatus: StatusDetail.success, changeCategory: changeCate));
        }

        emit(state.copyWith(
            ticketStatus: StatusDetail.success,
            changeSubject: changeSubject,
            changeCategory: changeCate,
            changePriority: changePri,
            changeStatus: changeStatus,
            changeAssign: changeAss));
        emit(state.copyWith(isSelectMacro: true));
        isSend();
        log('change changeDataMacro $macro');
      }
    }
  }

// update label
  Future updateLabelTicketCubit({String? title, required int id, int? idLabel, String label = '', int? idRequester, required String newName}) async {
    emit(state.copyWith(ticketStatus: StatusDetail.loadingImage));
    bool check = label.contains(newName);
    if (check == true) {
      emit(state.copyWith(ticketStatus: StatusDetail.exitsTagLabel, mess: AppString.existsData('label')));
      emit(state.copyWith(ticketStatus: StatusDetail.success, currentTime: "${DateTime.now().millisecondsSinceEpoch}"));
    } else {
      //update by my self = true
      updateByMySelf = true;
      await ticketRepo.updateTicketRepo(id: id, data: title, idLabel: idLabel, idRequester: idRequester).then((value) {
        if (value['status'] == true) {
          emit(state.copyWith(
              changeLabel: true,
              ticketStatus: StatusDetail.success,
              isUpdateTitle: false,
              ticket: state.ticket.copyWith(getTicketLabel: state.ticket.getTicketLabel.copyWith(name: newName))));
        }
      }).onError((AppException error, stackTrace) {
        // emit(state.copyWith(ticketStatus: StatusDetail.updateTagLabelFail, mess: error));
        tryCatchError(error);
        emit(state.copyWith(ticketStatus: StatusDetail.success));
      });
    }
  }

  // update tag
  Future updateTagCubit({
    required int idTicket,
    required int idTag,
    required Tags tag,
  }) async {
    emit(state.copyWith(ticketStatus: StatusDetail.loadingImage));
    List<Tags> tagsOld = state.ticket.tags.toList();
    if (tagsOld.map((e) => e.name).contains(tag.name)) {
      emit(state.copyWith(ticketStatus: StatusDetail.exitsTagLabel, mess: AppString.existsData('tag')));
      emit(state.copyWith(ticketStatus: StatusDetail.success));
    } else {
      try {
        await seemoreRepo.updateTagRepo(idTag: idTag, idTicket: idTicket);
        tagsOld.add(tag);
        emit(state.copyWith(changeTag: true, ticketStatus: StatusDetail.success, ticket: state.ticket.copyWith(tags: tagsOld)));
        await IsarService().saveTicketDetail(state.ticket);
      } on AppException catch (e) {
        tryCatchError(e);
      }
    }
  }

//
  updateStateTag() {
    emit(state.copyWith(ticketStatus: StatusDetail.noInternet, mess: 'NoInternet', currentTime: '${DateTime.now().millisecondsSinceEpoch}'));
  }

  //delete tag
  Future deleteTagCubit({required int idTicket, required int idTag, required Tags tag}) async {
    emit(state.copyWith(ticketStatus: StatusDetail.loadingImage));
    await seemoreRepo.deleteTagRepo(idTicket: idTicket, idTag: idTag).then((value) async {
      var data = value['status'] == true;
      if (data) {
        List<Tags> msg = state.ticket.tags.toList();
        int index = msg.indexOf(tag);
        msg.removeAt(index);
        emit(state.copyWith(ticketStatus: StatusDetail.success, changeTag: true, ticket: state.ticket.copyWith(tags: msg)));
        await IsarService().saveTicketDetail(state.ticket);
      } else {
        emit(state.copyWith(ticketStatus: StatusDetail.failure, mess: 'Delete tag failed,try again!'));
      }
      // fetchTicketNoLoading(id: idTicket.toString());
    }).onError((AppException error, stackTrace) {
      if (error is PageNotFoundException) {
        emit(state.copyWith(ticketStatus: StatusDetail.failure, mess: 'Page not found,try again!'));
      }
    });
  }

//handle when select category
  void selectCategory(String category, {bool last = false}) {
    if (!last) {
      //ko phai la thang cuoi
      var selectedCategories = state.selectedCategories.toList();
      if (!selectedCategories.contains(category)) {
        selectedCategories.add(category);
        // emit(state.copyWith());
        emit(state.copyWith(
            ticket: state.ticket.copyWith(
                getTicketCategory: state.ticket.getTicketCategory.copyWith(
                    childrenLevel1:
                        state.ticket.getTicketCategory.childrenLevel1.copyWith(name: state.originalTicket.getTicketCategory.childrenLevel1.name),
                    childrenLevel2:
                        state.ticket.getTicketCategory.childrenLevel2.copyWith(name: state.originalTicket.getTicketCategory.childrenLevel2.name),
                    childrenLevel3:
                        state.ticket.getTicketCategory.childrenLevel3.copyWith(name: state.originalTicket.getTicketCategory.childrenLevel3.name))),
            tabLevel: 1,
            changeCategory: false,
            selectedCategories: selectedCategories));
      }
    } else {
      var selectedCategories = state.selectedCategories.toList();
      if (!selectedCategories.contains(category)) {
        selectedCategories.add(category);
        emit(state.copyWith(selectedCategories: selectedCategories));
      }
      List<String> nameOriginal = [
        state.originalTicket.getTicketCategory.childrenLevel1.name,
        state.originalTicket.getTicketCategory.childrenLevel2.name,
        state.originalTicket.getTicketCategory.childrenLevel3.name
      ];
      String origin = '';
      String selectedCate = '';
      for (var i in nameOriginal) {
        origin = origin + i;
      }
      for (var i in selectedCategories) {
        selectedCate = selectedCate + i;
      }
      bool change = origin != selectedCate;
      emit(state.copyWith(ticketStatus: StatusDetail.success, changeCategory: change ? true : false));
    }
  }

  // plusLevel() {
  //   emit(state.copyWith(tabLevel: state.tabLevel + 1));
  //   print(state.tabLevel.toString());
  //   print(state.tabLevel.toString());
  // }

//clear list data selected
  void removeSelectedCategories() {
    emit(state.copyWith(
      selectedCategories: [],
      tabLevel: 1,
      changeCategory: false,
    ));
    isSend();
  }
}
