enum StateNewContact { init, loading, success, failure, failuree, submited }

class ContactNewState {
  final String message;
  final StateNewContact status;
  ContactNewState({
    this.message = '',
    this.status = StateNewContact.init,
  });

  ContactNewState copyWith({
    String? message,
    StateNewContact? status,
  }) {
    return ContactNewState(
      message: message ?? this.message,
      status: status ?? this.status,
    );
  }
}
