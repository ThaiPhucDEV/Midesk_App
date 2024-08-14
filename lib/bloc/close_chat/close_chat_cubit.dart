import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:isar/isar.dart';
import 'package:midesk/bloc/chat_bloc/page/chat_page_cubit.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import '../../model/home/contacts/contacts.dart';
import '../../model/home/ticket/ticket/category.dart';
import '../../model/home/ticket/ticket/tags.dart';
import '../../model/home/ticket/ticket/ticket_model.dart';
import '../../respository/ticket_repository.dart';
import '../../service/file_local_txt/read_write_category.dart';
import '../../service/file_local_txt/read_write_tag.dart';

part 'close_chat_state.dart';

class CloseChatCubit extends Cubit<CloseChatState> {
  CloseChatCubit(this.ticketRepo, this.socket) : super(CloseChatState()) {
    socket.connect();
  }
  final SocketChat socket;
  final TicketRepository ticketRepo;

  //change data subject
  changeSubject(String data) {
    emit(state.copyWith(stateStatus: StatusClose.success, ticket: state.ticket.copyWith(title: data)));
    print('====DATA SUBJECT+==== ${state.ticket.title}');
  }

  //set value for loading
  setLoading(bool load) {
    emit(state.copyWith(loading: load));
  }

//update name requester
  changNameRequester(String newName, {int? id}) {
    emit(state.copyWith(
        stateStatus: StatusClose.success, ticket: state.ticket.copyWith(requesterInfo: state.ticket.requesterInfo.copyWith(fullname: newName))));
  }

//update priority
  updatePriority(int newData) {
    emit(state.copyWith(stateStatus: StatusClose.success, ticket: state.ticket.copyWith(priority: newData)));
  }

//change data of assignee
  changeAssign({required String data, int? id}) {
    emit(state.copyWith(
        stateStatus: StatusClose.success,
        ticket: state.ticket.copyWith(getTicketAssign: state.ticket.getTicketAssign.copyWith(fullname: data)),
        idAgent: id));
  }

//get list category
  Future fetchCategoryCubit({int idParent = 0, String data = ''}) async {
    var readData = await CategorySerivce().readFile();
    if (readData.isEmpty) {
      return await ticketRepo.getCategorys(idParent: idParent).then((value) async {
        List<NestedCategoryItem> data = value;
        await CategorySerivce().writeFile(data);
        var readData = await CategorySerivce().readFile();
        emit(state.copyWith(categorys: readData));
        return readData;
      });
    } else {
      var readData = await CategorySerivce().readFile();
      emit(state.copyWith(categorys: readData));
      return readData;
    }
    // emit(state.copyWith(state: StateStatus.loadingData));
    // var categorys = await ticketRepo.getCategorys(idParent: idParent);
    // emit(state.copyWith(categorys: categorys));
    // print('=============CATE  $categorys');
    // return categorys;
  }

//notify for isar database to update ticket
  Future notifyCloseChat(String idChats) async {
    print('idChats $idChats');
    print("step 2");
    IsarService().openDB().then((value) async {
      var data = await value.chatMessages.where().filter().id_keyContains(idChats).findFirst();
      if (data != null) {
        data.flag = 1;
        value.writeTxnSync(() {
          value.chatMessages.putSync(data);
          log('data update flag : ${data}');
        });
      }
    });
    socket.sendCloseTab(idChats);
  }

//submit data to API , creat chat
  Future createChat(
      {String? title,
      String? content,
      int? priority,
      String? status,
      int? category,
      int? idRequester,
      List<String>? idTags,
      List<String>? idCate,
      int? idAgent,
      required int idTicket}) async {
    var init = '${state.ticket.getTicketCategory.childrenLevel1}';
    var init2 = '${state.ticket.getTicketCategory.childrenLevel2}';
    var init3 = '${state.ticket.getTicketCategory.childrenLevel3}';
    var sum = init + init2 + init3;
    // var dataIdCate = state.onTapCategoryId.toList();
    // dataIdCate.join(',');
    print("step 1");
    emit(state.copyWith(stateStatus: StatusClose.loading));
    await ticketRepo
        .createCloseChat(
            idCate: idCate ?? [sum],
            category: category ?? state.ticket.category,
            content: content ?? "",
            idAgent: idAgent ?? state.idAgent,
            idRequester: idRequester ?? state.ticket.requester,
            idTicket: idTicket,
            priority: priority ?? state.ticket.priority,
            status: status ?? state.ticket.status,
            idTags: idTags ?? state.idTags,
            title: title ?? state.ticket.title)
        .then((value) async {
      // Ticketdetail data =
      //     await ticketRepo.fetchTicketDetail(idTicket.toString());
      emit(state.copyWith(stateStatus: StatusClose.closeSuccess));
    }).onError((String error, stackTrace) {
      print('BUG CLOSE CHAT $error');
      emit(state.copyWith(stateStatus: StatusClose.createFailed, messenger: error));
    });
  }

//remove selected category
  removeSelectedCategories() {
    emit(state.copyWith(onTapCategory: [], onTapCategoryId: []));
  }

//update category
  Future changeCategory({required String data, String? idcate}) async {
    emit(state.copyWith(stateStatus: StatusClose.success, category: data, idCate: idcate
        // state: StateStatus.success, idCategory: idcate
        ));
    print('object${state.idCate}');
  }

// add item category to list
  Future onTapCategoryCubit(String data, String id) async {
    List<String> select = state.onTapCategory.toList();
    List<String> selectId = state.onTapCategoryId.toList();
    if (!select.contains(data)) {
      select.add(data);
      selectId.add(id.toString());
    }
    emit(state.copyWith(onTapCategory: select, stateStatus: StatusClose.success, onTapCategoryId: selectId));
    print('new data selectId${state.onTapCategoryId}');
  }

//fetch list tag
  Future getTags() async {
    var readData = await TagService().readFile();
    if (readData.isEmpty) {
      print('Tag empty');
      return await ticketRepo.getTagsRepo().then((value) async {
        List<Tags> data = value;
        await TagService().writeFile(data);
        var readData = await TagService().readFile();
        emit(state.copyWith(stateStatus: StatusClose.success, tags: readData));
        // return readData;
      });
    } else {
      print('Tag not empty');
      var readData = await TagService().readFile();
      emit(state.copyWith(stateStatus: StatusClose.success, tags: readData));
    }
  }

//update value of tag
  changeTag({required Tags tag, String? idTag, String? colorTag}) {
    List<Tags> data = state.ticket.tags.toList();
    if (data.map((e) => e.name).contains(tag.name)) {
      //data.map((e) => e.name).contains(tag.name)
      emit(state.copyWith(stateStatus: StatusClose.exists));
    } else {
      data.add(tag);
      var newData = state.idTags.toList();
      newData.add(idTag ?? "");
      emit(state.copyWith(idTags: newData, ticket: state.ticket.copyWith(tags: data), stateStatus: StatusClose.success));
    }
  }

//init data tag and category for screen
  initCloseChat() async {
    await Future.wait([getTags(), fetchCategoryCubit()]);
  }

//init value for screen
  Future fetchTicketClose({required Ticketdetail ticket}) async {
    emit(state.copyWith(stateStatus: StatusClose.loading));
    emit(state.copyWith(ticket: ticket, stateStatus: StatusClose.success, titleSubjectFirst: ticket.title));
  }

//update data of requester
  changeIdRequester({required int data}) {
    emit(state.copyWith(idRequester: data));
  }

//update subject
  updateSubjectFirst() {
    emit(state.copyWith(stateStatus: StatusClose.success, ticket: state.ticket.copyWith(title: state.titleSubjectFirst)));
  }

//fetch agent by department
  Future fetchAgentByDepartmentsCubit({required int id}) async {
    var data = await ticketRepo.fetchAgentByDepartmentRepo(id: id);
    emit(state.copyWith(agents: data));
    return data;
  }

//fetch departments
  Future fetchDepartmentsCubit() async {
    var data = await ticketRepo.fetchDepartmentsRepo();
    emit(state.copyWith(departments: data));
  }

//update status
  onUpdateStatus(String newData) {
    emit(state.copyWith(ticket: state.ticket.copyWith(status: newData), stateStatus: StatusClose.success));
  }

//get list requester
  Future fetchRequester() async {
    // emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    var data = await ticketRepo.fetchRequester();
    emit(state.copyWith(request: data));
  }
}
