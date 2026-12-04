import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../models/chat_message.dart';
import '../services/chat_api_service.dart';
import '../widgets/chat_bubble.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({
    super.key,
    this.isDarkMode = false,
    this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback? onToggleTheme;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [
    ChatMessage(
      text: 'Halo! Aku Abot. Ada yang bisa aku bantu?',
      isUser: false,
    ),
  ];

  bool _isSending = false;
  bool _isLoadingHistory = true;
  String _currentSessionId = '';
  List<Map<String, dynamic>> _sessions = [];

  static const String _historyKey = 'abot_chat_history';

  static const List<String> _suggestions = [
    'Halo',
    'Apa kabar?',
    'Apa itu vibe coding?',
    'Tips fokus saat ngoding',
  ];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _isSending = true;
      _controller.clear();
    });
    await _saveCurrentSession();
    _scrollToBottom();

    final api = ChatApiService(
      apiUrl: AppConfig.apiUrl(defaultTargetPlatform),
      apiKey: AppConfig.apiKey,
    );

    try {
      final reply = await api.sendMessage(text);
      if (!mounted) return;

      setState(() {
        _messages.add(ChatMessage(text: reply, isUser: false));
        _isSending = false;
      });
      await _saveCurrentSession();
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _messages.add(
          const ChatMessage(
            text:
                'Tidak dapat terhubung ke server PHP. Pastikan server PHP aktif dan berjalan pada port 3000.',
            isUser: false,
          ),
        );
        _isSending = false;
      });
      await _saveCurrentSession();
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final encodedSessions = prefs.getStringList(_historyKey) ?? [];
    final sessions = encodedSessions
        .map((item) {
          final value = jsonDecode(item);
          return value is Map<String, dynamic>
              ? value
              : Map<String, dynamic>.from(value as Map);
        })
        .toList();

    if (!mounted) return;
    setState(() {
      _sessions = sessions;
      _isLoadingHistory = false;
    });

    if (_sessions.isNotEmpty) {
      _openSession(_sessions.first);
    }
  }

  Future<void> _saveCurrentSession() async {
    final userMessages =
        _messages.where((message) => message.isUser).toList();
    if (userMessages.isEmpty) return;

    final firstUserMessage = userMessages.first.text;
    final now = DateTime.now();
    _currentSessionId = _currentSessionId.isEmpty
        ? now.microsecondsSinceEpoch.toString()
        : _currentSessionId;

    final session = <String, dynamic>{
      'id': _currentSessionId,
      'title': firstUserMessage,
      'updatedAt': now.toIso8601String(),
      'messages': _messages.map((message) => message.toJson()).toList(),
    };

    _sessions.removeWhere((item) => item['id'] == _currentSessionId);
    _sessions.insert(0, session);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _historyKey,
      _sessions.map((item) => jsonEncode(item)).toList(),
    );
  }

  void _openSession(Map<String, dynamic> session) {
    final rawMessages = session['messages'] as List<dynamic>? ?? [];
    setState(() {
      _currentSessionId = session['id']?.toString() ?? '';
      _messages
        ..clear()
        ..addAll(
          rawMessages
              .whereType<Map>()
              .map(
                (item) => ChatMessage.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              ),
        );
    });
    _scrollToBottom();
  }

  Future<void> _deleteSession(String id) async {
    setState(() {
      _sessions.removeWhere((item) => item['id'] == id);
      if (_currentSessionId == id) {
        _currentSessionId = '';
        _messages
          ..clear()
          ..add(
            const ChatMessage(
              text: 'Percakapan dimulai ulang. Ada yang bisa aku bantu?',
              isUser: false,
            ),
          );
      }
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _historyKey,
      _sessions.map((item) => jsonEncode(item)).toList(),
    );
  }

  void _resetChatState() {
    _currentSessionId = '';
    setState(() {
      _messages
        ..clear()
        ..add(
          const ChatMessage(
            text: 'Percakapan dimulai ulang. Ada yang bisa aku bantu?',
            isUser: false,
          ),
        );
    });
  }

  Future<void> _resetChat() async {
    await _saveCurrentSession();
    if (!mounted) return;
    _resetChatState();
  }

  void _sendSuggestion(String text) {
    _controller.text = text;
    _sendMessage();
  }

  String _formatHistoryDate(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return '';

    final now = DateTime.now();
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 10),
                child: Text(
                  'Riwayat Chat',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isSending
                        ? null
                        : () {
                            Navigator.pop(context);
                            _resetChat();
                          },
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Percakapan baru'),
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: _isLoadingHistory
                    ? const Center(child: CircularProgressIndicator())
                    : _sessions.isEmpty
                        ? const Center(
                            child: Text(
                              'Belum ada riwayat chat',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: _sessions.length,
                            itemBuilder: (_, index) {
                              final session = _sessions[index];
                              final id = session['id']?.toString() ?? '';
                              final title =
                                  session['title']?.toString() ?? 'Percakapan';
                              final date =
                                  _formatHistoryDate(session['updatedAt']?.toString() ?? '');
                              final isActive = id == _currentSessionId;

                              return ListTile(
                                selected: isActive,
                                selectedTileColor:
                                    const Color(0xFFEDEAFF),
                                leading: const Icon(
                                  Icons.chat_bubble_outline_rounded,
                                ),
                                title: Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: date.isEmpty ? null : Text(date),
                                trailing: IconButton(
                                  tooltip: 'Hapus riwayat',
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 20,
                                  ),
                                  onPressed: () => _deleteSession(id),
                                ),
                                onTap: _isSending
                                    ? null
                                    : () {
                                        Navigator.pop(context);
                                        _openSession(session);
                                      },
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        backgroundColor: colors.surface,
        surfaceTintColor: colors.surface,
        titleSpacing: 16,
        actions: [
          IconButton(
            tooltip: widget.isDarkMode
                ? 'Aktifkan Light Mode'
                : 'Aktifkan Dark Mode',
            onPressed: widget.onToggleTheme,
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
          IconButton(
            tooltip: 'Mulai percakapan baru',
            onPressed: _isSending ? null : _resetChat,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
        title: const Row(
          children: [
            CircleAvatar(
              backgroundColor: Color(0xFF6C63FF),
              child: Icon(Icons.smart_toy_rounded, color: Colors.white, size: 21),
            ),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Abot', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                Text('Online', style: TextStyle(fontSize: 12, color: Color(0xFF43A047))),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
              itemCount: _messages.length,
              itemBuilder: (_, index) => ChatBubble(message: _messages[index]),
            ),
          ),
          if (_isSending)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Abot sedang mengetik...',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: const BoxDecoration(
                color: Colors.transparent,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Ketik pesan...',
                        filled: true,
                        fillColor: colors.surfaceContainerHighest,
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: colors.primary,
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: _isSending ? null : _sendMessage,
                      icon: _isSending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.send_rounded, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!_isSending)
            Container(
              height: 50,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 12),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _suggestions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, index) => ActionChip(
                  label: Text(_suggestions[index]),
                  onPressed: () => _sendSuggestion(_suggestions[index]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
