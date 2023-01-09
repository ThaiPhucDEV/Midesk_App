part of 'ticket_new_cubit.dart';

enum StateStatus { init, loading, success, failure }

class TicketNewState {
  final StateStatus state;
  final String message;
  final String request;
  final Contacts contacts;

  TicketNewState(
      {this.state = StateStatus.init,
      this.contacts = const Contacts.empty(),
      this.request = "Requester",
      this.message = ''});

  TicketNewState copyWith(
      {StateStatus? state, Contacts? contacts, String? mess, String? request}) {
    return TicketNewState(
        state: state ?? this.state,
        request: request ?? this.request,
        contacts: contacts ?? this.contacts,
        message: message);
  }
}
