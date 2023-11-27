part of 'contact_cubit.dart';

enum StateStatusContact {
  init,
  loading,
  success,
  failure,
  submited,
  loadingSearch,
  actionSuccess,
  actionFailure
}

class ContactsState extends Equatable {
  StateStatusContact status;
  int index;
  String phone;
  String email;
  String message;
  List<DataContacts> contacts;
  Contact contact;
  List<Group> group;
  int page;
  bool canLoadmore;
  bool isEdit;
  List<Relation> relationships;
  List<dynamic> owners;
  List<Tags> tags;
  List<GetCustomer> initCompany;
  String phoneNumber;
  String dropdownvalue;

  // List<FieldData> fields = const [];
  FieldsOA fieldOA = const FieldsOA.empty();
  FieldsZNS? fieldsZNS;
  List<FieldData> get fields => fieldsZNS?.fields ?? [];
  List<FieldsOA> listFieldOA;
  //
  SMS? sms;
  List<SMS> datas;

  ContactsState(
      {this.status = StateStatusContact.init,
      this.initCompany = const [],
      this.email = '',
      this.message = '',
      this.listFieldOA = const [],
      this.datas = const [],
      this.dropdownvalue = '',
      this.phoneNumber = '',
      this.isEdit = false,
      required this.fieldOA,
      this.page = 1,
      this.fieldsZNS,
      this.sms,
      this.phone = '',
      this.index = -1,
      // this.fields = const [],
      this.tags = const [],
      this.group = const [],
      this.owners = const [],
      this.relationships = const [],
      this.canLoadmore = true,
      this.contact = const Contact.empty(),
      this.contacts = const []});

  ContactsState copyWith(
      {StateStatusContact? status,
      String? message,
      String? email,
      SMS? sms,
      String? dropdownvalue,
      String? phoneNumber,
      List<SMS>? datas,
      List<GetCustomer>? initCompany,
      List<DataContacts>? contacts,
      List<FieldData>? fileds,
      bool? canLoadmore,
      List<dynamic>? owners,
      List<FieldsOA>? listFieldZNS,
      List<Tags>? tags,
      List<Group>? group,
      List<FieldData>? fields,
      FieldsOA? fieldOA,
      String? phone,
      int? index,
      int? page,
      List<Relation>? relationships,
      bool? isEdit,
      FieldsZNS? fieldsZNS,
      Contact? contact}) {
    return ContactsState(
      status: status ?? this.status,
      listFieldOA: listFieldZNS ?? this.listFieldOA,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      index: index ?? this.index,
      initCompany: initCompany ?? this.initCompany,
      canLoadmore: canLoadmore ?? this.canLoadmore,
      page: page ?? this.page,
      tags: tags ?? this.tags,
      datas: datas ?? this.datas,
      group: group ?? this.group,
      // fields: fields ?? this.fields,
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
        status,
        fieldsZNS,
        sms,
        email,
        fields,
        phoneNumber,
        index,
        initCompany,
        page,
        datas,
        tags,
        dropdownvalue,
        group,
        fieldOA,
        phone,
        owners,
        relationships,
        listFieldOA,
        isEdit,
        message,
        contact,
        contacts
      ];
}
