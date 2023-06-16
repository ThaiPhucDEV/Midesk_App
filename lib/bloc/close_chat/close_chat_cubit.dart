import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../model/chat/MessageDetail.dart';
import '../../model/home/contacts/contacts.dart';
import '../../model/home/ticket/ticket/tags.dart';
import '../../model/home/ticket/ticket/ticket_model.dart';
import '../../respository/ticket_repository.dart';

part 'close_chat_state.dart';

class CloseChatCubit extends Cubit<CloseChatState> {
  CloseChatCubit(this.ticketRepo) : super(CloseChatState());

  final TicketRepository ticketRepo;
  changeDatSubject(String data) {
    emit(state.copyWith(
      subject: data,
    ));
  }

  setLoading(bool load) {
    emit(state.copyWith(loading: load));
  }

  changNameRequester(String newName, {int? id}) {
    emit(state.copyWith(nameRequester: newName));
  }

  namePriority(String newData) {
    emit(state.copyWith(namePri: newData));
  }

  changeAssign({required String data, int? id}) {
    print(data);
    emit(state.copyWith(nameAssign: data, idRequester: id));
  }

  Future getCategorysCubit({int idParent = 0, String data = ''}) async {
    // emit(state.copyWith(state: StateStatus.loadingData));
    var categorys = await ticketRepo.getCategorys(idParent: idParent);
    // emit(state.copyWith(categorys: categorys));
    return categorys;
  }

  removeSelectedCategories() {
    emit(state.copyWith(onTapCategory: []));
  }

  Future changeCategory({required String data, String? idcate}) async {
    emit(state.copyWith(
      category: data,
      // state: StateStatus.success, idCategory: idcate
    ));
  }

  Future onTapCategoryCubit(String data) async {
    List<String> select = state.onTapCategory.toList();
    if (!select.contains(data)) {
      select.add(data);
    }
    emit(state.copyWith(onTapCategory: select));
  }

  Future getTags() async {
    // emit(state.copyWith(state: StateStatus.loadingData));
    await ticketRepo.getTagsRepoCloseChat().then((value) {
      emit(state.copyWith(tags: value));
    });
  }

  changeTag({String? data, String? idTag, String? colorTag}) {
    emit(state.copyWith(nameTag: data, idTag: idTag, colorTag: colorTag));
  }

  Future fetchTicketClose({required String id, bool refresh = false}) async {
    if (refresh == true) {
      emit(state.copyWith());
    }
    await ticketRepo.fetchTicketDetailCloseChat(id).then((value) {
      print('=====data Close Chat Detail=====');
      print(value.toString());
      emit(state.copyWith(ticket: value));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(messenger: error));
    });
  }

  changeIdRequester({required int data}) {
    emit(state.copyWith(idRequester: data));
  }

  changeRequest({required String data}) {
    emit(state.copyWith(nameRequester: data));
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

  nameStatus(String newData) {
    emit(state.copyWith(nameStatus: newData));
  }

  @override
  Future fetchRequester() async {
    // emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    var data = await ticketRepo.fetchRequester();
    emit(state.copyWith(request: data));
  }
}
