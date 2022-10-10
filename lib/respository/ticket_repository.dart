import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:midesk/bloc/tickets_bloc.dart/cubit/tickets_cubit.dart';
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

  Future<ListTicket> fetchTickets(
      {required int limit, required TicketsFilter filter}) async {
    try {
      var result = await api.getRawFetchTicket(limit: limit, filter: filter);
      print('bodyyfetchTickets');
      print(result.toString());
      var data = ListTicket.fromRawJson(result['data']);
      var a = <Tickets>[];

      switch (filter) {
        case TicketsFilter.all:
          a = data.data.where((element) => element.status == 'open').toList();
          break;
        case TicketsFilter.pending:
          a = data.data
              .where((element) => element.status == 'pending')
              .toList();
          break;
        case TicketsFilter.recentlySovled:
          a = data.data.where((element) => element.type == 'child').toList();
          break;

        case TicketsFilter.unassign:
          a = data.data.where((element) => element.status == 'new').toList();
          break;
        case TicketsFilter.yourUnsovled:
          a = data.data.where((element) => element.channel == 'zalo').toList();
          break;
        case TicketsFilter.unsovled:
          a = data.data.where((element) => element.channel == 'web').toList();
          break;
        default:
          a = data.data.where((element) => element.priority == 3).toList();
          break;
      }
      print(a.toString());
      return data.copyWith(data: a);
    } catch (e) {
      print(e.toString());
      return ListTicket(data: []);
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
