import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/respository/contacts_repository.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import '../../../model/chat/MessageDetail.dart';
import '../../../model/home/contacts/contact.dart';
import '../../../model/home/ticket/ticket/tags.dart';
import '../../../screen/home_screen/bottomNav/customer/item_customer/item_sms.dart';
import '../../../screen/home_screen/bottomNav/customer/screen_profile.dart';
import '../../../utils/app_string.dart';

part 'contact_state.dart';

class ContactsCubit extends Cubit<ContactsState> {
  ContactsCubit(this.contactsRepo)
      : super(ContactsState(fieldOA: FieldsOA(key: [], title: '')));
  late ContactsRepo contactsRepo;
//list relationship
  void getRelationships() async {
    var data = await contactsRepo.getRelationships();
    emit(state.copyWith(relationships: data, status: StateContact.success));
  }

  void selectTypeSend(TypeSend data) {
    emit(state.copyWith(typeSend: data, status: StateContact.success));
  }

/*
  BranchSMS branch,
  TypeSend typeSend,
  String name,
  dynamic number,
  dynamic content,
  dynamic idContact,
*/
  void sendSMS(String content) async {
    await contactsRepo
        .sendSMS(state.branch, state.typeSend, state.phoneNumber,
            state.contact.fullname, content, state.contact.id.toString())
        .then((value) {
      emit(state.copyWith(
          status: StateContact.actionSuccess, message: 'Successfully'));
    }).onError((error, stackTrace) {
      emit(state.copyWith(
          status: StateContact.actionFailure, message: 'Failed'));
    });
  }

  void getApiDropdown() async {
    emit(state.copyWith(
      status: StateContact.loading,
    ));
    await contactsRepo.getBranchSMS().then((value) {
      emit(state.copyWith(mainSms: value));
      emit(state.copyWith(
        mainSms: value,
        branchSMS: state.mainSms.branchs,
        branch: state.mainSms.branchs.firstOrNull,
        datas: state.mainSms.sms,
        typeSend: state.mainSms.typeSends.firstOrNull,
        status: StateContact.success,
        // sms: state.mainSms.sms.first
      ));
    });
    // List<SMS> sms =
    //     (ds['template'] as List).map((e) => SMS.fromJson(e)).toList();
    // dataInput = (drops['data']['data'] as List)
    //     .map((e) => FieldsOA.fromJson(e))
    //     .toList();
    await contactsRepo.getOaZNS().then((value) {
      emit(state.copyWith(
          status: StateContact.success,
          listFieldOA: value,
          // dataa: aa.first,
          datas: state.mainSms.sms));
      Future.delayed(const Duration(seconds: 1), () {
        emit(state.copyWith(
            status: StateContact.success, fieldOA: state.listFieldOA.first));
      });
    });
  }

  selectBranch(BranchSMS data) {
    emit(state.copyWith(branch: data));
  }

  void selectFields(FieldsZNS data) {
    emit(state.copyWith(
        fieldsZNS: data,
        status: StateContact.success,
        fields: data.listParams,
        content: data.content));
  }

  void selectFieldOA(FieldsOA data) {
    // ignore: sdk_version_since
    emit(state.copyWith(
        fieldOA: data,
        content: "",
        fieldsZNS: data.key.firstOrNull,
        status: StateContact.success));
  }

  void clearFields() {
    emit(state.copyWith(fields: [], status: StateContact.success));
  }

  changeSms(SMS data) {
    emit(state.copyWith(sms: data));
  }

  Map<String, dynamic> ds = {
    "data": [
      {
        "title": 'Gửi thông báo nợ đến hạng',
        "content": "Tin nhắn chúc mừng sinh nhật "
      },
      {
        "title": 'Gửi thông báo nợ đến hạng2',
        "content": "Tin nhắn chúc mừng sinh nhật22 "
      },
      {
        "title": 'Gửi thông báo nợ đến hạng3Gửi thông báo nợ đến hạng3',
        "content": "Tin nhắn chúc mừng sinh nhật22 "
      },
      {
        "title": 'Gửi thông báo nợ đến hạng4',
        "content": "Tin nhắn chúc mừng sinh nhật22 "
      }
    ]
  };
  Map<String, dynamic> oa1 = {
    "title": "Mitek",
    "dataOA": [
      {
        "title": "Xác nhận tiếp nhận yêu cầu cần hỗ trợ 2424 23224",
        "content":
            "xác nhận tiếp nhận yêu cầu hỗ trợ 11xác nhận tiếp nhận yêu cầu hỗ trợ 11",
        "fields": [
          {"label": "custome_id", "hint": "custome_id"},
          {"label": "company_id", "hint": "company_id"}
        ]
      },
      {
        "title": "Thông báo khóa1",
        "content": "xác nhận tiếp nhận yêu cầu hỗ trợ11.",
        "fields": [
          {"label": "onwer_id", "hint": "onwer_id"},
          {"label": "ABCDE label4", "hint": "order_code"},
          {"label": "ABCDE label5", "hint": "product_id"}
        ]
      },
      {
        "title": "Thông báo mở dịch vụ1",
        "content": "xác nhận tiếp nhận yêu cầu hỗ trợ 11",
        "fields": [
          {"label": "ABCDE label11", "hint": "date"},
          {"label": "ABCDE label22", "hint": "late_name"},
          {"label": "ABCDE label33", "hint": "full_name"},
          {"label": "ABCDE label2", "hint": "cost"},
          {"label": "ABCDE label3", "hint": "code"}
        ]
      }
    ]
  };
  Map<String, dynamic> oa3 = {
    "title": "Midesk 2",
    "dataOA": [
      {
        "title": "Đánh giá sau khi hỗ trợ3",
        "content": "xác nhận tiếp nhận yêu cầu hỗ trợ 2",
        "fields": [
          {"label": "custome_id", "hint": "custome_id2"},
          {"label": "company_id", "hint": "company_id2"}
        ]
      },
      {
        "title": "Thông báo khóa 3",
        "content": "xác nhận tiếp nhận yêu cầu hỗ trợ 22",
        "fields": [
          {"label": "onwer_id", "hint": "onwer_id2"},
          {"label": "ABCDE label4", "hint": "order_code2"},
          {"label": "ABCDE label5", "hint": "product_id2"}
        ]
      },
      {
        "title": "Thông báo mở dịch vụ 3",
        "content": "xác nhận tiếp nhận yêu cầu hỗ trợ 22",
        "fields": [
          {"label": "ABCDE label33", "hint": "full_name2"},
          {"label": "ABCDE label2", "hint": "cost2"},
          {"label": "ABCDE label3", "hint": "code2"}
        ]
      }
    ]
  };

  Map<String, dynamic> oa2 = {
    "title": "Midesk",
    "dataOA": [
      {
        "title": "Đánh giá sau khi hỗ trợ2",
        "content": "xác nhận tiếp nhận yêu cầu hỗ  33",
        "fields": [
          {"label": "custome_id", "hint": "custome_id2"},
          {"label": "company_id", "hint": "company_id2"}
        ]
      },
      {
        "title": "Thông báo khóa2",
        "content": "xác nhận tiếp nhận yêu  33",
        "fields": [
          {"label": "onwer_id", "hint": "onwer_id2"},
          {"label": "ABCDE label4", "hint": "order_code2"},
          {"label": "ABCDE label5", "hint": "product_id2"}
        ]
      },
      {
        "title": "Thông báo mở dịch vụ2",
        "content": "xác nhận tiếp nhận yêu cầu hỗ trợ 33",
        "fields": [
          {"label": "ABCDE label33", "hint": "full_name2"},
          {"label": "ABCDE label2", "hint": "cost2"},
          {"label": "ABCDE label3", "hint": "code2"}
        ]
      }
    ]
  };
  List<String> drops2 = ["Xác nhận đơn hàng"];

  void resetTextFields() {
    emit(state.copyWith(
        status: StateContact.success, fieldOA: FieldsOA(key: [], title: '')));
  }

  void changeStateContact(Contact contact) {
    emit(state.copyWith(
        contact: state.contact.copyWith(phone: contact.phone),
        status: StateContact.success));
  }

  void changeValueCompany(String company, String email) {
    emit(state.copyWith(
        contact: state.contact.copyWith(getCustomer: state.contact.getCustomer),
        status: StateContact.success));
  }

  void getTags() async {
    var data = await contactsRepo.getTags();
    emit(state.copyWith(tags: data, status: StateContact.success));
  }

  void getGroup() async {
    var data = await contactsRepo.getGroup();
    print('data from group $data');
    emit(state.copyWith(group: data, status: StateContact.success));
  }

  void getOwners() async {
    var data = await contactsRepo.getOwners();
    emit(state.copyWith(owners: data, status: StateContact.success));
  }

  void getPhoneNumber(String data) {
    emit(state.copyWith(phoneNumber: data, status: StateContact.success));
  }

  //update contact
  void assignNewData(Contact contact) {
    emit(state.copyWith(contact: contact, status: StateContact.success));
  }

  createNewPhone({required int id}) {
    contactsRepo.createNewPhone(state.phone, id).then((value) {
      contactsRepo.fetchDetailContact(id).then((data) {
        resetPhone();
        emit(state.copyWith(
            status: StateContact.actionSuccess,
            message: 'Successfully',
            contact: state.contact.copyWith(phone: data.phone)));
      });
    }).onError((String error, stackTrace) {
      emit(state.copyWith(
          status: StateContact.actionFailure,
          message: "This phone already exists, Please try again! "));
    });
  }

  createNewEmail({required int id}) {
    contactsRepo.createNewEmail(state.email, id).then((value) {
      contactsRepo.fetchDetailContact(id).then((data) {
        resetEmail();
        emit(state.copyWith(
            status: StateContact.actionSuccess,
            message: 'Successfully',
            contact: state.contact.copyWith(email: data.email)));
      });
    }).onError((String error, stackTrace) {
      emit(state.copyWith(
          status: StateContact.actionFailure, message: "Failed"));
    });
  }

  deletePhone(int index) {
    contactsRepo.deletePhone(index, state.contact.id).then((value) {
      fetchDetailContacts(
          id: state.contact.id, refresh: false, type: typeContact.fromMain);
      emit(state.copyWith(
          status: StateContact.actionSuccess, message: "Successfully"));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(
          status: StateContact.actionFailure, message: "Failed"));
    });
  }

  deleteEmail(int index) {
    contactsRepo.deleteEmail(index, state.contact.id).then((value) {
      fetchDetailContacts(
          id: state.contact.id, refresh: false, type: typeContact.fromMain);
      emit(state.copyWith(
          status: StateContact.actionSuccess, message: "Successfully"));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(
          status: StateContact.actionFailure, message: "Failed"));
    });
  }

  resetPhone() {
    emit(state.copyWith(phone: "", status: StateContact.success));
  }

  resetEmail() {
    emit(state.copyWith(email: "", status: StateContact.success));
  }

  updatePositionAddress(
      {String? address,
      String? position,
      String? facebook,
      String idKey = '',
      String? zalo,
      int id = 0}) {
    contactsRepo
        .updatePositionAdress(
            address ?? state.contact.address,
            position ?? state.contact.position,
            facebook ?? state.contact.facebookName,
            zalo ?? state.contact.zaloName,
            state.contact.id)
        .then((value) {
      emit(state.copyWith(
          status: StateContact.actionSuccess,
          message: AppString.textSuccessfully,
          contact: state.contact.copyWith(
              address: address,
              position: position,
              facebookName: facebook,
              zaloName: zalo)));
      emit(state.copyWith(status: StateContact.success));
      // fetchDetailContacts(
      //     id: state.contact.id,
      //     refresh: false,
      //     idKey: idKey,
      //     type: typeContact.fromMain);
      // fetchDetailContacts(id: state.contact.id, refresh: false);
    }).onError((String error, stackTrace) {
      emit(state.copyWith(
          status: StateContact.actionFailure, message: "Failed"));
    });
  }

  Future updatePhoneEmail(
      {String? phone,
      String? email,
      required int id,
      int? indexEmail,
      int? indexPhone,
      int? idTag,
      int? idAssign}) async {
    contactsRepo
        .updatePhoneEmail(state.phone, state.email, id, indexEmail, indexPhone,
            idTag, idAssign)
        .then((value) {
      contactsRepo.fetchDetailContact(id).then((data) {
        resetPhone();
        resetEmail();
        emit(state.copyWith(
            contact: data,
            status: StateContact.actionSuccess,
            message: AppString.textSuccessfully));
        emit(state.copyWith(status: StateContact.success));
      });
    }).onError((String error, stackTrace) {
      emit(state.copyWith(
          status: StateContact.actionFailure, message: "Failed"));
    });
  }

  changeNewPhone({required String phone}) {
    emit(state.copyWith(phone: phone, status: StateContact.success));
  }

  changeNewEmail({required String email}) {
    emit(state.copyWith(email: email, status: StateContact.success));
  }

  //updateContact
  changeValueContact({
    String? phone,
    String? company,
    String? position,
    String? email,
    int? index,
  }) {
    // if (company != '') {
    String dbCompany = company ?? "";
    if (dbCompany != "") {
      List<GetCustomer> data = state.contact.getCustomer.map((e) {
        if (state.contact.getCustomer.indexOf(e) == index) {
          return e.copyWith(fullname: company);
        }
        return e;
      }).toList();
      emit(state.copyWith(
          contact: state.contact.copyWith(getCustomer: data),
          status: StateContact.success));
    }

    String dbPhone = phone ?? "";
    if (dbPhone != "") {
      state.contact.phone.map((e) {
        if (state.contact.phone.indexOf(e) == index) {
          if (phone != null) {
            e = phone;
            emit(state.copyWith(
                index: index, phone: e, status: StateContact.success));
          }
        }
      }).toList();
      // updatePhoneEmail(
      //     phone: phone ?? "", id: state.contact.id, indexPhone: index);

      // emit(state.copyWith(
      //     contact: state.contact.copyWith(phone: state.contact.phone)));
    }

    String dbEmail = email ?? "";
    if (dbEmail != "") {
      state.contact.email.map((e) {
        if (state.contact.email.indexOf(e) == index) {
          if (email != null) {
            e = email;
            emit(state.copyWith(email: e));
            print('==data emaixl' + state.email);
          }
        }
      }).toList();
    }
    // emit(state.copyWith(contact: state.contact.copyWith(phone: dataa)));
  }

  // list contacts
  loadMoreContacts(String data) async {
    emit(state.copyWith(canLoadmore: true));
    if (state.canLoadmore == false) {
      return;
    }
    emit(state.copyWith(page: state.page + 1));

    await contactsRepo
        .fetchContacts(page: state.page, search: data)
        .then((value) {
      var newData = value['data']['data'] != null
          ? (value['data']['data'] as List)
              .map((e) => DataContacts.fromJson(e))
              .toList()
          : [];

      int lengthTotal = value['data']['total'];
      int lengthTo = value['data']['to'] ?? value['data']['total'];

      emit(
        state.copyWith(
            status: StateContact.success,
            contacts: [...state.contacts, ...newData],
            canLoadmore: true,
            page: state.page),
      );
      if (lengthTo == lengthTotal) {
        emit(state.copyWith(canLoadmore: false, status: StateContact.success));
      } else {
        emit(state.copyWith(canLoadmore: true, status: StateContact.success));
      }
      emit(state.copyWith(status: StateContact.success));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateContact.failure, message: error));
    });
  }

  isEdit(bool check) {
    emit(state.copyWith(isEdit: !check, status: StateContact.success));
  }

  Future deleteContact(int id) async {
    await contactsRepo.deleteContactRepo(id).then((value) {
      emit(state.copyWith(
        status: StateContact.actionSuccess,
        message: 'Successfully!',
      ));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(
        status: StateContact.actionFailure,
        message: 'Failed',
      ));
    });
  }

  Future fetchContacts({int page = 1, bool refresh = false}) async {
    emit(state.copyWith(page: 1));
    if (refresh == true) {
      emit(state.copyWith(status: StateContact.loading, contacts: [], page: 1));
    }
    await contactsRepo.fetchContacts(page: page).then((value) {
      int lengthTotal = value['data']['total'] ?? 0;
      int lengthTo = value['data']['to'] ?? 0;
      List<DataContacts> data = value['data']['data'] != null
          ? (value['data']['data'] as List)
              .map((e) => DataContacts.fromJson(e))
              .toList()
          : [];
      if (lengthTo == lengthTotal) {
        emit(state.copyWith(canLoadmore: false));
      } else {
        emit(state.copyWith(canLoadmore: true));
      }
      emit(state.copyWith(status: StateContact.success, contacts: data));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateContact.failure, message: error));
    });
  }

  // //create contact
  // Future createContactCubit({required DataContacts contact}) async {
  //   await contactsRepo
  //       .createContactRepo(contact: contact)
  //       .then((value) =>
  //           emit(state.copyWith(status: StateStatusContact.submited)))
  //       .onError((String error, stackTrace) {
  //     emit(state.copyWith(status: StateStatusContact.failure, message: error));
  //   });
  // }

  Future fetchDetailContacts(
      {int id = 315770,
      bool refresh = true,
      String idKey = '',
      typeContact type = typeContact.fromChat}) async {
    initCompany();
    if (type == typeContact.fromChat) {
      emit(state.copyWith(status: StateContact.loading));
      await IsarService().getContactById(idKey).then((value) async {
        var rs = ChatContact.convertChatContact(value);
        emit(state.copyWith(status: StateContact.success, contact: rs));
      });
    } else {
      // emit(state.copyWith(status: StateContact.loading));
      if (refresh == true) {
        emit(state.copyWith(status: StateContact.loading));
      }
      // emit(state.copyWith(status: StateStatusContact.loading));
      await contactsRepo.fetchDetailContact(id).then((value) {
        emit(state.copyWith(status: StateContact.success, contact: value));
      }).onError((String error, stackTrace) {
        emit(state.copyWith(status: StateContact.failure, message: error));
      });
    }
  }

  Future searchContactsCubit({required String data}) async {
    emit(state.copyWith(status: StateContact.loadingSearch));
    await contactsRepo.searchContactsRepo(data).then((value) {
      var newValue = (value['data']['data'] as List)
          .map((e) => DataContacts.fromJson(e))
          .toList();

      int lengthTo = value['data']['to'];
      int lengthTotal = value['data']['total'];
      if (lengthTo == lengthTotal) {
        emit(state.copyWith(canLoadmore: false));
      } else {
        emit(state.copyWith(canLoadmore: true));
      }

      emit(state.copyWith(contacts: newValue, status: StateContact.success));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateContact.failure, message: error));
    });
  }

  void initCompany() {
    emit(state.copyWith(
        initCompany: state.contact.getCustomer, status: StateContact.success));
  }

  void initDataTextField(
      TextEditingController data1, TextEditingController data2) {
    data1.text = state.phoneNumber;
    data2.text = state.contact.fullname;
  }

  void getInitCompany() {
    emit(state.copyWith(
        contact: state.contact.copyWith(getCustomer: state.initCompany),
        status: StateContact.success));
  }

  Future createCompany(
      {required String textName,
      required String textPhone,
      String? textEmail,
      String? textAddress,
      required int id}) async {
    await contactsRepo
        .createCompany(
            textName: textName,
            textPhone: textPhone,
            textEmail: textEmail ?? "",
            textAddress: textAddress ?? "",
            id: id)
        .then((value) {
      fetchDetailContacts(id: id, refresh: false, type: typeContact.fromMain);
      emit(state.copyWith(
          status: StateContact.actionSuccess,
          message: AppString.textSuccessfully));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateContact.actionFailure, message: error));
    });
  }

  Future deleteCompany(int idCompany) async {
    await contactsRepo.deleteCompany(state.contact.id, idCompany).then((value) {
      fetchDetailContacts(
          id: state.contact.id, refresh: false, type: typeContact.fromMain);
      emit(state.copyWith(
          status: StateContact.actionSuccess,
          message: AppString.textSuccessfully));
    }).onError((error, stackTrace) {
      emit(state.copyWith(
          status: StateContact.actionFailure, message: "Failed"));
    });
  }

  Future removeAddPosGroupRela(
      {required int id,
      int? deleteAdd,
      int? deletePos,
      int? deleteGroup,
      int? deleteRela,
      int? facebook,
      int? zalo}) async {
    await contactsRepo
        .removeAddPosGroupRelaRepo(
            id, deleteAdd, deletePos, deleteGroup, deleteRela, facebook, zalo)
        .then((value) {
      emit(state.copyWith(
          status: StateContact.actionSuccess, message: "Successfully"));
      return fetchDetailContacts(
          id: id, refresh: false, type: typeContact.fromMain);
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateContact.actionFailure));
    });
  }

  void changeDataRelationship(String title, String color) {
    emit(state.copyWith(
        contact: state.contact
            .copyWith(relationColor: color, relationTitle: title)));
  }

  Future addRelationship(
      {int? idRelation, required int idContact, int? idGroup}) async {
    await contactsRepo
        .addRelationship(idRelation, idContact, idGroup)
        .then((value) {
      // emit(state.copyWith(
      //     contact: data,
      //     status: StateContact.actionSuccess,
      //     message: AppString.textSuccessfully));
      // emit(state.copyWith(
      //     status: StateContact.actionSuccess, message: "Successfully"));
      fetchDetailContacts(
              id: idContact, refresh: false, type: typeContact.fromMain)
          .then((data) {
        emit(state.copyWith(
            contact: data,
            status: StateContact.actionSuccess,
            message: "Successfully"));
        emit(state.copyWith(status: StateContact.success));
      });
    }).onError((String error, stackTrace) {
      emit(state.copyWith(
          status: StateContact.actionFailure, message: "Create Failed"));
    });
  }

  removeTagAgent({required int id, int? idTag, int? idAgent}) async {
    await contactsRepo.removeTag(id, idTag, idAgent).then((value) {
      fetchDetailContacts(id: id, refresh: false, type: typeContact.fromMain);
      emit(state.copyWith(
          status: StateContact.actionSuccess, message: "Successfully"));
    }).onError((error, stackTrace) {
      emit(state.copyWith(
          status: StateContact.actionFailure, message: "Failed"));
    });
  }
}
