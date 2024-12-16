import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:midesk/model/home/contacts/activities.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/repositories/contacts_repository.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import '../../../model/chat/MessageDetail.dart';
import '../../../model/home/contacts/ZaloID.dart';
import '../../../model/home/contacts/contact.dart';
import '../../../model/home/ticket/ticket/tags.dart';
import '../../../network/app_exception.dart';
import '../../../screen/home_screen/bottomNav/customer/item_customer/item_sms.dart';
import '../../../screen/home_screen/bottomNav/customer/screen_profile.dart';
import '../../../utils/app_string.dart';

part 'contact_state.dart';

class ContactsCubit extends Cubit<ContactsState> {
  ContactsCubit(this.contactsRepo) : super(ContactsState(fieldOA: FieldsOA(key: [], title: '')));
  late ContactsRepo contactsRepo;
  bool firstRefresh = false;

//list relationship
  void getRelationships() async {
    try {
      var data = await contactsRepo.getRelationships();
      emit(state.copyWith(relationships: data, status: StateContact.success));
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

  void getListId(DataContacts id) {
    var listData = state.contactsMerge.toList();
    if (listData.contains(id)) {
      listData.removeWhere((element) => element == id);
    } else {
      listData.add(id);
    }
    emit(state.copyWith(contactsMerge: listData, status: StateContact.success));
    print('list id contact => ${state.contactsMerge}');
  }

  void resetMerge() async {
    emit(state.copyWith(contactsMerge: state.contactsMerge, status: StateContact.success));
  }

  int page = 1;
  void searchMerge(String name, {bool isLoadMore = false}) async {
    if (isLoadMore) {
      page++;
    } else {
      page = 1;
    }
    await contactsRepo.fetchContacts(search: name, page: page).then((value) {
      List<DataContacts> data = value['data']['data'] != null ? (value['data']['data'] as List).map((e) => DataContacts.fromJson(e)).toList() : [];
      if (isLoadMore) {
        emit(state.copyWith(listSearchMerge: [...state.listSearchMerge, ...data], status: StateContact.success));
      } else {
        emit(state.copyWith(listSearchMerge: data, status: StateContact.success, updateTime: "${DateTime.now()}"));
      }
    });
  }

  bool removeMerge(DataContacts item, DataContacts selected) {
    List<DataContacts> listData = state.contactsMerge.toList();
    if (listData.any((element) => element == item)) {
      listData.remove(item);
      emit(state.copyWith(contactsMerge: listData, status: StateContact.success, updateTime: "${DateTime.now()}"));
      return (selected == item) ? true : false;
    } else {
      return false;
    }
  }

  void addItemMerge(DataContacts data) {
    var listData = state.contactsMerge.toList();
    if (!listData.any((e) => e.fullname == data.fullname) ||
        !listData.any((e) => e.phone == data.phone) ||
        !listData.any((e) => e.email == data.email)) {
      print('not contain');
      listData.add(data);
      print('dd emr :${listData.length}');
      emit(state.copyWith(contactsMerge: listData, status: StateContact.success));
    } else {
      // listData.removeWhere((element) => element.id == data.id);
      // emit(state.copyWith(contactsMerge: listData, status: StateContact.success, updateTime: '${DateTime.now()}'));
      print('contain ${listData.length}');
    }
  }

  ///handle merge contact
  Future mergeContact({String mainID = '', List<String> subID = const []}) async {
    try {
      await contactsRepo.handleMergeContact(mainID: mainID, subID: subID);
      return true;
    } on AppException catch (e) {
      tryCatchError(e);
      return false;
    }
  }

//on selected type send SMS or ZNS
  void selectTypeSend(TypeSend data) {
    emit(state.copyWith(typeSend: data, status: StateContact.success));
  }

//get list of activity
  void getActivityContact(int id) async {
    try {
      emit(state.copyWith(status: StateContact.loading));
      await contactsRepo.getActivityRepo(id).then((value) {
        Activities data = Activities.fromJson(value['data']);
        emit(state.copyWith(activities: data, status: StateContact.success));
      }).onError((String error, stackTrace) {
        emit(state.copyWith(status: StateContact.actionFailure, message: 'Failed'));
      });
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

  //get list of Zalo ID
  getListZaloID() async {
    // try {
    emit(state.copyWith(status: StateContact.loading));
    await contactsRepo.getListZaloID().then((value) {
      List<ZaloId> dd = value;
      // List<ZaloId> dd = [...value, ...value];
      emit(state.copyWith(status: StateContact.success, listZalo: dd));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateContact.actionFailure, message: 'Failed'));
    });
    // } on AppException catch (e) {
    //   tryCatchError(e);
    // }
  }

/*
  BranchSMS branch,
  TypeSend typeSend,
  String name,
  dynamic number,
  dynamic content,
  dynamic idContact,
*/
//call api and send sms to phone number
  void sendSMS(String content) async {
    Future.delayed(Duration(milliseconds: 500), () {
      emit(state.copyWith(status: StateContact.actionSuccess, message: 'Successfully'));
    });
    await contactsRepo
        .sendSMS(state.branch, state.typeSend, state.phoneNumber, state.contact.fullname, content, state.contact.id.toString())
        .onError((error, stackTrace) {
      emit(state.copyWith(status: StateContact.actionFailure, message: 'Failed'));
    });
  }

//init and get data for dropdown
  void getApiDropdown() async {
    try {
      emit(state.copyWith(status: StateContact.loading));
      contactsRepo.getOaZNS().then((value) {
        emit(state.copyWith(
            status: StateContact.success,
            listFieldOA: value,
            // dataa: aa.first,
            datas: state.mainSms.sms));
        Future.delayed(const Duration(seconds: 1), () {
          emit(state.copyWith(status: StateContact.success, fieldOA: state.listFieldOA.first));
        });
      });
      contactsRepo.getBranchSMS().then((value) {
        emit(state.copyWith(mainSms: value));
        emit(state.copyWith(
            mainSms: value,
            branchSMS: state.mainSms.branchs,
            branch: state.mainSms.branchs.firstOrNull,
            datas: state.mainSms.sms,
            typeSend: state.mainSms.typeSends.firstOrNull,
            status: StateContact.success
            // sms: state.mainSms.sms.first
            ));
      });
      // List<SMS> sms =
      //     (ds['template'] as List).map((e) => SMS.fromJson(e)).toList();
      // dataInput = (drops['data']['data'] as List)
      //     .map((e) => FieldsOA.fromJson(e))
      //     .toList();
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

//update branch
  selectBranch(BranchSMS data) {
    emit(state.copyWith(branch: data));
  }

//update  field template
  void selectFields(FieldsZNS data) {
    emit(state.copyWith(fieldsZNS: data, status: StateContact.success, fields: data.listParams, templateId: data.templateId, content: data.content));
  }

// update filed OA
  void selectFieldOA(FieldsOA data) {
    // ignore: sdk_version_since
    emit(state.copyWith(fieldOA: data, content: "", fieldsZNS: data.key.firstOrNull, status: StateContact.success));
  }

//clear filed selected
  void clearFields() {
    for (var i in state.fields) {
      i.controllerText.clear();
    }
    emit(state.copyWith(
      fields: [],
      fieldsZNS: state.fieldOA.key.firstOrNull,
      status: StateContact.success,
      content: "",
    ));
  }

//change select sms
  onUpdateSmsSample(SMS data) {
    emit(state.copyWith(
      sms: data,
      status: StateContact.success,
    ));
  }

//handle logic send ZNS
  Future sendZNS(
      {required String idContact,
      required String name,
      required String phone,
      required List<String> fields,
      required String oaId,
      required String templateId}) async {
    emit(state.copyWith(status: StateContact.actionSuccess, message: 'Successfully'));
    await contactsRepo.sendZNS(fields: fields, idContact: idContact, name: name, oaId: oaId, phone: phone, templateId: templateId);
    emit(state.copyWith(status: StateContact.success));
  }

//handle change template id
  selectTemplateId(String data) {
    emit(state.copyWith(templateId: data, status: StateContact.success));
  }

//clear data of filedOA and title
  void resetTextFields() {
    emit(state.copyWith(status: StateContact.success, fieldOA: FieldsOA(key: [], title: '')));
  }

//onUpdate phone Contact
  void onUpdateContact(Contact contact) {
    emit(state.copyWith(contact: state.contact.copyWith(phone: contact.phone), status: StateContact.success));
  }

//update value of company
  void changeValueCompany(String company, String email) {
    emit(state.copyWith(contact: state.contact.copyWith(getCustomer: state.contact.getCustomer), status: StateContact.success));
  }

//fetch list of tag
  void getTags() async {
    try {
      var data = await contactsRepo.getTags();
      emit(state.copyWith(tags: data, status: StateContact.success));
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

//fetch data group
  void getGroup() async {
    try {
      var data = await contactsRepo.getGroup();
      print('data from group $data');
      emit(state.copyWith(group: data, status: StateContact.success));
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

//fetch Owners group
  void getOwners() async {
    try {
      var data = await contactsRepo.getOwners();
      emit(state.copyWith(owners: data, status: StateContact.success));
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

//update field Phone Number
  void updatePhoneNumber(String data) {
    emit(state.copyWith(phoneNumber: data, status: StateContact.success));
  }

// insert data phone for contact
  void insertPhone({required int id}) {
    contactsRepo.createNewPhone(state.phone, id).then((value) {
      contactsRepo.fetchDetailContact(id).then((data) {
        emit(state.copyWith(
            phone: "", status: StateContact.actionSuccess, message: 'Successfully', contact: state.contact.copyWith(phone: data.phone)));
      });
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateContact.actionFailure, message: error));
    });
  }

// insert data email for contact
  insertEmail({required int id}) {
    contactsRepo.createNewEmail(state.email, id).then((value) {
      contactsRepo.fetchDetailContact(id).then((data) {
        emit(state.copyWith(
            email: "", status: StateContact.actionSuccess, message: 'Successfully', contact: state.contact.copyWith(email: data.email)));
        emit(state.copyWith(status: StateContact.success));
      });
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateContact.actionFailure, message: error));
    });
  }

//delete phone of contact
  deletePhone(int index) {
    contactsRepo.deletePhone(index, state.contact.id).then((value) {
      fetchDetailContacts(id: state.contact.id, refresh: false, type: TypeContact.fromMain);
      emit(state.copyWith(status: StateContact.actionSuccess, message: "Successfully"));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateContact.actionFailure, message: "Failed"));
    });
  }

  //delete Email  of contact
  deleteEmail(int index) {
    contactsRepo.deleteEmail(index, state.contact.id).then((value) {
      fetchDetailContacts(id: state.contact.id, refresh: false, type: TypeContact.fromMain);
      emit(state.copyWith(status: StateContact.actionSuccess, message: "Successfully"));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateContact.actionFailure, message: "Failed"));
    });
  }

//update Postion ,address of contact
  updatePositionAddress({String? address, String? position, String? facebook, String idKey = '', String? zalo, int id = 0}) async {
    try {
      await contactsRepo
          .updatePositionAdress(address ?? state.contact.address, position ?? state.contact.position, facebook ?? state.contact.facebookName,
              zalo ?? state.contact.zaloName, state.contact.id)
          .then((value) {
        emit(state.copyWith(
            status: StateContact.actionSuccess,
            message: AppString.textSuccessfully,
            contact: state.contact.copyWith(address: address, position: position, facebookName: facebook, zaloName: zalo)));
        emit(state.copyWith(status: StateContact.success));
        // fetchDetailContacts(
        //     id: state.contact.id,
        //     refresh: false,
        //     idKey: idKey,
        //     type: typeContact.fromMain);
        // fetchDetailContacts(id: state.contact.id, refresh: false);
      }).onError((String error, stackTrace) {
        emit(state.copyWith(status: StateContact.actionFailure, message: "Failed"));
      });
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

//update phone,email
  Future updatePhoneEmail(
      {String? phone, String? email, required int id, int? indexEmail, int? indexPhone, int? idTag, int? idAssign, String? name}) async {
    await contactsRepo.updatePhoneEmail(state.phone, state.email, id, indexEmail, indexPhone, idTag, idAssign, name).then((value) async {
      await contactsRepo.fetchDetailContact(id).then((data) {
        emit(state.copyWith(contact: data, status: StateContact.actionSuccess, message: AppString.textSuccessfully));
      });
      emit(state.copyWith(email: "", phone: "", status: StateContact.success, isEdit: false));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateContact.actionFailure, message: error, email: "", phone: ""));
    });
  }

//update data phone
  updateNewPhone({required String phone}) {
    emit(state.copyWith(phone: phone, status: StateContact.success));
  }

//update data email
  updateNewEmail({required String email}) {
    emit(state.copyWith(email: email, status: StateContact.success));
  }

  //update Contact
  updateContact({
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
      emit(state.copyWith(contact: state.contact.copyWith(getCustomer: data), status: StateContact.success));
    }

    String dbPhone = phone ?? "";
    if (dbPhone != "") {
      state.contact.phone.map((e) {
        if (state.contact.phone.indexOf(e) == index) {
          if (phone != null) {
            e = phone;
            emit(state.copyWith(index: index, phone: e, status: StateContact.success));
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

            print('==data emaixl' + state.email);
            emit(state.copyWith(email: e, status: StateContact.success));
          }
        }
      }).toList();
    }
    // emit(state.copyWith(contact: state.contact.copyWith(phone: dataa)));
  }

  // loadmore contacts
  void loadMoreContacts(String data) async {
    try {
      emit(state.copyWith(canLoadmore: true));
      if (state.canLoadmore == false) return;
      emit(state.copyWith(page: state.page + 1));
      await contactsRepo.fetchContacts(page: state.page, search: data).then((value) {
        var newData = value['data']['data'] != null ? (value['data']['data'] as List).map((e) => DataContacts.fromJson(e)).toList() : [];

        int lengthTotal = value['data']['total'];
        int lengthTo = value['data']['to'] ?? value['data']['total'];

        emit(state.copyWith(status: StateContact.success, contacts: [...state.contacts, ...newData], canLoadmore: true, page: state.page));
        if (lengthTo == lengthTotal) {
          emit(state.copyWith(canLoadmore: false, status: StateContact.success));
        } else {
          emit(state.copyWith(canLoadmore: true, status: StateContact.success));
        }
        emit(state.copyWith(status: StateContact.success));
      }).onError((String error, stackTrace) {
        emit(state.copyWith(status: StateContact.failure, message: error));
      });
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

  clearContactsMerge() {
    emit(state.copyWith(contactsMerge: [], status: StateContact.success));
  }

// enable and disable feature EDIT
  isEdit(bool check) {
    emit(state.copyWith(isEdit: !check, status: StateContact.success));
  }

//delete a contact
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

  List<DataContacts> dataBackup = [];
  //get profile contact
  Future fetchContacts({int page = 1, bool refresh = false}) async {
    if (refresh) emit(state.copyWith(status: StateContact.loading, page: 1));

    if (firstRefresh == false) emit(state.copyWith(status: StateContact.loading, contacts: [], page: 1));
    try {
      firstRefresh = true;
      await contactsRepo.fetchContacts(page: page).then((value) {
        int lengthTotal = value['data']['total'] ?? 0;
        int lengthTo = value['data']['to'] ?? 0;
        List<DataContacts> data = value['data']['data'] != null ? (value['data']['data'] as List).map((e) => DataContacts.fromJson(e)).toList() : [];

        dataBackup = data;

        (lengthTo == lengthTotal) ? emit(state.copyWith(canLoadmore: false)) : emit(state.copyWith(canLoadmore: true));

        emit(state.copyWith(status: StateContact.success, contacts: data, message: 'success', page: 1));
      }).onError((String error, stackTrace) {
        emit(state.copyWith(status: StateContact.failure, message: error));
      });
    } on AppException catch (e) {
      tryCatchError(e);
    }
    // } else {
    //   Contacts data = await IsarService().getAllContacts();
    //   emit(state.copyWith(status: StateContact.success, contacts: data.data, message: 'success'));
    // }
  }

//close , open dialog
  void dismissDialog() {
    emit(state.copyWith(status: StateContact.success, isVisib: false));
  }

  ///try catch error
  void tryCatchError(AppException e) {
    String now = "${DateTime.now().millisecond}";
    if (e is NoInternet) {
      emit(state.copyWith(status: StateContact.noInternet, message: 'NoInternet', isVisib: true, updateTime: now));
    }
    if (e is TimeOutException) {
      // emit(state.copyWith(status: StateContact.handleStatusCode, message: 'TimeOutException', isVisib: true, updateTime: now));
    } else if (e is PageNotFoundException) {
      emit(state.copyWith(status: StateContact.handleStatusCode, message: 'PageNotFoundException', updateTime: now));
    } else if (e is NoPermissionException) {
      emit(state.copyWith(status: StateContact.handleStatusCode, message: 'NoPermission', updateTime: now));
    } else if (e is ManyRequestException) {
      emit(state.copyWith(status: StateContact.handleStatusCode, message: 'ManyRequestException', isVisib: true, updateTime: now));
    } else if (e is UnauthorisedException) {
      emit(state.copyWith(status: StateContact.handleStatusCode, message: 'UnauthorisedException', updateTime: now));
    } else if (e is BadRequestException) {
      emit(state.copyWith(status: StateContact.handleStatusCode, message: 'BadRequestException', updateTime: now));
    }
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

//get data detail contact
  Future fetchDetailContacts({int id = 315770, bool refresh = true, String idKey = '', TypeContact type = TypeContact.fromChat}) async {
    if (type == TypeContact.fromOrder) {
      emit(state.copyWith(status: StateContact.loading));
      await contactsRepo.fetchDetailContact(id, type: type).then((value) {
        emit(state.copyWith(status: StateContact.success, contact: value));
        initCompany();
      });
    } else if (type == TypeContact.fromChat) {
      emit(state.copyWith(status: StateContact.loading));
      await IsarService().getContactById(idKey).then((value) async {
        if (value.id == ChatContact().id) {
          await contactsRepo.fetchDetailContact(id).then((value) {
            log('zalo_config::${value.zaloConfig}');
            emit(state.copyWith(status: StateContact.success, contact: value));
          });
        } else {
          var rs = ChatContact.convertChatContact(value);
          emit(state.copyWith(status: StateContact.success, contact: rs));
        }
        initCompany();
      });
    } else {
      try {
        // emit(state.copyWith(status: StateContact.loading));
        if (refresh == true) {
          emit(state.copyWith(status: StateContact.loading));
        }
        // emit(state.copyWith(status: StateStatusContact.loading));
        await contactsRepo.fetchDetailContact(id).then((value) {
          emit(state.copyWith(status: StateContact.success, contact: value));
          initCompany();
        }).onError((String error, stackTrace) {
          emit(state.copyWith(status: StateContact.failure, message: error));
        });
      } on AppException catch (e) {
        tryCatchError(e);
      }
    }
    emit(state.copyWith(contactOriginal: state.contact));
  }

  bool isLoadMoreSearch = false;
//search contact
  Future searchContactsCubit({required String data}) async {
    try {
      if (data.isEmpty) return;
      emit(state.copyWith(status: StateContact.loadingSearch, page: 1));
      await contactsRepo.fetchContacts(search: data, page: state.page).then((value) {
        int lengthTo = 0;
        int lengthTotal = 0;
        var newValue = (value['data']['data'] as List).map((e) => DataContacts.fromJson(e)).toList();
        if (value['data']['to'] == null || value['data']['total'] == null || value['data'] == null) {
          lengthTo = 0;
          lengthTotal = 0;
        } else {
          lengthTo = value['data']['to'];
          lengthTotal = value['data']['total'];
          if (lengthTo == lengthTotal) {
            emit(state.copyWith(canLoadmore: false));
          } else {
            emit(state.copyWith(canLoadmore: true));
          }
        }
        if (newValue.isEmpty) {
          emit(state.copyWith(status: StateContact.failure, message: "Contact don't exists", isVisib: true));
        } else {
          emit(state.copyWith(contacts: newValue, status: StateContact.success));
        }
      }).onError((String error, stackTrace) {
        emit(state.copyWith(status: StateContact.failure, message: error, isVisib: true));
      });
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

  //initial company
  void initCompany() {
    emit(state.copyWith(initCompany: state.contact.getCustomer, status: StateContact.success));
  }

  //initial data of phone,fullname contact
  void initDataTextField(TextEditingController data1, TextEditingController data2) {
    print("state phonee ${state.phoneNumber}");
    print("state fullnamee ${state.contact.fullname}");
    data1.text = state.phoneNumber;
    data2.text = state.contact.fullname;
  }

  //get init of company
  void getInitCompany() {
    log('data companyy ${state.initCompany}');
    emit(state.copyWith(contact: state.contact.copyWith(getCustomer: state.initCompany), status: StateContact.success));
  }

  //handle action create new company
  Future createCompany({required String textName, required String textPhone, String? textEmail, String? textAddress, required int id}) async {
    await contactsRepo
        .createCompany(textName: textName, textPhone: textPhone, textEmail: textEmail ?? "", textAddress: textAddress ?? "", id: id)
        .then((value) {
      fetchDetailContacts(id: id, refresh: false, type: TypeContact.fromMain);
      emit(state.copyWith(status: StateContact.actionSuccess, message: AppString.textSuccessfully));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateContact.actionFailure, message: error));
    });
  }

  //handle delete company
  Future deleteCompany(int idCompany) async {
    await contactsRepo.deleteCompany(state.contact.id, idCompany).then((value) {
      fetchDetailContacts(id: state.contact.id, refresh: false, type: TypeContact.fromMain);
      emit(state.copyWith(status: StateContact.actionSuccess, message: AppString.textSuccessfully));
    }).onError((error, stackTrace) {
      emit(state.copyWith(status: StateContact.actionFailure, message: "Failed"));
    });
  }

  //handle action addPosition and Group , Relationship
  Future removeAddPosGroupRela({required int id, int? deleteAdd, int? deletePos, int? deleteGroup, int? deleteRela, int? facebook, int? zalo}) async {
    await contactsRepo.removeAddPosGroupRelaRepo(id, deleteAdd, deletePos, deleteGroup, deleteRela, facebook, zalo).then((value) {
      emit(state.copyWith(status: StateContact.actionSuccess, message: "Successfully"));
      return fetchDetailContacts(id: id, refresh: false, type: TypeContact.fromMain);
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateContact.actionFailure));
    });
  }

  // update data of relationship
  void changeDataRelationship(String title, String color) {
    emit(state.copyWith(contact: state.contact.copyWith(relationColor: color, relationTitle: title)));
  }

  //emit alert event fail for screen
  void eventFail() {
    emit(state.copyWith(status: StateContact.actionFailure, message: "DataExists"));
    emit(state.copyWith(status: StateContact.success));
  }

  //handle action add new relationship
  Future addRelationship({int? idRelation, required int idContact, int? idGroup}) async {
    await contactsRepo.addRelationship(idRelation, idContact, idGroup).then((value) {
      fetchDetailContacts(id: idContact, refresh: false, type: TypeContact.fromMain).then((data) {
        emit(state.copyWith(contact: data, status: StateContact.actionSuccess, message: "Successfully"));
        emit(state.copyWith(status: StateContact.success));
      });
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateContact.actionFailure, message: "Create Failed"));
    });
  }

  //handle action remove tag of agent(is Owner)
  removeTagAgent({required int id, int? idTag, int? idAgent}) async {
    await contactsRepo.removeTag(id, idTag, idAgent).then((value) {
      fetchDetailContacts(id: id, refresh: false, type: TypeContact.fromMain);
      emit(state.copyWith(status: StateContact.actionSuccess, message: "Successfully"));
    }).onError((error, stackTrace) {
      emit(state.copyWith(status: StateContact.actionFailure, message: "Failed"));
    });
  }

  // @override
  // void update(String data) {
  //   log('state contact cubit $data');
  //   if (data.contains('CallStateEnum.ENDED')) {
  //     print('equal ended');
  //     Future.delayed(Duration(seconds: 4), () {
  //       emit(state.copyWith(status: StateContact.openTicketCalled, message: 'open call'));
  //     });
  //   }
  //   // TODO: implement update
  // }
}
