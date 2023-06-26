import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../model/chat/MessageDetail.dart';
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
        idRequester: id));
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
        emit(state.copyWith(
            stateStatus: StatusClose.success, categorys: readData));
        return readData;
      });
    } else {
      var readData = await CategorySerivce().readFile();
      emit(state.copyWith(
          stateStatus: StatusClose.success, categorys: readData));
      return readData;
    }
    // emit(state.copyWith(state: StateStatus.loadingData));
    // var categorys = await ticketRepo.getCategorys(idParent: idParent);
    // emit(state.copyWith(categorys: categorys));
    // print('=============CATE  $categorys');
    // return categorys;
  }

  removeSelectedCategories() {
    emit(state.copyWith(onTapCategory: []));
  }

  Future changeCategory({required String data, String? idcate}) async {
    emit(state.copyWith(
      stateStatus: StatusClose.success, category: data,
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
    emit(state.copyWith(stateStatus: StatusClose.loading));

    var readData = await TagService().readFile();
    if (readData.isEmpty) {
      return await ticketRepo.getTagsRepo().then((value) async {
        List<Tags> data = value;
        await TagService().writeFile(data);
        var readData = await TagService().readFile();
        emit(state.copyWith(stateStatus: StatusClose.success, tags: readData));
        // return readData;
      });
    } else {
      var readData = await TagService().readFile();
      emit(state.copyWith(stateStatus: StatusClose.success, tags: readData));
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

  Future fetchTicketClose({required String id}) async {
    emit(state.copyWith(stateStatus: StatusClose.loading));
    await ticketRepo.fetchTicketDetailCloseChat(id).then((value) {
      emit(state.copyWith(ticket: value, stateStatus: StatusClose.success));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(messenger: error, stateStatus: StatusClose.failure));
    });
  }

  changeIdRequester({required int data}) {
    emit(state.copyWith(idRequester: data));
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

  @override
  Future fetchRequester() async {
    // emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    var data = await ticketRepo.fetchRequester();
    emit(state.copyWith(request: data));
  }
}
