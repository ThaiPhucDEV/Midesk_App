import 'package:bloc/bloc.dart';
import '../../model/home/contacts/contacts.dart';
import '../../model/home/ticket/ticket/category.dart';
import '../../model/home/ticket/ticket/tags.dart';
import '../../model/home/ticket/ticket/ticket_model.dart';
import '../../respository/ticket_repository.dart';
import '../../service/file_local_txt/read_write_category.dart';
import '../../service/file_local_txt/read_write_tag.dart';

part 'close_chat_state.dart';

class CloseChatCubit extends Cubit<CloseChatState> {
  CloseChatCubit(this.ticketRepo) : super(CloseChatState());

  final TicketRepository ticketRepo;
  changeDatSubject(String data) {
    emit(state.copyWith(
        stateStatus: StatusClose.success,
        ticket: state.ticket.copyWith(title: data)));
    print('====DATA SUBJECT+==== ${state.ticket.title}');
  }

  setLoading(bool load) {
    emit(state.copyWith(loading: load));
  }

  changNameRequester(String newName, {int? id}) {
    emit(state.copyWith(
        stateStatus: StatusClose.success,
        ticket: state.ticket.copyWith(
            requesterInfo:
                state.ticket.requesterInfo.copyWith(fullname: newName))));
  }

  namePriority(int newData) {
    emit(state.copyWith(
        stateStatus: StatusClose.success,
        ticket: state.ticket.copyWith(priority: newData)));
  }

  changeAssign({required String data, int? id}) {
    print(data);
    emit(state.copyWith(
        stateStatus: StatusClose.success,
        ticket: state.ticket.copyWith(
            getTicketAssign:
                state.ticket.getTicketAssign.copyWith(fullname: data)),
        idAgent: id));
  }

  Future getCategorysCubit({int idParent = 0, String data = ''}) async {
    var readData = await CategorySerivce().readFile();
    if (readData.isEmpty) {
      return await ticketRepo
          .getCategorys(idParent: idParent)
          .then((value) async {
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

  Future closeChat(int id) async {
    await ticketRepo.closeChatRepo(id).then((value) {
      emit(state.copyWith(stateStatus: StatusClose.success));
    });
  }

  Future createChat(
      {String? title,
      String? content,
      int? priority,
      String? status,
      int? category,
      int? idRequester,
      int? idAgent,
      required int idTicket}) async {
    await ticketRepo
        .createCloseChat(
            category: category ?? state.ticket.category,
            content: content ?? "",
            idAgent: idAgent ?? state.ticket.assignAgent,
            idRequester: idRequester ?? state.ticket.requester,
            idTicket: idTicket,
            priority: priority ?? state.ticket.priority,
            status: status ?? state.ticket.status,
            title: title ?? state.ticket.title)
        .then((value) async {
      // Ticketdetail data =
      //     await ticketRepo.fetchTicketDetail(idTicket.toString());
      emit(state.copyWith(stateStatus: StatusClose.closeSuccess));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(
          stateStatus: StatusClose.createFailed, messenger: error));
    });
  }

  removeSelectedCategories() {
    emit(state.copyWith(onTapCategory: []));
  }

  Future changeCategory({required String data, String? idcate}) async {
    emit(state.copyWith(
        stateStatus: StatusClose.success, category: data, idCate: idcate
        // state: StateStatus.success, idCategory: idcate
        ));
  }

  Future onTapCategoryCubit(String data) async {
    List<String> select = state.onTapCategory.toList();
    if (!select.contains(data)) {
      select.add(data);
    }
    emit(state.copyWith(
        onTapCategory: select, stateStatus: StatusClose.success));
  }

  Future getTags() async {
    var readData = await TagService().readFile();
    if (readData.isEmpty) {
      return await ticketRepo.getTagsRepo().then((value) async {
        List<Tags> data = value;
        await TagService().writeFile(data);
        var readData = await TagService().readFile();
        emit(state.copyWith(tags: readData));
        // return readData;
      });
    } else {
      var readData = await TagService().readFile();
      emit(state.copyWith(tags: readData));
    }
    // emit(state.copyWith(state: StateStatus.loadingData));
    // await ticketRepo.getTagsRepoCloseChat().then((value) {
    //   emit(state.copyWith(tags: value, stateStatus: StatusClose.success));
    // });
  }

  changeTag({required Tags tag, String? idTag, String? colorTag}) {
    List<Tags> data = state.ticket.tags.toList();
    if (data.map((e) => e.name).contains(tag.name)) {
      //data.map((e) => e.name).contains(tag.name)
      emit(state.copyWith(stateStatus: StatusClose.exists));
    } else {
      data.add(tag);
      emit(state.copyWith(
          ticket: state.ticket.copyWith(tags: data),
          stateStatus: StatusClose.success));
    }
  }

  initCloseChat() async {
    await Future.wait([getTags(), getCategorysCubit()]);
  }

  Future fetchTicketClose({required String id}) async {
    emit(state.copyWith(stateStatus: StatusClose.loading));
    await ticketRepo.fetchTicketDetailCloseChat(id).then((value) {
      emit(state.copyWith(
          ticket: value,
          stateStatus: StatusClose.success,
          hasData: state.hasData = true,
          titleSubjectFirst: value.title));
    }).onError((String error, stackTrace) {
      if (error == 'Page not found') {
        emit(state.copyWith(
            messenger: error,
            hasData: state.hasData = false,
            stateStatus: StatusClose.failure));
      }
    });
  }

  changeIdRequester({required int data}) {
    emit(state.copyWith(idRequester: data));
  }

  setTitleSubjectFirst() {
    emit(state.copyWith(
        stateStatus: StatusClose.success,
        ticket: state.ticket.copyWith(title: state.titleSubjectFirst)));
  }

  Future fetchAgentByDepartmentsCubit({required int id}) async {
    var data = await ticketRepo.fetchAgentByDepartmentRepo(id: id);
    emit(state.copyWith(agents: data));
    return data;
  }

  Future fetchDepartmentsCubit() async {
    var data = await ticketRepo.fetchDepartmentsRepo();
    emit(state.copyWith(departments: data));
  }

  editNameStatus(String newData) {
    emit(state.copyWith(
        ticket: state.ticket.copyWith(status: newData),
        stateStatus: StatusClose.success));
  }

  Future fetchRequester() async {
    // emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    var data = await ticketRepo.fetchRequester();
    emit(state.copyWith(request: data));
  }
}
