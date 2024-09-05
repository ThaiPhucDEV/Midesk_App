part of 'ticket_order_cubit.dart';

enum StateOrder { init, loading, loaded, fail }

@immutable
// sealed
//ignore: must_be_immutable
class TicketOrderState extends Equatable {
  StateOrder? state;
  String? company;
  String? channel;
  String? promotion;
  String? shippingFee;
  String? deposit;
  String? totalPayment;
  bool? isSelectVAT;
  bool? enableSearchProduct;
  bool? enableSearchCompany;
  bool? enableSearchChannel;
  // list data of screen
  List<String> listProduct;
  List<String> listCompany;
  List<String> listChannel;

  TicketOrderState({
    this.state = StateOrder.init,
    this.company = '',
    this.listProduct = const [],
    this.listCompany = const [],
    this.listChannel = const [],
    this.channel = '',
    this.promotion = '',
    this.shippingFee = '',
    this.deposit = '',
    this.totalPayment = '',
    this.isSelectVAT = false,
    this.enableSearchProduct = false,
    this.enableSearchCompany = false,
    this.enableSearchChannel = false,
  });

  TicketOrderState copyWith({
    StateOrder? state,
    List<String>? listProduct,
    List<String>? listChannel,
    List<String>? listCompany,
    String? company,
    String? channel,
    String? promotion,
    String? shippingFee,
    String? deposit,
    String? totalPayment,
    bool? isSelectVAT,
    bool? enableSearchChannel,
    bool? enableSearchCompany,
    bool? enableSearchProduct,
  }) {
    return TicketOrderState(
      enableSearchChannel: enableSearchChannel ?? this.enableSearchChannel,
      enableSearchCompany: enableSearchCompany ?? this.enableSearchCompany,
      enableSearchProduct: enableSearchProduct ?? this.enableSearchProduct,
      listProduct: listProduct ?? this.listProduct,
      listChannel: listChannel ?? this.listChannel,
      listCompany: listCompany ?? this.listCompany,
      state: state ?? this.state,
      company: company ?? this.company,
      channel: channel ?? this.channel,
      promotion: promotion ?? this.promotion,
      shippingFee: shippingFee ?? this.shippingFee,
      deposit: deposit ?? this.deposit,
      totalPayment: totalPayment ?? this.totalPayment,
      isSelectVAT: isSelectVAT ?? this.isSelectVAT,
    );
  }

  @override
  // TODO: implement props
  List<Object?> get props => [
        state,
        enableSearchProduct,
        enableSearchChannel,
        enableSearchCompany,
        listCompany,
        listChannel,
        listProduct,
        company,
        channel,
        promotion,
        shippingFee,
        deposit,
        totalPayment,
        isSelectVAT
      ];
}

// final class TicketOrderInitial extends TicketOrderState {}
