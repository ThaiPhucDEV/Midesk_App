import 'package:midesk/network/app_exception.dart';

import '../libs/api_provider/ticket_api.dart';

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

  Future getCategorys() async {
    try {
      var data = await api.getCategorys();
      return data['data']['data'];
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }

  //update label
  Future updateLabelsRepo({required int id}) async {
    try {
      return await api.updateLabels(id: id);
    } on AppException catch (e) {
      Future.error(e.toString());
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
