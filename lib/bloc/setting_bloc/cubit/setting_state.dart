import 'package:equatable/equatable.dart';

enum StatusSetting {
  init,
  loading,
  success,
  successUpdate,
  updateFailed,
  handleByStatusCode,
  failed,
  updateProfileSuccess,
  updateProfileFail
}

class SettingState extends Equatable {
  final StatusSetting status;
  final String message;
  String firstName;
  String lastName;
  String phone;
  String email;
  String roles;
  int data;
  int data2;

  SettingState(
      {this.status = StatusSetting.init,
      this.message = '',
      this.data = 0,
      this.data2 = 0,
      this.roles = '',
      this.firstName = '',
      this.lastName = '',
      this.phone = '',
      this.email = ''});

  SettingState copyWith({
    StatusSetting? status,
    String? message,
    String? firstName,
    String? lastName,
    String? phone,
    String? email,
    String? roles,
    int? data,
    int? data2,
  }) {
    return SettingState(
      status: status ?? this.status,
      message: message ?? this.message,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      roles: roles ?? this.roles,
      data: data ?? this.data,
      data2: data2 ?? this.data2,
    );
  }

  @override
  // TODO: implement props
  List<Object?> get props => [status, message, data, data2, roles, firstName, lastName, phone, email];
}
