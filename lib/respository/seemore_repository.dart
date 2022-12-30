import 'package:midesk/network/app_exception.dart';

import '../libs/api_provider/ticket_api.dart';

var vava;

class SeemoreRepository {
  TicketAPI api = TicketAPI();

  Future getLabels() async {
    try {
      var data = await api.getLables();
      return data['data']['data'];
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }

  Future getCategorys({int idParent = 0}) async {
    try {
      var data = await api.getCategorys(idParent: idParent);
      if (data['status'] == false) {
        return Future.error(data.toString());
      } else {
        return data['data']['data'];
      }
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  //delete label

  //update tag
  Future updateTagRepo({required int idTicket, required int idTag}) async {
    try {
      return await api.updateTags(idTag: idTag, idTicket: idTicket);
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }

  //delete tag
  Future deleteTagRepo({required int idTicket, required int idTag}) async {
    try {
      return await api.deleteTag(idTicket: idTicket, idTag: idTag);
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }
}
