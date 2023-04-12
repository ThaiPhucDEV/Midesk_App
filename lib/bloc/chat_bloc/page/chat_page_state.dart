part of 'chat_page_cubit.dart';

// abstract class ChatPageState {
//   const ChatPageState();
//   @override
//   List<Object?> get props => [];
// }

// class ChatPageInitial extends ChatPageState {
//   @override
//   List<Object?> get props => [];
// }

// class ChatPageLoading extends ChatPageState {
//   ChatPageLoading({
//     required this.isFirstFetch,
//   });

//   late bool isFirstFetch;

//   @override
//   List<Object?> get props => [];
// }

enum Status { init, loading, success, failure }

class ChatsPageState {
  List<BaseMessenger> messageDetails;
  bool typing;
  String idKey;
  Status status;
  String fullname;
  String mess;
  ChatsPageState(
      {this.messageDetails = const [],
      this.typing = false,
      this.fullname = '',
      this.idKey = '',
      this.status = Status.init,
      this.mess = ''});

  ChatsPageState copyWith(
      {List<BaseMessenger>? messageDetails,
      bool? typing,
      String? fullname,
      String? mess,
      String? idKey,
      Status? status}) {
    return ChatsPageState(
        messageDetails: messageDetails ?? this.messageDetails,
        mess: mess ?? this.mess,
        idKey: idKey ?? this.idKey,
        status: status ?? this.status,
        fullname: fullname ?? this.fullname,
        typing: typing ?? this.typing);
  }
}

// class ChatPageLoaded extends ChatPageState {
//   final List<BaseMessenger> messageDetails;
//   bool? typing;
//   String? fullname;
//   // final List<MessageDetail> BaseMessenger;

//   ChatPageLoaded(
//       {required this.messageDetails, this.typing = false, this.fullname});
//   @override
//   List<Object?> get props => [messageDetails];

//   ChatPageLoaded copyWith(
//       {List<BaseMessenger>? responseMessage, bool? typing, String? fullname}) {
//     return ChatPageLoaded(
//       messageDetails: responseMessage ?? this.messageDetails,
//       fullname: fullname ?? this.fullname,
//       typing: typing ?? this.typing,
//     );
//   }
// }

// class ChatPageLoadError extends ChatPageState {
//   String mess;
//   ChatPageLoadError({
//     required this.mess,
//   });
//   @override
//   List<Object?> get props => [];
// }
