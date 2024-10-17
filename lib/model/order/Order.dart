import 'package:intl/intl.dart';

class Order {
  Order({
    this.id,
    this.ordCode,
    this.ordAddress,
    this.ordDescription,
    this.ordGroupName,
    this.ordGroup,
    this.ordStatusValue,
    this.ordStatus,
    this.ordDiscount,
    this.ordSurcharge,
    this.ordTotal,
    this.ordRestOfTotal,
    this.ordShip,
    this.ordCustomerId,
    this.ordCustomerName,
    this.actionDate,
    this.actionAt,
    this.actionBy,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.payedAt,
    this.flagDelete,
    this.ticketCode,
  });

  Order.fromJson(dynamic json) {
    id = json['id'];
    ordCode = json['ord_code'];
    ordAddress = json['ord_address'];
    ordDescription = json['ord_description'];
    ordGroupName = json['ord_group_name'];
    ordGroup = json['ord_group'];
    ordStatusValue = json['ord_status_value'];
    ordStatus = json['ord_status'];
    ordDiscount = json['ord_discount'];
    ordSurcharge = json['ord_surcharge'];
    ordTotal = json['ord_total'];
    ordRestOfTotal = json['ord_rest_of_total'];
    ordShip = json['ord_ship'];
    ordCustomerId = json['ord_customer_id'];
    ordCustomerName = json['ord_customer_name'];
    actionDate = json['action_date'];
    actionAt = json['action_at'];
    actionBy = json['action_by'];
    createdBy = json['created_by'];
    updatedBy = json['updated_by'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    payedAt = json['payed_at'];
    flagDelete = json['flag_delete'];
    ticketCode = json['ticket_code'];
  }
  String toString() {
    return 'Order{id: $id, ordCode: $ordCode, ordAddress: $ordAddress, ordDescription: $ordDescription, ordGroupName: $ordGroupName, ordGroup: $ordGroup, ordStatusValue: $ordStatusValue, ordStatus: $ordStatus, ordDiscount: $ordDiscount, ordSurcharge: $ordSurcharge, ordTotal: $ordTotal, ordRestOfTotal: $ordRestOfTotal, ordShip: $ordShip, ordCustomerId: $ordCustomerId, ordCustomerName: $ordCustomerName, actionDate: $actionDate, actionAt: $actionAt, actionBy: $actionBy, createdBy: $createdBy, updatedBy: $updatedBy, createdAt: $createdAt, updatedAt: $updatedAt, payedAt: $payedAt, flagDelete: $flagDelete, ticketId: $ticketCode}';
  }

  String formattedTotal(int total) {
    return "${NumberFormat("#,###", "en_US").format(total)} VND";
  }

  int? id;
  String? ordCode;
  String? ordAddress;
  String? ordDescription;
  dynamic ordGroupName;
  dynamic ordGroup;
  String? ordStatusValue;
  int? ordStatus;
  @override
  dynamic ordDiscount;
  dynamic ordSurcharge;
  String? ordTotal;
  String? ordRestOfTotal;
  dynamic ordShip;
  int? ordCustomerId;
  String? ordCustomerName;
  dynamic actionDate;
  dynamic actionAt;
  dynamic actionBy;
  String? createdBy;
  String? updatedBy;
  String? createdAt;
  String? updatedAt;
  dynamic payedAt;
  int? flagDelete;
  dynamic ticketCode;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['ord_code'] = ordCode;
    map['ord_address'] = ordAddress;
    map['ord_description'] = ordDescription;
    map['ord_group_name'] = ordGroupName;
    map['ord_group'] = ordGroup;
    map['ord_status_value'] = ordStatusValue;
    map['ord_status'] = ordStatus;
    map['ord_discount'] = ordDiscount;
    map['ord_surcharge'] = ordSurcharge;
    map['ord_total'] = ordTotal;
    map['ord_rest_of_total'] = ordRestOfTotal;
    map['ord_ship'] = ordShip;
    map['ord_customer_id'] = ordCustomerId;
    map['ord_customer_name'] = ordCustomerName;
    map['action_date'] = actionDate;
    map['action_at'] = actionAt;
    map['action_by'] = actionBy;
    map['created_by'] = createdBy;
    map['updated_by'] = updatedBy;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    map['payed_at'] = payedAt;
    map['flag_delete'] = flagDelete;
    map['ticket_id'] = ticketCode;
    return map;
  }
}
