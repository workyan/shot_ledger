import 'order.dart';

class ClientDraft {
  const ClientDraft({
    required this.name,
    required this.nickname,
    required this.phone,
    required this.wechat,
    required this.source,
    required this.note,
    required this.lastContactAt,
  });

  final String name;
  final String nickname;
  final String phone;
  final String wechat;
  final String source;
  final String note;
  final DateTime lastContactAt;
}

class OrderDraft {
  const OrderDraft({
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
}
