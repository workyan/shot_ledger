import 'dart:convert';

enum OrderStatus {
  inquiry,
  waitingDeposit,
  confirmed,
  shot,
  delivering,
  completed,
  cancelled,
}

extension OrderStatusLabel on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.inquiry:
        return '咨询中';
      case OrderStatus.waitingDeposit:
        return '待定金';
      case OrderStatus.confirmed:
        return '已确认';
      case OrderStatus.shot:
        return '已拍摄';
      case OrderStatus.delivering:
        return '待交付';
      case OrderStatus.completed:
        return '已完成';
      case OrderStatus.cancelled:
        return '已取消';
    }
  }
}

class Order {
  const Order({
    required this.id,
    required this.clientId,
    required this.title,
    required this.serviceType,
    required this.location,
    required this.shootAt,
    required this.deliveryDueAt,
    required this.balanceDueAt,
    required this.totalPrice,
    required this.depositAmount,
    required this.paidAmount,
    required this.status,
    required this.note,
  });

  final String id;
  final String clientId;
  final String title;
  final String serviceType;
  final String location;
  final DateTime shootAt;
  final DateTime deliveryDueAt;
  final DateTime balanceDueAt;
  final int totalPrice;
  final int depositAmount;
  final int paidAmount;
  final OrderStatus status;
  final String note;

  int get balanceAmount => totalPrice - paidAmount;

  bool get hasPendingBalance => balanceAmount > 0;

  Order copyWith({
    String? id,
    String? clientId,
    String? title,
    String? serviceType,
    String? location,
    DateTime? shootAt,
    DateTime? deliveryDueAt,
    DateTime? balanceDueAt,
    int? totalPrice,
    int? depositAmount,
    int? paidAmount,
    OrderStatus? status,
    String? note,
  }) {
    return Order(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      title: title ?? this.title,
      serviceType: serviceType ?? this.serviceType,
      location: location ?? this.location,
      shootAt: shootAt ?? this.shootAt,
      deliveryDueAt: deliveryDueAt ?? this.deliveryDueAt,
      balanceDueAt: balanceDueAt ?? this.balanceDueAt,
      totalPrice: totalPrice ?? this.totalPrice,
      depositAmount: depositAmount ?? this.depositAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      status: status ?? this.status,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clientId': clientId,
      'title': title,
      'serviceType': serviceType,
      'location': location,
      'shootAt': shootAt.toIso8601String(),
      'deliveryDueAt': deliveryDueAt.toIso8601String(),
      'balanceDueAt': balanceDueAt.toIso8601String(),
      'totalPrice': totalPrice,
      'depositAmount': depositAmount,
      'paidAmount': paidAmount,
      'status': status.name,
      'note': note,
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'] as String,
      clientId: map['clientId'] as String,
      title: map['title'] as String,
      serviceType: map['serviceType'] as String,
      location: map['location'] as String,
      shootAt: DateTime.parse(map['shootAt'] as String),
      deliveryDueAt: DateTime.parse(map['deliveryDueAt'] as String),
      balanceDueAt: DateTime.parse(map['balanceDueAt'] as String),
      totalPrice: map['totalPrice'] as int,
      depositAmount: map['depositAmount'] as int,
      paidAmount: map['paidAmount'] as int,
      status: OrderStatus.values.byName(map['status'] as String),
      note: map['note'] as String,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory Order.fromJson(String source) =>
      Order.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
