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
  List<FieldZNS> textFields;
  List<dynamic> owners;
  List<Tags> tags;
  List<GetCustomer> initCompany;
  String phoneNumber;
  List<String> da;
  List<String> sums;
  String dropdownvalue;
  FieldZNS textf = FieldZNS(key: [], title: '');

  ContactsState(
      {this.status = StateStatusContact.init,
      this.initCompany = const [],
      this.email = '',
      this.message = '',
      this.textFields = const [],
      this.dropdownvalue = '',
      this.phoneNumber = '',
      this.isEdit = false,
      required this.textf,
      this.page = 1,
      this.phone = '',
      this.index = -1,
      this.tags = const [],
      this.da = const [],
      this.group = const [],
      this.owners = const [],
      this.sums = const [],
      this.relationships = const [],
      this.canLoadmore = true,
      this.contact = const Contact.empty(),
      this.contacts = const []});

  ContactsState copyWith(
      {StateStatusContact? status,
      String? message,
      String? email,
      String? dropdownvalue,
      String? phoneNumber,
      List<GetCustomer>? initCompany,
      List<DataContacts>? contacts,
      List<String>? da,
      List<String>? sums,
      bool? canLoadmore,
      List<dynamic>? owners,
      List<FieldZNS>? textFields,
      List<Tags>? tags,
      List<Group>? group,
      FieldZNS? textf,
      String? phone,
      int? index,
      int? page,
      List<Relation>? relationships,
      bool? isEdit,
      Contact? contact}) {
    return ContactsState(
      status: status ?? this.status,
      textFields: textFields ?? this.textFields,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      index: index ?? this.index,
      da: da ?? this.da,
      initCompany: initCompany ?? this.initCompany,
      canLoadmore: canLoadmore ?? this.canLoadmore,
      sums: sums ?? this.sums,
      page: page ?? this.page,
      tags: tags ?? this.tags,
      group: group ?? this.group,
      phone: phone ?? this.phone,
      owners: owners ?? this.owners,
      relationships: relationships ?? this.relationships,
      isEdit: isEdit ?? this.isEdit,
      dropdownvalue: dropdownvalue ?? this.dropdownvalue,
      message: message ?? this.message,
      contact: contact ?? this.contact,
      textf: textf ?? this.textf,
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
        email,
        phoneNumber,
        index,
        sums,
        initCompany,
        page,
        tags,
        dropdownvalue,
        group,
        textf,
        phone,
        da,
        owners,
        relationships,
        textFields,
        isEdit,
        message,
        contact,
        contacts
      ];
}
