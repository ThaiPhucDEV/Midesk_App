import 'package:equatable/equatable.dart';

enum StateNewContact { init, loading, success, noInternet, appException, failure, failuree, submited }

class ContactNewState extends Equatable {
  final String message;
  final StateNewContact status;

  @override
  String toString() {
    return 'ContactNewState{message: $message, status: $status}';
  }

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

  @override
  // TODO: implement props
  List<Object?> get props => [
        status,
        message,
      ];
}
