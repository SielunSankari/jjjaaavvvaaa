import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'groq_service.dart';

class BotChatPage extends StatefulWidget {
  const BotChatPage({super.key});

  @override
  State<BotChatPage> createState() => _BotChatPageState();
}

class _BotChatPageState extends State<BotChatPage> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _items = <_BotItem>[];
  bool _loading = false;
  int _nextId = 1;

  // ⚠️ НЕ храни ключ в коде (особенно для Web). Старый ключ отозвать.
  final _groq = GroqService(apiKey: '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');

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _loading) return;

    _controller.clear();

    setState(() {
      _items.add(_BotItem(
        id: _nextId++,
        role: _Role.user,
        text: text,
        at: DateTime.now(),
      ));
      _loading = true;
    });
    _scrollToBottom();

    try {
      final history = _items.map((m) {
        final role = (m.role == _Role.user) ? 'user' : 'assistant';
        return {'role': role, 'content': m.text};
      }).toList();

      final answerPlain = await _groq.reply(messages: [
        {'role': 'system', 'content': 'You are a helpful assistant.'},
        ...history,
      ]);

      final shift = Random.secure().nextInt(25) + 1;
      final answerCipher = _caesarShift(answerPlain, shift);

      setState(() {
        _items.add(_BotItem(
          id: _nextId++,
          role: _Role.bot,
          text: answerCipher,
          at: DateTime.now(),
        ));
      });
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _items.add(_BotItem(
          id: _nextId++,
          role: _Role.bot,
          text: 'Ошибка: $e',
          at: DateTime.now(),
        ));
      });
      _scrollToBottom();
    } finally {
      setState(() => _loading = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  String _formatTime(DateTime dt) => DateFormat('HH:mm').format(dt);

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Скопировано'),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16),
        duration: Duration(seconds: 1),
      ),
    );
  }

  // ===== Caesar helpers =====

  bool _hasCyrillic(String s) => RegExp(r'[А-Яа-яЁё]').hasMatch(s);
  bool _hasLatin(String s) => RegExp(r'[A-Za-z]').hasMatch(s);

  int _variantCount(String cipher) {
    // как ты просил: 33 для русского, 27 для английского (включая 0)
    if (_hasCyrillic(cipher)) return 33; // 0..32
    if (_hasLatin(cipher)) return 27; // 0..26
    return 27;
  }

  List<String> _buildAllDecodes(String cipher) {
    final count = _variantCount(cipher);
    final out = <String>[];
    for (int k = 0; k < count; k++) {
      out.add(_caesarShift(cipher, -k)); // расшифровка
    }
    return out;
  }

  String _caesarShift(String text, int shift) {
    const alphabetLower = 'abcdefghijklmnopqrstuvwxyz';
    const alphabetUpper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const cyrLower = 'абвгдеёжзийклмнопрстуфхцчшщъыьэюя';
    const cyrUpper = 'АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ';

    String shiftChar(String ch, String lower, String upper) {
      final n = lower.length;
      if (lower.contains(ch)) {
        final i = (lower.indexOf(ch) + shift) % n;
        return lower[(i + n) % n];
      } else if (upper.contains(ch)) {
        final i = (upper.indexOf(ch) + shift) % n;
        return upper[(i + n) % n];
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

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFFF2F2F7);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(title: const Text('Bot')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              itemCount: _items.length + (_loading ? 1 : 0),
              itemBuilder: (_, i) {
                if (_loading && i == _items.length) {
                  return const _TypingBubble();
                }

                final m = _items[i];
                final mine = m.role == _Role.user;

                return _MessageBubble(
                  text: m.text,
                  time: _formatTime(m.at),
                  mine: mine,
                  onCopy: () => _copy(m.text),
                  decodeWidget: (!mine)
                      ? _DecodeExpander(
                          expanded: m.expanded,
                          title: _hasCyrillic(m.text)
                              ? 'Расшифровать (33 варианта)'
                              : 'Расшифровать (27 вариантов)',
                          onToggle: () {
                            setState(() {
                              m.expanded = !m.expanded;
                              if (m.decodes == null) {
                                m.decodes = _buildAllDecodes(m.text);
                              }
                            });
                          },
                          variants: m.decodes ?? const [],
                        )
                      : null,
                );
              },
            ),
          ),

          // input bar
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    blurRadius: 12,
                    offset: Offset(0, -2),
                    color: Color(0x14000000),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Напиши боту',
                        filled: true,
                        fillColor: const Color(0xFFF2F2F7),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _send,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: const CircleBorder(),
                      ),
                      child: const Icon(Icons.send_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _Role { user, bot }

class _BotItem {
  _BotItem({
    required this.id,
    required this.role,
    required this.text,
    required this.at,
    this.decodes,
    this.expanded = false,
  });

  final int id;
  final _Role role;
  final String text;
  final DateTime at;

  List<String>? decodes;
  bool expanded;
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.text,
    required this.time,
    required this.mine,
    required this.onCopy,
    this.decodeWidget,
  });

  final String text;
  final String time;
  final bool mine;
  final VoidCallback onCopy;
  final Widget? decodeWidget;

  @override
  Widget build(BuildContext context) {
    final bubbleColor = mine ? Colors.blue.shade600 : Colors.white;
    final textColor = mine ? Colors.white : Colors.black87;
    final timeColor = mine ? Colors.white70 : Colors.black45;

    final radius = BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(mine ? 18 : 6),
      bottomRight: Radius.circular(mine ? 6 : 18),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          child: GestureDetector(
            onLongPress: onCopy,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: radius,
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 8,
                    offset: Offset(0, 2),
                    color: Color(0x14000000),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SelectableText(
                      text,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Text(
                        time,
                        style: TextStyle(color: timeColor, fontSize: 11),
                      ),
                    ),
                    if (decodeWidget != null) ...[
                      const SizedBox(height: 8),
                      decodeWidget!,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DecodeExpander extends StatelessWidget {
  const _DecodeExpander({
    required this.expanded,
    required this.onToggle,
    required this.variants,
    required this.title,
  });

  final bool expanded;
  final VoidCallback onToggle;
  final List<String> variants;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                Icon(expanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
        ),
        if (expanded)
          Container(
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: variants.length,
                separatorBuilder: (_, __) => const Divider(height: 10),
                itemBuilder: (_, i) {
                  final text = variants[i];
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 64,
                        child: Text(
                          'shift $i',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        child: SelectableText(
                          text,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              blurRadius: 8,
              offset: Offset(0, 2),
              color: Color(0x14000000),
            ),
          ],
        ),
        child: const Text('Бот печатает…', style: TextStyle(color: Colors.black54)),
      ),
    );
  }
}
