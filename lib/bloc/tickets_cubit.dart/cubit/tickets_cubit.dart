import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:midesk/model/home/contacts/ticket_contact.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';
import 'package:midesk/respository/ticket_repository.dart';

import '../../../utils/preference_utils.dart';

part 'tickets_state.dart';

class TicketsCubit extends Cubit<TicketsState> {
  TicketsCubit(this.repository) : super(const TicketsState());
  final TicketRepository repository;
  // var a = PreferenceUtils.init();
  int page = 1;
  int limit = 10;
  int _maxItems = 30;
  bool canLoadmore = true;
  late bool hasMoreItems;

  var userMap = jsonDecode(PreferenceUtils.getString('profile')!);

/*-----tickets------*/
  getTotalTicketcubit() async {
    var rs = await repository.getTotalTicketRepo();
    if (rs != null) {
      emit(state.copyWith(status: StateStatus.success, dataTotal: rs));
    } else {
      print('DAY LA LOI CUBIT');
    }
  }

  changeTicketFilter(TicketsFilter filters, int? id) async {
    emit(state.copyWith(
      filter: filters,
      status: StateStatus.success,
    ));
    await loadTickets(refresh: true, filter: filters, id: id);
  }

  Future loadTicketBack({required int id, TicketsFilter? filters}) async {
    // if (state.status == StateStatus.success) {
    // emit(state.copyWith(status: StateStatus.loading));
    ListTicket rs =
        await repository.fetchTickets(id: id, page: page, filter: state.filter);

    if (rs != null) {
      emit(state.copyWith(tickets: rs, status: StateStatus.success));
    }
  }

  Future<void> loadTickets(
      {bool refresh = false, TicketsFilter? filter, int? id}) async {
    if (refresh == true) {
      emit(state.copyWith(status: StateStatus.loading));
      canLoadmore = true;
      limit = 10;
    }
    if (canLoadmore == false) {
      return;
    }
    await repository
            .fetchTickets(id: id ?? 0, page: page, filter: state.filter)
            .then((value) {
      if (value.data.isEmpty) {
        canLoadmore = false;
        return;
      } else {
        canLoadmore = true;
        limit = value.data.length + 10;
        emit(state.copyWith(
            tickets: value, status: StateStatus.success, filter: state.filter));
      }
      if (value.data.length < 10) {
        canLoadmore = false;
        return;
      }
    })
        // .onError((error, stackTrace) {
        //   print(error);
        //   print(stackTrace);
        //   emit(state.copyWith(
        //       message: error.toString(), status: StateStatus.failure));
        // }
        // )
        ;
  }

  Future<void> loadMoreTickets({TicketsFilter? filter, int? id}) async {
    page++;
    await repository
        .fetchTickets(id: id ?? 0, page: page, filter: state.filter)
        .then((value) {
      emit(state.copyWith(
          tickets: value, status: StateStatus.success, filter: state.filter));

    });
    hasMoreItems = state.tickets.data.length < _maxItems;
  }

  /*----ticket contacts---*/
  changeFilter(
      {required FilterTimeTicketContact filterTimeTicket,
      required int id,
      required FilterTicketStatus filterTicketStatus}) async {
    emit(state.copyWith(status: StateStatus.loading));
    emit(state.copyWith(
        filterTimeTicketContact: filterTimeTicket,
        filterTicketStatus: filterTicketStatus,
        status: StateStatus.success));

    var rs = await repository.fetchTicketContacts(
      id: id,
      limit: limit,
      filter: filterTimeTicket,
      filterTicketStatus: filterTicketStatus,
    );
    emit(state.copyWith(contacts: rs, status: StateStatus.success));
  }

  Future<void> loadTicketsContact(
      {bool refresh = true,
      int? id,
      required FilterTimeTicketContact filter,
      required FilterTicketStatus filterTicketStatus}) async {
    if (refresh == true) {
      emit(state.copyWith(
          status: StateStatus.loading, message: "loading status"));
    }
    var rs = await repository.fetchTicketContacts(
        limit: limit,
        id: id!,
        filter: filter,
        filterTicketStatus: filterTicketStatus);

    emit(state.copyWith(
        contacts: rs,
        status: StateStatus.success,
        filterTimeTicketContact: filter,
        filterTicketStatus: filterTicketStatus));
    // print('data from servec' + repository.filerPhysic().toString());
  }
}
