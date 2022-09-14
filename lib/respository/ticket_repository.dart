import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/libs/api_provider/ticket_api.dart';
import 'package:midesk/model/home/ticket/list_ticket_model.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/util/preference_utils.dart';

import '../network/rest_api.dart';

class TicketRepository {
  TicketAPI api = TicketAPI();
  DioHttpProvider _apiDioHttpProvider = DioHttpProvider();
  static String url = 'api/v3/ticket?page=1&limit=25&order_by=id:desc';

  static String mainUrl = "https://api-dev2021.midesk.vn/api/v3";
  var loginUrl = '$mainUrl/auth/login';

  Future<ListTicket> fetchTickets() async {
    // Map<String, dynamic>? userMap =
    //     jsonDecode(PreferenceUtils.getString("profile")!);
    // var user = User.fromJson(userMap!);
    // String token = user.access_token!;
    // print('tokenn');
    // print(token);
    // final _apiDioHttpProvider = DioHttpProvider();
    // var url = apiUrl + 'ticket?page=1&order_by=id:DESC&limit=50';
    //var url = apiUrl + 'ticket';
    try {
      print('result');
      var result = await api.getRawFetchTicket();
      print('boddy');
      var data = ListTicket.fromRawJson(result['data']);
      print(data.runtimeType);
      print(data.toString());
      return data;
    } catch (e) {
      print(e.toString());
      throw Exception('error fetching posts');
    }
  }

  Future<Data> fetchTicketDetail(String id) async {
    try {
      var rs = await api.getTicketDetail(id);
      var data = TicketDetail.fromJson(rs).data;

      return data!;
    } on Exception catch (e) {
      return Future.error(e);
    }
  }

  // Future<ListTicket> getAllTicket() async {
  //   var response = await _apiDioHttpProvider.dioGetRequest(url);

  //   //response.map((e)=> Ticket.fromJson(e)).toList();
  //   print('data response');
  //   print(response);
  //   return ListTicket.fromJson(response);
  // }
}
