part of 'contact_cubit.dart';

enum StateContact {
  init,
  loading,
  success,
  noInternet,
  failure,
  handleStatusCode,
  submited,
  loadingSearch,
  actionSuccess,
  openTicketCalled,
  actionFailure
}

class ContactsState extends Equatable {
  StateContact status;
  int index;
  String phone;
  String email;
  String message;
  List<DataContacts> contacts;
  List<DataContacts> contactsMerge;
  List<DataContacts> listSearchMerge;
  Contact contact;
  Contact contactOriginal;
  List<Group> group;
  int page;
  bool canLoadmore;
  bool isEdit;
  bool isVisib;
  List<Relation> relationships;
  List<dynamic> owners;
  List<Tags> tags;
  List<GetCustomer> initCompany;
  String phoneNumber;
  String dropdownvalue;
  bool isSend;
  List<FieldData> fields = const [];
  FieldsOA fieldOA = const FieldsOA.empty();
  FieldsZNS? fieldsZNS;
  String templateId;
  // List<FieldData> get fields => fieldsZNS?.fields ?? [];
  List<FieldsOA> listFieldOA;
  String content;
  //
  SMS? sms;
  List<SMS> datas;
  TypeSend typeSend;
  //
  BranchSMS branch;
  List<BranchSMS> branchSMS = const [];
  MainSMS mainSms;
  //activities
  Activities activities;
  //time update
  String updateTime;

  ContactsState(
      {this.status = StateContact.init,
      this.initCompany = const [],
      this.listSearchMerge = const [],
      this.activities = const Activities.empty(),
      this.email = '',
      this.typeSend = const TypeSend.empty(),
      this.mainSms = const MainSMS.empty(),
      this.content = '',
      this.message = '',
      this.updateTime = '',
      this.branch = const BranchSMS.empty(),
      this.listFieldOA = const [],
      this.datas = const [],
      this.contactsMerge = const [],
      this.branchSMS = const [],
      this.dropdownvalue = '',
      this.templateId = '',
      this.phoneNumber = '',
      this.isVisib = false,
      this.isEdit = false,
      this.isSend = false,
      required this.fieldOA,
      this.page = 1,
      this.fieldsZNS,
      this.sms,
      this.phone = '',
      this.index = -1,
      this.fields = const [],
      this.tags = const [],
      this.group = const [],
      this.owners = const [],
      this.relationships = const [],
      this.canLoadmore = true,
      this.contactOriginal = const Contact.empty(),
      this.contact = const Contact.empty(),
      this.contacts = const []});

  ContactsState copyWith(
      {StateContact? status,
      String? message,
      String? content,
      String? email,
      SMS? sms,
      List<ZaloId>? listZalo,
      MainSMS? mainSms,
      String? dropdownvalue,
      String? templateId,
      String? phoneNumber,
      TypeSend? typeSend,
      BranchSMS? branch,
      List<SMS>? datas,
      Activities? activities,
      List<BranchSMS>? branchSMS,
      List<GetCustomer>? initCompany,
      List<DataContacts>? listSearchMerge,
      List<DataContacts>? contacts,
      List<DataContacts>? contactsMerge,
      List<FieldData>? fileds,
      bool? canLoadmore,
      bool? isSend,
      bool? isVisib,
      List<dynamic>? owners,
      List<FieldsOA>? listFieldOA,
      List<Tags>? tags,
      List<Group>? group,
      List<FieldData>? fields,
      FieldsOA? fieldOA,
      String? phone,
      String? updateTime,
      int? index,
      int? page,
      List<Relation>? relationships,
      bool? isEdit,
      FieldsZNS? fieldsZNS,
      Contact? contact,
      Contact? contactOriginal}) {
    return ContactsState(
      contactOriginal: contactOriginal ?? this.contactOriginal,
      status: status ?? this.status,
      listSearchMerge: listSearchMerge ?? this.listSearchMerge,
      contactsMerge: contactsMerge ?? this.contactsMerge,
      updateTime: updateTime ?? this.updateTime,
      listFieldOA: listFieldOA ?? this.listFieldOA,
      branchSMS: branchSMS ?? this.branchSMS,
      email: email ?? this.email,
      activities: activities ?? this.activities,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      index: index ?? this.index,
      initCompany: initCompany ?? this.initCompany,
      canLoadmore: canLoadmore ?? this.canLoadmore,
      typeSend: typeSend ?? this.typeSend,
      isSend: isSend ?? this.isSend,
      page: page ?? this.page,
      mainSms: mainSms ?? this.mainSms,
      isVisib: isVisib ?? this.isVisib,
      tags: tags ?? this.tags,
      datas: datas ?? this.datas,
      group: group ?? this.group,
      content: content ?? this.content,
      branch: branch ?? this.branch,
      templateId: templateId ?? this.templateId,
      fields: fields ?? this.fields,
      fieldsZNS: fieldsZNS ?? this.fieldsZNS,
      phone: phone ?? this.phone,
      sms: sms ?? this.sms,
      owners: owners ?? this.owners,
      relationships: relationships ?? this.relationships,
      isEdit: isEdit ?? this.isEdit,
      dropdownvalue: dropdownvalue ?? this.dropdownvalue,
      message: message ?? this.message,
      contact: contact ?? this.contact,
      fieldOA: fieldOA ?? this.fieldOA,
      contacts: contacts ?? this.contacts,
    );
  }

  @override
  String toString() {
    return 'ContactsState(status: $status, message: $message, contacts: $contacts, contact: $contact)';
  }

  @override
  List<Object?> get props => [
        listSearchMerge,
        contactOriginal,
        contactsMerge,
        status,
        initCompany,
        activities,
        email,
        typeSend,
        mainSms,
        content,
        message,
        updateTime,
        branch,
        listFieldOA,
        datas,
        branchSMS,
        dropdownvalue,
        templateId,
        phoneNumber,
        isVisib,
        isEdit,
        isSend,
        fieldOA,
        page,
        fieldsZNS,
        sms,
        phone,
        index,
        fields,
        tags,
        group,
        owners,
        relationships,
        canLoadmore,
        contact,
        contacts
      ];
}
