import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import 'create_character_screen.dart';
import 'chat_screen.dart'; // <-- Импортируем наш новый ChatArea

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, String>> _characters = [];
  // Переменная: какого персонажа мы сейчас открыли (null = никого)
  Map<String, String>? _selectedCharacter;

  @override
  void initState() {
    super.initState();
    _loadCharacters();
  }

  Future<void> _loadCharacters() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('characters');
    if (data != null) {
      setState(() {
        _characters = List<Map<String, String>>.from(
          jsonDecode(data).map((x) => Map<String, String>.from(x)),
        );
      });
    }
  }

  Future<void> _saveCharacters() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('characters', jsonEncode(_characters));
  }

  void _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, '/');
    }
  }

  void _createCharacter() async {
    final newChar = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CreateCharacterScreen(),
      ),
    );

    if (newChar != null) {
      setState(() {
        _characters.add(Map<String, String>.from(newChar));
      });
      _saveCharacters();
    }
  }

  void _deleteCharacter(int index) {
    setState(() {
      _characters.removeAt(index);
      // Если удалили того, с кем сейчас общаемся — закрываем чат
      if (_selectedCharacter != null &&
          _selectedCharacter == _characters[index]) {
        _selectedCharacter = null;
      }
    });
    _saveCharacters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Row(
        children: [
          // --- ЛЕВАЯ ПАНЕЛЬ ---
          Container(
            width: 250,
            color: AppTheme.sidebarColor,
            child: Theme(
              data: Theme.of(context).copyWith(
                iconTheme: const IconThemeData(color: Colors.white),
                textTheme: Theme.of(context).textTheme.apply(
                  bodyColor: Colors.white,
                  displayColor: Colors.white,
                ),
                listTileTheme: const ListTileThemeData(
                  textColor: Colors.white,
                  iconColor: Colors.white,
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  FutureBuilder<String?>(
                    future: AuthService.getUserEmail(),
                    builder: (context, snapshot) {
                      return ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppTheme.primaryColor,
                          child: Icon(
                            Icons.person,
                            color: Colors.white,
                          ),
                        ),
                        title: const Text(
                          'Мой профиль',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          snapshot.data ?? 'user@mail.ru',
                        ),
                      );
                    },
                  ),
                  const Divider(color: Colors.white54),
                  ListTile(
                    leading: const Icon(Icons.add_circle_outline),
                    title: const Text('Создать персонажа'),
                    onTap: _createCharacter,
                  ),
                  const Spacer(),
                  ListTile(
                    leading: const Icon(Icons.exit_to_app),
                    title: const Text('Выйти'),
                    onTap: () => _logout(context),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // --- ПРАВАЯ ЧАСТЬ ---
          Expanded(
            child: _selectedCharacter != null
                // Если выбран персонаж, показываем чат
                ? Column(
                    children: [
                      // Кнопка "Назад к персонажам" (чтобы не застрять в чате)
                      Align(
                        alignment: Alignment.topLeft,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: TextButton.icon(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.black54,
                            ),
                            label: const Text(
                              'К персонажам',
                              style: TextStyle(color: Colors.black54),
                            ),
                            onPressed: () => setState(
                              () => _selectedCharacter = null,
                            ),
                          ),
                        ),
                      ),
                      // Сам чат
                      Expanded(
                        child: ChatArea(
                          character: _selectedCharacter!,
                        ),
                      ),
                    ],
                  )
                // Если персонаж не выбран, показываем сетку
                : _characters.isEmpty
                ? const Center(
                    child: Text(
                      'У тебя пока нет персонажей.\nНажми на кнопку слева, чтобы создать!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.black54,
                      ),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.75,
                          ),
                      itemCount: _characters.length,
                      itemBuilder: (context, index) {
                        final char = _characters[index];
                        return GestureDetector(
                          // ВОТ ЗДЕСЬ МЫ ОТКРЫВАЕМ ЧАТ (просто меняем переменную)
                          onTap: () {
                            setState(() {
                              _selectedCharacter = char;
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    16,
                                  ),
                                  child:
                                      (char['avatar'] ?? '')
                                          .isNotEmpty
                                      ? Image.memory(
                                          base64Decode(
                                            char['avatar']!,
                                          ),
                                          fit: BoxFit.cover,
                                        )
                                      : Container(
                                          color:
                                              AppTheme.primaryColor,
                                          child: const Icon(
                                            Icons.person,
                                            color: Colors.white,
                                            size: 60,
                                          ),
                                        ),
                                ),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    16,
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          Colors.black.withOpacity(
                                            0.8,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 10,
                                  left: 10,
                                  right: 10,
                                  child: Text(
                                    char['name']!,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () =>
                                        _deleteCharacter(index),
                                    child: Container(
                                      padding: const EdgeInsets.all(
                                        4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black
                                            .withOpacity(0.4),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        size: 16,
                                        color:
                                            Colors.deepPurpleAccent,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
