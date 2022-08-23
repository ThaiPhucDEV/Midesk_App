import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/home/ticket/list_ticket_model.dart';
import 'dart:async';
import 'dart:convert';
import '../rest_api.dart';

class ApiProvider {
  final _apiDioHttpProvider = DioHttpProvider();
  String? token = "";
  Future<ListTickets> getAllTicket() async {
    var url =
        'api/v3/ticket?page=1&limit=25&order_by=id:desc&search=status<=>new';

    var response = await _apiDioHttpProvider.dioGetRequest(url, token);

    return ListTickets.fromJson(response);
  }
}
