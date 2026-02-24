// lib/views/decoder/decoder_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DecoderScreen extends StatefulWidget {
  const DecoderScreen({super.key});

  @override
  State<DecoderScreen> createState() => _DecoderScreenState();
}

class _DecoderScreenState extends State<DecoderScreen> {
  final TextEditingController _controller = TextEditingController();
  List<String> _results = [];
  bool _isCyrillic = true;

  // Счётчики для меток в списке (33 + 26 при смешанном вводе)
  int _cyrCount = 0;
  int _latCount = 0;

  static const String _cyrLower = 'абвгдеёжзийклмнопрстуфхцчшщъыьэюя';
  static const String _cyrUpper = 'АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ';
  static const String _latLower = 'abcdefghijklmnopqrstuvwxyz';
  static const String _latUpper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final text = _controller.text;
    final hasCyr = RegExp(r'[А-Яа-яЁё]').hasMatch(text);
    final hasLat = RegExp(r'[A-Za-z]').hasMatch(text);

    setState(() {
      if (text.isEmpty) {
        _results = [];
        _cyrCount = 0;
        _latCount = 0;
        return;
      }

      if (hasCyr && !hasLat) {
        // Только кириллица
        _isCyrillic = true;
        _results = _generateCyrillicShifts(text);
        _cyrCount = _cyrLower.length; // 33
        _latCount = 0;
      } else if (hasLat && !hasCyr) {
        // Только латиница
        _isCyrillic = false;
        _results = _generateLatinShifts(text);
        _latCount = _latLower.length; // 26
        _cyrCount = 0;
      } else {
        // Смешанный текст - генерируем сдвиги для обоих алфавитов одновременно
        _isCyrillic = true; // для меток по умолчанию
        _results = _generateCombinedShifts(text);
        _cyrCount = _cyrLower.length;
        _latCount = _latLower.length;
      }
    });
  }

  List<String> _generateCyrillicShifts(String input) {
    final n = _cyrLower.length; // 33
    List<String> out = [];
    for (int shift = 1; shift <= n; shift++) {
      out.add(_shiftText(input, shift, shiftCyrillic: true, shiftLatin: false));
    }
    return out;
  }

  List<String> _generateLatinShifts(String input) {
    final n = _latLower.length; // 26
    List<String> out = [];
    for (int shift = 1; shift <= n; shift++) {
      out.add(_shiftText(input, shift, shiftCyrillic: false, shiftLatin: true));
    }
    return out;
  }

  List<String> _generateCombinedShifts(String input) {
    // Для смешанного текста - сдвигаем оба алфавита одновременно
    // Максимальное количество сдвигов - НОК(33, 26) = 858, но ограничим разумным количеством
    final maxShifts = 33; // показываем первые 33 сдвига для демонстрации
    List<String> out = [];
    for (int shift = 1; shift <= maxShifts; shift++) {
      out.add(_shiftText(input, shift, shiftCyrillic: true, shiftLatin: true));
    }
    return out;
  }

  List<String> _generateMixedShifts(String input) {
    // Устаревший метод - оставлен для совместимости
    List<String> out = [];
    out.addAll(_generateCyrillicShifts(input));
    out.addAll(_generateLatinShifts(input));
    return out;
  }

  String _shiftText(String text, int shift, {
    required bool shiftCyrillic,
    required bool shiftLatin
  }) {
    return text.split('').map((ch) {
      // Обработка кириллицы
      if (shiftCyrillic) {
        final li = _cyrLower.indexOf(ch);
        if (li != -1) {
          final idx = (li + shift) % _cyrLower.length;
          return _cyrLower[idx];
        }
        final ui = _cyrUpper.indexOf(ch);
        if (ui != -1) {
          final idx = (ui + shift) % _cyrUpper.length;
          return _cyrUpper[idx];
        }
      }

      // Обработка латиницы
      if (shiftLatin) {
        final li = _latLower.indexOf(ch);
        if (li != -1) {
          final idx = (li + shift) % _latLower.length;
          return _latLower[idx];
        }
        final ui = _latUpper.indexOf(ch);
        if (ui != -1) {
          final idx = (ui + shift) % _latUpper.length;
          return _latUpper[idx];
        }
      }

      // Возвращаем символ без изменений, если он не принадлежит обрабатываемым алфавитам
      return ch;
    }).join('');
  }

  void _copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Скопировано')),
    );
  }

  void _pasteFromClipboard() async {
    final data = await Clipboard.getData('text/plain');
    if (data?.text != null) {
      _controller.text = data!.text!;
    }
  }

  void _copyInputText() {
    final text = _controller.text;
    if (text.isNotEmpty) {
      _copyToClipboard(text);
    }
  }

  void _clearAll() {
    _controller.clear();
    setState(() {
      _results = [];
      _cyrCount = 0;
      _latCount = 0;
    });
  }

  void _copyAllResults() {
    if (_results.isEmpty) return;
    final all = _results.join('\n');
    _copyToClipboard(all);
  }

  @override
  Widget build(BuildContext context) {
    // Основные цвета в тёмной теме — близко к Яндекс Переводчику
    const bg = Color(0xFF121212);
    const card = Color(0xFF1E1E1E);
    const accent = Color.fromARGB(255, 0, 89, 247);
    const hintColor = Color(0xFF9A9A9A);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            // AppTopBar с кнопкой назад
Padding(
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  child: Row(
    children: [
      IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        color: Colors.white,
        onPressed: () => Navigator.of(context).pop(),
      ),
      const SizedBox(width: 8),
      const Text(
        'Шифратор Цезаря',
        style: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      const Spacer(),
    ],
  ),
),
            // Основное содержимое
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Информация о режиме работы
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1A),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.white70,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _getModeInfo(),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Большой закруглённый прямоугольник с полем ввода
                    Container(
                      decoration: BoxDecoration(
                        color: card,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
                      constraints: const BoxConstraints(minHeight: 92),
                      child: Column(
                        children: [
                          const SizedBox(height: 12),
                          TextField(
                            controller: _controller,
                            minLines: 3,
                            maxLines: 8,
                            style: const TextStyle(color: Colors.white, fontSize: 18),
                            cursorColor: accent,
                            decoration: InputDecoration(
                              isCollapsed: true,
                              hintText: 'Введите текст на русском или английском...',
                              hintStyle: const TextStyle(color: hintColor, fontSize: 18),
                              border: InputBorder.none,
                              suffixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.paste),
                                    color: Colors.white70,
                                    tooltip: 'Вставить',
                                    onPressed: _pasteFromClipboard,
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.copy),
                                    color: Colors.white70,
                                    tooltip: 'Копировать',
                                    onPressed: _copyInputText,
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.mic_none),
                                    color: Colors.white70,
                                    onPressed: () {},
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Действия (чипы)
                    SizedBox(
                      height: 44,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _actionChip('Показать все', _onTextChanged),
                          _actionChip('Копировать всё', _copyAllResults),
                          _actionChip('Очистить', _clearAll),
                          _actionChip('Только кириллица', () {
                            final text = _controller.text;
                            if (text.isNotEmpty) {
                              setState(() {
                                _results = _generateCyrillicShifts(text);
                                _cyrCount = _cyrLower.length;
                                _latCount = 0;
                              });
                            }
                          }),
                          _actionChip('Только латиница', () {
                            final text = _controller.text;
                            if (text.isNotEmpty) {
                              setState(() {
                                _results = _generateLatinShifts(text);
                                _latCount = _latLower.length;
                                _cyrCount = 0;
                              });
                            }
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Результаты: варианты расшифровки
                    Expanded(
                      child: _results.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.auto_awesome,
                                    color: Colors.white70,
                                    size: 64,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Варианты расшифровки появятся здесь',
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Введите текст на русском или английском',
                                    style: TextStyle(color: Colors.white54, fontSize: 14),
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              itemCount: _results.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final text = _results[index];

                                // корректная метка для разных режимов:
                                String label;
                                if (_cyrCount > 0 && _latCount == 0) {
                                  // Только кириллица
                                  label = 'Сдвиг +${index + 1}';
                                } else if (_latCount > 0 && _cyrCount == 0) {
                                  // Только латиница
                                  label = 'Shift +${index + 1}';
                                } else {
                                  // Смешанный режим
                                  label = 'Сдвиг +${index + 1}';
                                }

                                return Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF232323),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF2C2C2C),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          label,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: SelectableText(
                                          text,
                                          style: const TextStyle(color: Colors.white),
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.copy),
                                        color: Colors.white70,
                                        onPressed: () => _copyToClipboard(text),
                                        tooltip: 'Копировать вариант',
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getModeInfo() {
    final text = _controller.text;
    final hasCyr = RegExp(r'[А-Яа-яЁё]').hasMatch(text);
    final hasLat = RegExp(r'[A-Za-z]').hasMatch(text);

    if (text.isEmpty) {
      return 'Введите текст для шифрования/дешифрования';
    } else if (hasCyr && !hasLat) {
      return 'Режим: Кириллица (33 варианта сдвига)';
    } else if (hasLat && !hasCyr) {
      return 'Режим: Латиница (26 вариантов сдвига)';
    } else {
      return 'Режим: Смешанный текст (сдвиг обоих алфавитов)';
    }
  }

  // Вынесенный на уровень класса хелпер для чипов
  Widget _actionChip(String text, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF3A3A3A)),
          ),
          child: Center(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}