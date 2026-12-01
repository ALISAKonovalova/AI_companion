import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

class ChatArea extends StatefulWidget {
  final Map<String, String> character;
  const ChatArea({super.key, required this.character});
  @override
  State<ChatArea> createState() => _ChatAreaState();
}

class _ChatAreaState extends State<ChatArea> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;

  final String ollamaUrl = "http://localhost:11434/api/chat";

  // Ключ для хранения истории (уникальный для каждого персонажа)
  String get _historyKey =>
      'chat_history_${widget.character['name']}';

  @override
  void initState() {
    super.initState();
    _loadHistory(); // ЗАГРУЖАЕМ ИСТОРИЮ ПРИ ОТКРЫТИИ
  }

  // Загрузка истории из памяти
  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final savedMessages = prefs.getStringList(_historyKey);

    if (savedMessages != null && savedMessages.isNotEmpty) {
      setState(() {
        _messages.addAll(
          savedMessages.map((msg) {
            final parts = msg.split('|||');
            return {'role': parts[0], 'text': parts[1]};
          }).toList(),
        );
      });
    } else {
      // Если истории нет, добавляем приветствие
      setState(() {
        _messages.add({
          'role': 'ai',
          'text': widget.character['greeting'] ?? 'Привет! Я тут.',
        });
      });
    }
  }

  // Сохранение истории в память
  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final stringList = _messages
        .map((msg) => '${msg['role']}|||${msg['text']}')
        .toList();
    await prefs.setStringList(_historyKey, stringList);
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _isLoading = true;
    });
    await _saveHistory(); // СОХРАНЯЕМ СООБЩЕНИЕ ПОЛЬЗОВАТЕЛЯ
    _controller.clear();

    try {
      final systemPrompt =
          'Ты — ${widget.character['name']}. Твой характер: ${widget.character['personality']}. Твое приветствие: ${widget.character['greeting']}. Отвечай коротко, от первого лица и строго в этом стиле. Не пиши, что ты ИИ.';

      final response = await http.post(
        Uri.parse(ollamaUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "model": "llama3.2",
          "messages": [
            {"role": "system", "content": systemPrompt},
            {"role": "user", "content": text},
          ],
          "stream": false,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final reply = data['message']['content'];

        setState(() {
          _messages.add({'role': 'ai', 'text': reply});
        });
        await _saveHistory(); // СОХРАНЯЕМ ОТВЕТ ИИ
      } else {
        setState(() {
          _messages.add({
            'role': 'ai',
            'text':
                'Ошибка локального сервера (${response.statusCode}).',
          });
        });
      }
    } catch (e) {
      setState(() {
        _messages.add({
          'role': 'ai',
          'text':
              'Техническая ошибка: $e. Проверь, запущена ли Ollama.',
        });
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Colors.black12)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: (widget.character['avatar'] ?? '').isNotEmpty
                    ? Image.memory(
                        base64Decode(widget.character['avatar']!),
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                      )
                    : const CircleAvatar(
                        radius: 20,
                        backgroundColor: AppTheme.primaryColor,
                        child: Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Text(
                widget.character['name'] ?? 'Персонаж',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length,
            itemBuilder: (context, index) {
              final msg = _messages[index];
              final isUser = msg['role'] == 'user';
              return Align(
                alignment: isUser
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isUser
                        ? AppTheme.primaryColor
                        : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    msg['text']!,
                    style: TextStyle(
                      color: isUser ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              'Печатает...',
              style: TextStyle(color: Colors.black54),
            ),
          ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Colors.black12)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'Напиши сообщение...',
                    border: InputBorder.none,
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.send,
                  color: AppTheme.primaryColor,
                ),
                onPressed: _sendMessage,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
