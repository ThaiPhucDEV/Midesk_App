import 'package:midesk/bloc/tickets_cubit.dart/cubit/tickets_cubit.dart';
import 'package:midesk/libs/api_provider/ticket_api.dart';
import 'package:midesk/model/home/contacts/ticket_contact.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';
import 'package:midesk/network/app_exception.dart';

class TicketRepository {
  TicketAPI api = TicketAPI();

  Future getTotalTicketRepo() async {
    var result = await api.getTotalTicket();
    print('data from API of total Tickets');
    print('LENGTH TOTALLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL');
    print(result.toString() + "LENGTH1");

    Total data = Total.fromJson(result['data']);
    print(data.toString() + "-=--=-=");
    return result;
  }

  Future fetchTicketDetail(String id) async {
    try {
      var rs = await api.getTicketDetail(id);
      var datas = TicketDetails.fromJson(rs).ticketdetail; //.data;
      print('bodyy fetchTicketDetail');
      print(datas.toString());
      return datas;
    } on Exception catch (e) {
      return Future.error(e);
    }
  }

  Future fetchTickets(
      {required int limit,
      required TicketsFilter filter,
      required int id}) async {
    try {
      ListTicket data;
      var result = await api.filterTicket(filter: filter, id: id, limit: limit);
      data = ListTicket.fromRawJson(result['data']);

      return ListTicket(data: data.data);
    } on AppException catch (e) {
      Exception(e.toString());
    }
    return const ListTicket.empty();
  }

  createTicketRepo(Tickets) {}
  Future deleteTicketRepo({required int id}) async {
    try {
      var rs = await api.deleteTicketApi(id: id);
      return rs;
    } on Exception catch (e) {
      print('error' + e.toString());
    }
  }

  Future updateTicket({required int id, required String data}) async {
    try {
      var rs = await api.updateTicketApi(status: data, id: id);
      return rs;
    } on Exception catch (e) {
      print('error' + e.toString());
    }
  }

  Future<Datas1> fetchTicketContacts(
      {int? id,
      required int limit,
      required FilterTimeTicketContact filter,
      required FilterTicketStatus filterTicketStatus}) async {
    try {
      var response = await api.filterTicketsContactApi(
          id: id ?? 0,
          limit: limit,
          filterTimeFilter: filter,
          filterTicketStatus: filterTicketStatus);
      var data = Datas1.fromJson(response['data']);
      return data;
    } catch (e) {
      e.toString();
    }
    return const Datas1.emprty();
  }
}
