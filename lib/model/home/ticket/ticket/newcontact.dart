import '../../contacts/contacts.dart';

class NewContact extends DataContacts {
  NewContact(
      {super.id = -1,
      super.groupid = -1,
      super.contactId = '',
      super.honor = '',
      super.firstname = '',
      super.lastname = '',
      required super.fullname,
      super.avatar = '',
      required super.phone,
      super.email = '',
      super.address = '',
      super.datecreate = -1,
      super.dateupdate = -1});
}
