import 'dart:convert';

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

  Client copyWith({
    String? id,
    String? name,
    String? nickname,
    String? phone,
    String? wechat,
    String? source,
    String? note,
    DateTime? lastContactAt,
  }) {
    return Client(
      id: id ?? this.id,
      name: name ?? this.name,
      nickname: nickname ?? this.nickname,
      phone: phone ?? this.phone,
      wechat: wechat ?? this.wechat,
      source: source ?? this.source,
      note: note ?? this.note,
      lastContactAt: lastContactAt ?? this.lastContactAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'nickname': nickname,
      'phone': phone,
      'wechat': wechat,
      'source': source,
      'note': note,
      'lastContactAt': lastContactAt.toIso8601String(),
    };
  }

  factory Client.fromMap(Map<String, dynamic> map) {
    return Client(
      id: map['id'] as String,
      name: map['name'] as String,
      nickname: map['nickname'] as String,
      phone: map['phone'] as String,
      wechat: map['wechat'] as String,
      source: map['source'] as String,
      note: map['note'] as String,
      lastContactAt: DateTime.parse(map['lastContactAt'] as String),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory Client.fromJson(String source) =>
      Client.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
