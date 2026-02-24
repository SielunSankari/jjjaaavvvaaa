class Message {
  final String id;
  final String content;
  final bool markAsRead;
  final String userFrom;
  final String userTo;
  final DateTime createAt;
  final bool isMine;
  final int shift; // ← ВАЖНО

  Message({
    required this.id,
    required this.content,
    required this.markAsRead,
    required this.userFrom,
    required this.userTo,
    required this.createAt,
    required this.isMine,
    required this.shift,
  });

  /// Используется при отправке сообщения
  Message.create({
    required this.content,
    required this.userFrom,
    required this.userTo,
    required this.shift,
  })  : id = '',
        markAsRead = false,
        isMine = true,
        createAt = DateTime.now();

  /// Используется при чтении из Supabase
  Message.fromJson(Map<String, dynamic> json, String userId)
      : id = json['id'],
        content = json['content'],
        markAsRead = json['mark_as_read'],
        userFrom = json['user_from'],
        userTo = json['user_to'],
        createAt = DateTime.parse(json['created_at']),
        isMine = json['user_from'] == userId,
        shift = json['shift'] ?? 0; // ← ВАЖНО

  /// Для записи в Supabase
  Map<String, dynamic> toMap() {
    return {
      'content': content,
      'user_from': userFrom,
      'user_to': userTo,
      'mark_as_read': markAsRead,
      'shift': shift, // ← ВАЖНО
    };
  }

  /// Удобно для расшифровки
  Message copyWith({String? content}) {
    return Message(
      id: id,
      content: content ?? this.content,
      markAsRead: markAsRead,
      userFrom: userFrom,
      userTo: userTo,
      createAt: createAt,
      isMine: isMine,
      shift: shift,
    );
  }
}
