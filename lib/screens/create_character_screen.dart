import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_theme.dart';

class CreateCharacterScreen extends StatefulWidget {
  const CreateCharacterScreen({super.key});

  @override
  State<CreateCharacterScreen> createState() => _CreateCharacterScreenState();
}

class _CreateCharacterScreenState extends State<CreateCharacterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _greetingController = TextEditingController();
  
  // Выбранный характер
  String _selectedPersonality = 'Дружелюбный';
  final List<String> _personalities = [
    'Дружелюбный',
    'Загадочный',
    'Грубый',
    'Милая',
    'Агрессивный',
    'Мудрый'
  ];

  // Картинка в виде строки Base64
  String? _avatarBase64;

  // Функция выбора картинки
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      // Читаем файл и кодируем в Base64
      final bytes = await image.readAsBytes();
      setState(() {
        _avatarBase64 = base64Encode(bytes);
      });
    }
  }

  void _saveCharacter() {
    final name = _nameController.text.trim();
    final greeting = _greetingController.text.trim();

    if (name.isEmpty || greeting.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните имя и приветствие!')),
      );
      return;
    }

    // Возвращаем данные обратно на предыдущий экран
    Navigator.pop(context, {
      'name': name,
      'personality': _selectedPersonality,
      'greeting': greeting,
      'avatar': _avatarBase64 ?? '', // Если картинки нет, передаем пустую строку
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Создать персонажа'),
        backgroundColor: AppTheme.backgroundColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // --- ЗАГРУЗКА КАРТИНКИ ---
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 60,
                backgroundColor: Colors.white,
                backgroundImage: _avatarBase64 != null
                    ? MemoryImage(base64Decode(_avatarBase64!))
                    : null,
                child: _avatarBase64 == null
                    ? const Icon(Icons.add_a_photo, size: 40, color: Colors.grey)
                    : null,
              ),
            ),
            const SizedBox(height: 20),

            // --- ИМЯ ---
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Имя персонажа',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 20),

            // --- ХАРАКТЕР (Кнопки) ---
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Выберите характер:', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: _personalities.map((p) {
                return ChoiceChip(
                  label: Text(p),
                  selected: _selectedPersonality == p,
                  onSelected: (selected) {
                    setState(() {
                      _selectedPersonality = p;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // --- ПЕРВОЕ СООБЩЕНИЕ ---
            TextField(
              controller: _greetingController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Первое сообщение от персонажа',
                hintText: 'Например: Привет! Как дела?',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 30),

            // --- КНОПКА СОХРАНИТЬ ---
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _saveCharacter,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text('Сохранить', style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}