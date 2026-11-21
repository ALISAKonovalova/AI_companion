import 'dart:convert';
import 'package:flutter/material.dart';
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

  @override
  void initState() {
    super.initState();
    _messages.add({
      'role': 'ai',
      'text': widget.character['greeting'] ?? 'Привет! Я тут.',
    });
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      // Пока заглушка
      _messages.add({'role': 'ai', 'text': 'Я пока не подключен к нейросети, но скоро буду отвечать!'});
    });
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 1. ВЕРХНЯЯ ПАНЕЛЬ (Аватарка + Имя)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Colors.black12)),
          ),
          child: Row(
            children: [
              // Круглая аватарка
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
                        child: Icon(Icons.person, color: Colors.white, size: 20),
                      ),
              ),
              const SizedBox(width: 12),
              // Имя
              Text(
                widget.character['name'] ?? 'Персонаж',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),

        // 2. ОБЛАСТЬ СООБЩЕНИЙ
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length,
            itemBuilder: (context, index) {
              final msg = _messages[index];
              final isUser = msg['role'] == 'user';
              
              return Align(
                alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isUser ? AppTheme.primaryColor : Colors.white,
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

        // 3. ПОЛЕ ВВОДА И КНОПКА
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
              // Фиолетовая кнопка "Отправить" (в виде иконки)
              IconButton(
                icon: const Icon(Icons.send, color: AppTheme.primaryColor),
                onPressed: _sendMessage,
              ),
            ],
          ),
        ),
      ],
    );
  }
}