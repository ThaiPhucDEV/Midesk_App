import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/model/home/ticket/new_ticket/department.dart';
import 'package:midesk/model/home/ticket/ticket/tickets.dart';
import 'package:midesk/model/user/user_locator.dart';
import 'package:path_provider/path_provider.dart';

import '../../model/chat/MessageDetail.dart';
import '../../model/home/ticket/ticket/tags.dart';
import '../../model/home/ticket/ticket/ticket_model.dart';
import '../service_singleton.dart';

class IsarService<T> {
  // case1
  late Future<Isar> db;

  IsarService() {
    db = openDB();
  }

  //case2
  //singleton
  // static final IsarService _isarService = IsarService._internal();

  // IsarService._internal();//IsarService._();

  // factory IsarService() {
  //   return _isarService;
  // }

  Future<Isar> openDB() async {
    if (Isar.instanceNames.isEmpty) {
      final dir = await getApplicationDocumentsDirectory();
      await Isar.open([
        TicketsSchema,
        ChatMessageSchema,
        BaseMessengerSchema,
        DataSchema,
        TicketdetailSchema,
        ContactsSchema,
        DepartmentsSchema,
        AssignAgentsSchema,
        TagsChatSchema
      ],
          // inspector: true,
          directory: dir.path);
    }
    return Future.value(Isar.getInstance());
  }

  saveTagsChat(TagsChat data) async {
    await openDB().then((value) {
      value.writeTxn(() => value.tagsChats.put(data));
      print('tagsChat $data');
    });
  }

  Future<List<TagsChat>> getTagsChat() async {
    return await openDB().then((value) async {
      var data = await value.tagsChats.where().findAll();
      if (data.isEmpty) {
        return [];
      } else {
        return data;
      }
    });
  }

  updateTickets(ListenTicket newData) async {
    debugPrint('UPDATE TICKET');
    await openDB().then((value) async {
      var data = await value.tickets
          .where()
          .filter()
          .idEqualTo(newData.ticketId)
          .findAll();
      if (data.isNotEmpty) {
        String dd = newData.content.status[0].toUpperCase();
        String aa = newData.content.status.substring(1);

        String status = "$dd$aa";
        Tickets ticket = Tickets(
          getTicketsComment:
              GetTicketsComment(content: newData.content.content),
          assignAgent: int.parse(newData.content.assignAgent.id),
          status: status,
          title: newData.content.title,
          ticketId: data.first.ticketId,
          datecreate: data.first.datecreate,
          firstNotify: FirstNotify(hasView: false),
          requesterInfo:
              RequesterInfo(fullname: data.first.requesterInfo.fullname),
          getTicketsAssign:
              GetTicketsAssign(fullname: newData.content.assignAgent.name),
          dateupdate: data.first.dateupdate,
          id: newData.ticketId,
          channel: data.first.channel,
          createby: newData.content.createby.name,
          priority: newData.content.priority.id == 'null'
              ? 0
              : int.parse(newData.content.priority.id),
        );
        value.writeTxn(() async {
          log('UPDATE TICKET2 $ticket');
          await value.tickets.put(ticket);
        });
      }
    });
  }

  Future<void> updateDeleteTicket(int id) async {
    await openDB().then((value) async {
      var data = await value.tickets.where().filter().idEqualTo(id).findFirst();
      // var data = await value.chatMessages.where().filter().id_keyContains(id).findFirst();
      log('object delete ticket $data');
      if (data != null) {
        Tickets output = data.copyWith(isDeleted: 1);
        value.writeTxn(() async {
          log('UPDATE DELETE SUCESS $output');
          await value.tickets.put(output);
          await value.ticketdetails.delete(id);
          // print('data update : ${data.flag}');
        });
      }
    });
  }

  Future<List<Tickets>> getTicketOfMe() async {
    var idUser = 1047;

    return await openDB().then((value) async {
      return await value.tickets
          .where()
          .filter()
          .assignAgentEqualTo(idUser)
          .not()
          .statusContains('Solved')
          .isDeletedEqualTo(0)
          .sortByDatecreateDesc()
          .findAll();
    });
  }

  Future<List<Tickets>> getTicketFilter(
      int idUser, int index, List<int> idAssignTeam,
      {List<int>? idTicketFl,
      String dataChannel = "",
      bool? selectChannel}) async {
    List<Tickets> tickets = [];
    await openDB().then((value) async {
      switch (index) {
        case 0:
          // selectChannel ?? false
          //     ? tickets = await value.tickets
          //         .where()
          //         .filter()
          //         .assignAgentEqualTo(idUser)
          //         .not()
          //         .statusContains('Solved')
          //         .and()
          //         .channelEqualTo(dataChannel.toLowerCase())
          //         .sortByDatecreateDesc()
          //         .findAll()
          //     :
          tickets = await value.tickets
              .where()
              .filter()
              .assignAgentEqualTo(idUser)
              .not()
              .statusContains('Solved')
              .isDeletedEqualTo(0)
              .sortByDatecreateDesc()
              .findAll();
          break;
        case 1:
          /*
          idAssignTeam.add(0);
          for (int item in idAssignTeam) {
            tickets = await value.tickets
                .where()
                .filter()
                .assignTeamEqualTo(item)
                .or()
                .assignAgentEqualTo(idUser)
                .or()
                .not()
                .statusContains('Solved')
                .sortByDatecreateDesc()
                .findAll();
          }
          break;
*/
          idAssignTeam.add(0);
          List<Tickets> tickets2 = [];
          for (int item in idAssignTeam) {
            tickets2 = await value.tickets
                .where()
                .filter()
                .assignTeamEqualTo(item)
                .or()
                .assignAgentEqualTo(idUser)
                .not()
                .statusContains('Solved')
                .and()
                .isDeletedEqualTo(0)
                .sortByDatecreateDesc()
                .findAll();
          }
          // tickets = [];
          tickets = tickets2;
          break;
        case 2:
          // selectChannel ?? false
          //     ? tickets = await value.tickets
          //         .where()
          //         .filter()
          //         .assignAgentEqualTo(0)
          //         .and()
          //         .assignTeamEqualTo(0)
          //         .channelEqualTo(dataChannel.toLowerCase())
          //         .sortByDatecreateDesc()
          //         .findAll()
          //     :
          tickets = await value.tickets
              .where()
              .filter()
              .assignAgentEqualTo(0)
              .and()
              .assignTeamEqualTo(0)
              .isDeletedEqualTo(0)
              .sortByDatecreateDesc()
              .findAll();
          break;
        case 3:
          tickets = await value.tickets
              .where()
              .filter()
              .statusEqualTo('Pending')
              .isDeletedEqualTo(0)
              .sortByDatecreateDesc()
              .findAll();
          break;
        case 4:
          // tickets = selectChannel ?? false
          //     ? await value.tickets
          //         .where()
          //         .filter()
          //         .statusContains('Solved')
          //         .channelContains(dataChannel.toLowerCase())
          //         .sortByDatecreateDesc()
          //         .findAll()
          //     :
          tickets = await value.tickets
              .where()
              .filter()
              .statusContains('Solved')
              .isDeletedEqualTo(0)
              .sortByDatecreateDesc()
              .findAll();
          break;
        case 5:
          List<Tickets> result = [];
          for (var i in idTicketFl!) {
            result = await value.tickets
                .where()
                .filter()
                .idEqualTo(i)
                .isDeletedEqualTo(0)
                .sortByDatecreateDesc()
                .findAll();
            tickets.addAll(result);
          }
          break;
        case 6:
          tickets = await value.tickets
              .where()
              .filter()
              .createbyEqualTo('$idUser')
              .and()
              .isDeletedEqualTo(0)
              .sortByDatecreateDesc()
              .findAll();
          break;
        case 7:
          tickets = await value.tickets
              .where()
              .filter()
              .statusContains('Closed')
              .isDeletedEqualTo(0)
              .sortByDateupdateDesc()
              .findAll();
          break;
        case 8:
          tickets = await value.tickets
              .filter()
              .isDeletedEqualTo(1)
              .sortByIsDeleteDateDesc()
              .findAll();

          break;
        // case 9:
        //   tickets =
        //       await value.tickets.where().filter().channelEqualTo(dataChannel.toLowerCase()).sortByDatecreateDesc().findAll();
        //   break;
      }
    });
    return tickets;
  }

  Future saveTicketDetail(Ticketdetail ticket) async {
    await openDB().then((isar) {
      isar.writeTxnSync(() {
        isar.ticketdetails.putSync(ticket);
      });
    });
  }

  Future<Ticketdetail> getTicketDetail(int idTicket) async {
    return await openDB().then((isar) async {
      var result = await isar.ticketdetails
          .where()
          .filter()
          .idEqualTo(idTicket)
          .findFirst();
      if (result != null) {
        return result;
      } else {
        return const Ticketdetail.empty();
      }
    });
  }

  // Future<Ticketdetail> getTicketDetailByTitle(String title) async {
  //   return await openDB().then((isar) async {
  //     var result = await isar.ticketdetails.where().filter().titleContains(title).findFirst();
  //     if (result != null) {
  //       return result;
  //     } else {
  //       return const Ticketdetail.empty();
  //     }
  //   });
  // }

  Future notifyCloseChat(String idChats) async {
    await openDB().then((value) async {
      var data = await value.chatMessages
          .where()
          .filter()
          .id_keyContains(idChats)
          .findFirst();
      if (data != null) {
        data.flag = 1;
        value.writeTxnSync(() {
          value.chatMessages.putSync(data);
          print('data update : ${data.flag}');
        });
      }
    });
  }

  //change state of variable seen

  Future updateSeenChat(String idChats) async {
    openDB().then((value) async {
      var data = await value.chatMessages
          .where()
          .filter()
          .id_keyContains(idChats)
          .findFirst();
      if (data != null) {
        if (data.seen) return;
        data.seen = true;
        value.writeTxnSync(() => value.chatMessages.putSync(data));
        print('updateSeenChat ==> ${data.seen}');
      }
    });
  }

  Future plushNew(String id, List<ChatMessage> data) async {
    await openDB().then((value) async {});
  }

  Future checkDataExists(ChatMessage data, String location) async {
    openDB().then((value) {
      value.writeTxn(() => value.chatMessages.put(data));
      // IsarService().checkTime();
      print('$location:: DATA DUOC SAVE ==>$data');
    });
  }

  Future deleteTickets(List<int> data) async {
    await openDB().then((value) async {
      value.writeTxn(() async {
        await value.tickets.deleteAll(data);
        print('DATA tickets ==>$data');
      });
    });
  }

  Future deleteChatMessage(String idKey) async {
    await openDB().then((value) async {
      value.writeTxn(() async {
        var data = await value.chatMessages
            .filter()
            .id_keyContains(idKey)
            .deleteFirst();
        print('DATA tickets ==>$data');
      });
    });
  }

  Future deleteAllIsar() async {
    await openDB().then((isar) async {
      isar.writeTxn(() async {
        await isar.clear();
        // await isar.contacts.where().deleteAll();
        // await value.baseMessengers.where().deleteAll();
        // await value.ticketdetails.where().deleteAll();
        // await value.chatMessages.where().deleteAll();
        // await value.departments.where().deleteAll();
        // await value.assignAgents.where().deleteAll();
        // await value.contacts.where().deleteAll();
        // await value.datas.where().deleteAll();
        // await value.tagsChats.where().deleteAll();
        print('REMOVE ALL ISAR SUCCESS');
      });
    });
  }

  Future deleteTicketDetail(int data) async {
    await openDB().then((value) async {
      value.writeTxn(() async {
        await value.ticketdetails.delete(data);
        print('DATA delete merge ==>$data');
        await value.tickets.delete(data);
        print('DATA tickets ==>$data');
      });
      // IsarService().checkTime();
    });
  }

  Future restoreTicket(int data) async {
    await openDB().then((value) async {
      var dataOutput =
          await value.tickets.where().filter().idEqualTo(data).findFirst();
      log('dataOutput SUCCESS $dataOutput');
      if (dataOutput != null) {
        value.writeTxn(() async {
          Tickets output = dataOutput.copyWith(isDeleted: 0);
          await value.tickets.put(output);
          await value.ticketdetails.delete(data);
          log('restoreTicket SUCCESS $output');
        });
      }
      // IsarService().checkTime();
    });
  }

  Future deleteDetailTicket(int data) async {
    await openDB().then((value) async {
      value.writeTxn(() async {
        await value.ticketdetails.delete(data);
        print('DATA ticketdetails ==>$data');
      });
      // IsarService().checkTime();
    });
  }

  Future deleteAllDetailTicket() async {
    await openDB().then((value) async {
      value.writeTxn(() async {
        var result = await value.ticketdetails
            .where()
            .filter()
            .ticketIdContains('*')
            .deleteAll();
        print('DATA deleteAllDetailTicket ==>$result');
      });
      // IsarService().checkTime();
    });
  }

  Future saveAllChatMessage({required ChatMessage data}) async {
    // await checkDataExists(data);
  }

  //Requesters
  Future saveAllContacts({required Contacts data}) async {
    await openDB().then((value) async {
      value.writeTxn(() => value.contacts.put(data));
      // IsarService().checkTime();
      print('saveAllContacts data -----------------');
    });
  }

  //Depatments
  Future saveDepartments({required List<Departments> data}) async {
    await openDB().then((value) async {
      value.writeTxn(() => value.departments.putAll(data));
      print('saveDepartments ==>$data');
    });
  }

  //get Depatments
  Future getDepartments() async {
    return await openDB().then((value) async {
      return await value.departments.where().findAll();
    });
  }

  //save List Agent
  Future saveAgents({required List<AssignAgents> data}) async {
    await openDB().then((value) async {
      value.writeTxn(() async {
        for (var item in data) {
          var db = await value.assignAgents
              .where()
              .filter()
              .nameEqualTo(item.name)
              .findAll();
          if (db.isEmpty) {
            return value.assignAgents.putAll(data);
          } else {
            for (var c in db) {
              if (c.name == item.name && c.teamId != item.teamId) {
                // if () {
                return value.assignAgents.putAll(data);
                // }
              }
            }
          }
        }
      });
      print('saveAgents ==>$data');
    });
  }

  //get Agents
  Future getAgentsByDepartment(int id) async {
    return await openDB().then((value) async {
      return await value.assignAgents
          .where()
          .filter()
          .teamIdEqualTo(id)
          .findAll();
    });
  } //get All Agents

  Future getAllAgent(int id) async {
    return await openDB().then((value) async {
      return await value.assignAgents
          .where()
          .filter()
          .teamIdEqualTo(id)
          .findAll();
    });
  }
  // Future getAgentsByDepartment({required int idDepartment}) async {
  //   await openDB().then((value) async {
  //     return await value.departments.where().findAll();
  //   });
  // }

  //get Requesters
  Future<Contacts> getAllContacts() async {
    return await openDB().then((value) async {
      var result =
          await value.contacts.where().filter().idEqualTo(-1).findFirst();
      if (result != null) {
        print('value getAllContacts ${result.data.length}');
        return result;
      }
      return Contacts.empty();
    });
  }

  // updateTags(int id, Tags tags) async {
  //   await openDB().then((value) async {
  //     var data = await value.chatMessages
  //         .where()
  //         .filter()
  //         .idEqualTo(id)
  //         .tag((q) => q.idTagEqualTo(tags.idTag));
  //     data;
  //     value.writeTxn(() {
  //       return value.tags.put(tags);
  //     });
  //   });
  // }

  // Future saveAllTags(List<Tags> newTags) async {
  //   await openDB().then((value) async {
  //     for (final item in newTags) {
  //       print(' Nếu TAG chưa tồn tại, thêm mới tag');
  //       value.writeTxnSync(() async {
  //         value.tags.putSync(item);
  //       });
  //       // Kiểm tra xem tag có tồn tại trong cơ sở dữ liệu không
  //       // final existingTag =
  //       //     value.tags.where().filter().idTagEqualTo(item.idTag).findAllSync();
  //       // if (existingTag.isNotEmpty) {
  //       //   print("existingTag.isNotEmpty");
  //       //   for (var item1 in existingTag) {
  //       //     for (var item2 in newTags) {
  //       //       if (item1.idTag == item2.idTag) {
  //       //         print('data dc update ' + item2.toString());
  //       //         value.writeTxnSync(() {
  //       //           value.tags.putSync(item2);
  //       //         });
  //       //       }
  //       //     }
  //       //   }
  //       // } else {
  //       //   print(' Nếu TAG chưa tồn tại, thêm mới tag');
  //       //   value.writeTxnSync(() {
  //       //     value.tags.putSync(item);
  //       //   });
  //       // }
  //     }
  //   });
  // }

  Future saveData(Data data) async {
    await openDB().then((value) async {
      value.writeTxn(() async {
        value.datas.put(data);
      });
    });
  }

  Future<Data> getDataById(String idSearch) async {
    return await openDB().then((value) async {
      var result =
          await value.datas.where().filter().idKeyEqualTo(idSearch).findFirst();
      if (result != null) {
        return result;
      }
      return Data();
    });
  }

  Future<ChatContact> getContactById(String idSearch) async {
    return await openDB().then((value) async {
      var result = ChatContact();
      var valueQuery =
          await value.datas.where().filter().idKeyEqualTo(idSearch).findFirst();
      if (valueQuery != null) {
        result = valueQuery.chatContact;
        return result;
      } else {
        return result;
      }
    });
  }

  // Future<ChatContact> updateContact(
  //     ChatContact contact, String idSearch) async {
  //   return await openDB().then((value) async {
  //     var result = ChatContact();
  //     var valueQuery =
  //         await value.datas.where().filter().idKeyEqualTo(idSearch).findFirst();
  //     if (valueQuery != null) {
  //       // result = valueQuery.chatContact.put;
  //       value.writeTxnSync(() {
  //         // valueQuery.chatContact
  //         // value.datas.putAllSync(valueQuery.chatContact);
  //       });
  //       return result;
  //     } else {
  //       return result;
  //     }
  //   });
  // }

  Future saveDetailChats(BaseMessenger data) async {
    await openDB().then((value) async {
      value.writeTxn(() async {
        log('save detail chat ::: $data');
        value.baseMessengers.put(data);
      });
    });
  }

  Future changeSeenChatMessage(String id) async {
    await IsarService().openDB().then((value) async {
      var data = await value.chatMessages
          .where()
          .filter()
          .id_keyEqualTo(id)
          .findFirst();
      if (data != null) {
        final newData = ChatMessage(
            assign_name: data.assign_name,
            avatar: data.avatar,
            channel: data.channel,
            datecreate: data.datecreate,
            countNew: data.countNew,
            email: data.email,
            flag: data.flag,
            groupid: data.groupid,
            id: data.id,
            id_channel: data.id_channel,
            id_key: data.id_key,
            id_page: data.id_page,
            message: data.message,
            name: data.name,
            phone: data.phone,
            reply: data.reply,
            seen: true,
            tags: data.tags,
            type: data.type,
            typeChat: data.typeChat);
        value.writeTxn(() async {
          await value.chatMessages.put(newData);
          print('data update $newData');
        });
      }
    });
  }

  Future<List<BaseMessenger>> getDetailChat(String id) async {
    return await openDB().then((isar) async {
      List<BaseMessenger> data = await isar.baseMessengers
          .filter()
          .idKeyEqualTo(id)
          .or()
          .keyIdContains(id)
          .sortByDatecreateDesc()
          .limit(10)
          .findAll();
      // if (dataChat.isNotEmpty) {
      //   for (var item in dataChat) {
      //     data.removeWhere((e) => e.datecreate == item.datecreate);
      //   }
      // }
      return data;
    });
  }

  Future<List<BaseMessenger>> getDetailChatAddNew(String id) async {
    return await openDB().then((isar) async {
      List<BaseMessenger> data = await isar.baseMessengers
          .filter()
          .idKeyEqualTo(id)
          .or()
          .keyIdContains(id)
          .sortByDatecreateDesc()
          .limit(10)
          .findAll();
      return data;
    });
  }

  Future<List<BaseMessenger>> getDetailChatLoadMore(
      String id, int offset) async {
    return await openDB().then((isar) async {
      List<BaseMessenger> data = await isar.baseMessengers
          .where()
          .filter()
          .idKeyEqualTo(id)
          .or()
          .keyIdContains(id)
          .sortByDatecreateDesc()
          .offset(offset)
          .limit(10)
          .findAll();
      return data;
    });
  }

  Future checkTime() async {
    final isar = await openDB();
    var dataChat = isar.chatMessages;
    // isar.chatMessages.where().deleteAll();
    isar.writeTxn(() async {
      int timeInput = DateTime.now()
          .subtract(const Duration(days: 30))
          .millisecondsSinceEpoch;
      int newTime = (timeInput / 1000).floor(); //convert short time
      dataChat.where().filter().datecreateLessThan(newTime).deleteAll();
    });
    // return dataChat.where().sortByDatecreateDesc().findAll();
  }

  Future checkTimeSolved() async {
    final isar = await openDB();
    var dataChat = isar.chatMessages;

    // isar.chatMessages.where().deleteAll();
    isar.writeTxn(() async {
      int timeInput = DateTime.now()
          .subtract(const Duration(days: 30))
          .millisecondsSinceEpoch;
      int newTime = (timeInput / 1000).floor(); //convert short time
      return dataChat
          .where()
          .filter()
          .flagEqualTo(1)
          .and()
          .groupidEqualTo(2)
          .datecreateLessThan(newTime)
          .deleteAll();
    });
    // return dataChat.where().sortByDatecreateDesc().findAll();
  }

  deleteAll() async {
    final isar = await openDB();
    isar.writeTxnSync(() {
      // isar.tags.clearSync();
      isar.chatMessages.clearSync();
    });
    return isar.chatMessages.where().findAll();
  }

  Future<List<ChatMessage>> getAllChat() async {
    final isar = await openDB();
    var data = isar.chatMessages;
    return await data.where().sortByDatecreateDesc().findAll();
  }

  Future<List<ChatMessage>> getListInboxFromFacebook() async {
    return await openDB().then((isar) {
      var data = isar.chatMessages;
      // var result = data.where().filter().flagEqualTo(0).typeContains('comment').sortByDatecreateDesc().findAll(); //get comment
      var result = data
          .where()
          .filter()
          .channelContains('facebook')
          .and()
          .typeContains('inbox')
          .flagEqualTo(0)
          .sortByDatecreateDesc()
          .findAll(); //get inbox
      result.then((value) {
        log('data getAllChatFromComment ===> $value');
      });
      return result;
    });
  }

  Future<List<ChatMessage>> getListCommentFromFacebook() async {
    return await openDB().then((isar) {
      var data = isar.chatMessages;
      var result = data
          .where()
          .filter()
          .flagEqualTo(0)
          .typeContains('comment')
          .sortByDatecreateDesc()
          .findAll(); //get comment
      result.then((value) {
        log('data getAllChatFromComment ===> $value');
      });
      return result;
    });
  }

  Future<List<ChatMessage>> getAllChatZalo() async {
    return await openDB().then((isar) {
      var data = isar.chatMessages;
      // var result = data.where().filter().flagEqualTo(0).typeContains('comment').sortByDatecreateDesc().findAll(); //get comment
      var result = data
          .where()
          .filter()
          .channelStartsWith('zalo')
          .flagEqualTo(0)
          .sortByDatecreateDesc()
          .findAll(); //get inbox
      result.then((value) {
        log('data getAllChatZalo ===> $value');
      });
      return result;
    });
  }

  Future<List<ChatMessage>> getAllChatType(String condition,
      {bool isComment = false}) async {
    int idGroup = locator.get<UserLocator>().getGroupId();
    log('getalltype:::: $condition');
    return await openDB().then((isar) {
      var data = isar.chatMessages;
      return data
          .filter()
          // .typeContains(condition)
          // .or()
          // .channelContains('chat')
          // .and()
          .flagEqualTo(0)
          .and()
          .groupidEqualTo(idGroup)
          .sortByDatecreateDesc()
          .findAll();
    });
  }

  Future<List<ChatMessage>> getAllChatChannel() async {
    return await openDB().then((isar) {
      var data = isar.chatMessages;
      return data
          .filter()
          .channelContains("chat")
          .and()
          .flagEqualTo(0)
          .sortByDatecreateDesc()
          .findAll();
    });
  }

  Future<List<ChatMessage>> getChatFlag() async {
    int idGroup = locator.get<UserLocator>().getGroupId();
    return await openDB().then((isar) {
      // int timeInput = DateTime.now().subtract(const Duration(days: 30)).millisecondsSinceEpoch;
      // int newTime = (timeInput / 1000).floor();
      // isar.chatMessages.where().filter().flagEqualTo(1).and().groupidEqualTo(2).datecreateLessThan(newTime).deleteAll();
      return isar.chatMessages
          .where()
          .filter()
          .flagEqualTo(1)
          .and()
          .groupidEqualTo(idGroup)
          .sortByDatecreateDesc()
          .findAll();
    });
  }

  Future<List<Tickets>> getAllTickets() async {
    final isar = await openDB();
    var data = isar.tickets;
    var ss = await data.where().sortByDatecreate().findAll();
    log('ss1 $ss');
    return ss;
  }

  Future insertData(List<T> data) async {
    print(data.toString());
    final isar = await openDB();
    isar.writeTxn(() async {
      if (T is List<ChatMessage>)
        await isar.chatMessages.putAll(data as List<ChatMessage>);
      isar.chatMessages.where().deleteAll();

      if (T is List<Tags>) {
        print('data is tags');
        // await isar.tags.putAll(data as List<Tags>);
      }
    });

    // TODO: implement insertData
  }

  Future saveAllTickets(List<Tickets> data) async {
    final isar = await openDB();
    isar.writeTxn(() async {
      await isar.tickets.putAll(data);
    });
  }
}

//   Future<void> saveTagToLocal(List<Tags> datas) async {
//     //check tags isNotempty?
//     // if (isar.tags.count() == 0) {
//     print('SAVE DATA tag $datas');
//     if ((await isar.tags.count()) == 0) {
//       isar.writeTxn(() async {
//         await isar.tags.putAll(datas);
//       });
//     }
//   }

//   Future<bool> isExistsTag() async {
//     return ((await isar.tags.count()) == 0) ? true : false;
//   }

//   // Future<void> saveCategoryToLocal(List<NestedCategoryItem> datas) async {
//   //   // var collection = CategoryCollection.fromCategories(datas);
//   //   var newData = datas.map((e) => CategoryCollection.fromSth(e)).toList();
//   //   // final count = await isar.categoryCollections.count();
//   //   // if (count == 0) {
//   //   isar.writeTxn(() async {
//   //     // await isar.categoryCollections.putAll(newData);
//   //   });
//   //   // }
//   //   print('VALUE COUNT $datas' + "DATA COLLECTION $collection");
//   // }

//   // Future<List<NestedCategoryItem>> getAllCategory() async {
//   //   var data = isar.collection<NestedCategoryItem>();
//   //   return await data.where().findAll();
//   // }
// }
