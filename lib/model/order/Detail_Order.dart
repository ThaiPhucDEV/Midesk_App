import 'dart:developer';

class DetailOrder {
  DetailOrder({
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
    this.ticketId,
    this.ordContactName,
  });

  @override
  String toString() {
    return 'DetailOrder{id: $id, ordCode: $ordCode, ordAddress: $ordAddress, ordDescription: $ordDescription, ordGroupName: $ordGroupName, ordGroup: $ordGroup, ordStatusValue: $ordStatusValue, ordStatus: $ordStatus, ordDiscount: $ordDiscount, ordSurcharge: $ordSurcharge, ordTotal: $ordTotal, ordRestOfTotal: $ordRestOfTotal, ordShip: $ordShip, ordCustomerId: $ordCustomerId, ordCustomerName: $ordCustomerName, actionDate: $actionDate, actionAt: $actionAt, actionBy: $actionBy, createdBy: $createdBy, updatedBy: $updatedBy, createdAt: $createdAt, updatedAt: $updatedAt, payedAt: $payedAt, flagDelete: $flagDelete, ticketId: $ticketId}';
  }

  DetailOrder.fromJson(dynamic json) {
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
    ordContactName = json['ord_contact_name'];
    updatedAt = json['updated_at'];
    payedAt = json['payed_at'];
    flagDelete = json['flag_delete'];
    ticketId = json['ticket_id'];
    if (json['detail'] != null) {
      detailProduct = [];
      json['detail'].forEach((v) {
        detailProduct?.add(DetailProduct.fromMap(v));
      });
    }
  }
  int? id;
  String? ordCode;
  dynamic ordAddress;
  String? ordDescription;
  String? ordGroupName;
  int? ordGroup;
  String? ordStatusValue;
  String? ordContactName;
  int? ordStatus;
  dynamic ordDiscount;
  String? ordSurcharge;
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
  dynamic ticketId;
  List<DetailProduct>? detailProduct;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['ord_code'] = ordCode;
    map['ord_contact_name'] = ordContactName;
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
    map['ticket_id'] = ticketId;
    return map;
  }
}

class DetailProduct {
  @override
  String toString() {
    return 'DetailProduct{product_code: $product_code, product_name: $product_name, price: $price, quantity: $quantity, sub_total: $sub_total}';
  }

  final String? product_code;
  final String? product_name;
  final String? price;
  final int? quantity;
  final String? sub_total;
  DetailProduct({this.product_code, this.product_name, this.price, this.quantity, this.sub_total});

  Map<String, dynamic> toMap() {
    return {
      'product_code': this.product_code,
      'product_name': this.product_name,
      'price': this.price,
      'quantity': this.quantity,
      'sub_total': this.sub_total,
    };
  }

  factory DetailProduct.fromMap(Map<String, dynamic> map) {
    return DetailProduct(
      product_code: map['product_code'] ?? '',
      product_name: map['product_name'] ?? '',
      price: map['price'] ?? '',
      quantity: map['quantity'] ?? '',
      sub_total: map['sub_total'] ?? "",
    );
  }

  DetailProduct copyWith({
    String? product_code,
    String? product_name,
    String? price,
    int? quantity,
    String? sub_total,
  }) {
    return DetailProduct(
      product_code: product_code ?? this.product_code,
      product_name: product_name ?? this.product_name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      sub_total: sub_total ?? this.sub_total,
    );
  }
}
