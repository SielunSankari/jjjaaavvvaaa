import 'package:chat_app/message.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math';

class AppService extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  final _password = 'PfNNpwyL6infYBz';

  Future<void> _createUser(int i) async {
    final response = await _supabase.auth.signUp('aitu_student_$i@test.com', _password);

    await _supabase
        .from('contact')
        .insert({'id': response.user!.id, 'username': 'User $i'}).execute();
  }

  Future<void> createUsers() async {
    await _createUser(1);
    await _createUser(2);
  }

  Future<void> signIn(int i) async {
    await _supabase.auth.signIn(email: 'test_$i@test.com', password: _password);
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  Future<String> _getUserTo() async {
    final response = await _supabase
        .from('contact')
        .select('id')
        .not('id', 'eq', getCurrentUserId())
        .execute();

    return response.data[0]['id'];
  }

  Stream<List<Message>> getMessages() {
    return _supabase
        .from('message')
        .stream(['id'])
        .order('created_at')
        .execute()
        .map((maps) => maps
            .map((item) => Message.fromJson(item, getCurrentUserId()))
            .toList());
  }

  Future<void> saveMessage(String content) async {
  final userTo = await _getUserTo();

  // Рандомный сдвиг 1..25 (для латиницы). Для кириллицы тоже ок, просто другой алфавит.
  final shift = Random.secure().nextInt(25) + 1;

  final encrypted = _caesarEncrypt(content, shift);

  // ВАЖНО: shift надо сохранить в БД вместе с сообщением
  final message = Message.create(
    content: encrypted,
    userFrom: getCurrentUserId(),
    userTo: userTo,
    shift: shift, // <-- добавим поле
  );

  await _supabase.from('message').insert(message.toMap()).execute();
}

// функция шифра Цезаря
String _caesarEncrypt(String text, int shift) {
  const alphabetLower = 'abcdefghijklmnopqrstuvwxyz';
  const alphabetUpper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  const cyrLower = 'абвгдеёжзийклмнопрстуфхцчшщъыьэюя';
  const cyrUpper = 'АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ';

  String shiftChar(String ch, String lower, String upper) {
    final n = lower.length;
    if (lower.contains(ch)) {
      final i = (lower.indexOf(ch) + shift) % n;
      return lower[i];
    } else if (upper.contains(ch)) {
      final i = (upper.indexOf(ch) + shift) % n;
      return upper[i];
    }
    return ch;
  }

  return text.split('').map((ch) {
    if (cyrLower.contains(ch) || cyrUpper.contains(ch)) {
      return shiftChar(ch, cyrLower, cyrUpper);
    } else if (alphabetLower.contains(ch) || alphabetUpper.contains(ch)) {
      return shiftChar(ch, alphabetLower, alphabetUpper);
    }
    return ch;
  }).join('');
}

  Future<void> markAsRead(String messageId) async {
    await _supabase
        .from('message')
        .update({'mark_as_read': true})
        .eq('id', messageId)
        .execute();
  }

  Future<String> getCurrentUsername() async {
  if (!isAuthentificated()) return '';
  final response = await _supabase
      .from('contact')
      .select('username')
      .eq('id', getCurrentUserId())
      .single()
      .execute();
  return response.data['username'] ?? '';
}

  bool isAuthentificated() => _supabase.auth.currentUser != null;

  String getCurrentUserId() =>
      isAuthentificated() ? _supabase.auth.currentUser!.id : '';

  String getCurrentUserEmail() =>
      isAuthentificated() ? _supabase.auth.currentUser!.email ?? '' : '';
}
