class Client {
  const Client({
    required this.id,
    required this.name,
    required this.nickname,
    required this.phone,
    required this.wechat,
    required this.source,
    required this.note,
    required this.lastContactAt,
  });

  final String id;
  final String name;
  final String nickname;
  final String phone;
  final String wechat;
  final String source;
  final String note;
  final DateTime lastContactAt;
}
