import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/libs/api_provider/ticket_api.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/util/preference_utils.dart';

import '../network/rest_api.dart';

class TicketRepository {
  TicketAPI api = TicketAPI();
  DioHttpProvider _apiDioHttpProvider = DioHttpProvider();

  Future<ListTicket> fetchTickets({required int limit}) async {
    try {
      var result = await api.getRawFetchTicket(limit: limit);
      print('bodyyfetchTickets');
      var data = ListTicket.fromRawJson(result['data']);
      print(data.toString());
      return data;
    } catch (e) {
      print(e.toString());
      return ListTicket(data: null);
    }
  }

  Future<Data> fetchTicketDetail(String id) async {
    try {
      var rs = await api.getTicketDetail(id);
      var data = TicketDetail.fromJson(rs).data!; //.data!;
      print('bodyyfetchTicketDetail');
      print(data.toString());
      return data;
    } on Exception catch (e) {
      return Future.error(e);
    }
  }
}
