import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:chat_bubbles/chat_bubbles.dart';
import 'package:http/http.dart' as http;
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:language_project/services/notification_service.dart';

class WhatsAppChatPage extends StatefulWidget {
  final String otherUserId;

  const WhatsAppChatPage({super.key, required this.otherUserId});

  @override
  State<WhatsAppChatPage> createState() => _WhatsAppChatPageState();
}

class _WhatsAppChatPageState extends State<WhatsAppChatPage> {
  final supabase = Supabase.instance.client;
  final List<Map<String, dynamic>> _messages = [];
  late final String _currentUserId;
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  Timer? _typingTimer;
  bool _showEmojiPicker = false;

  @override
  void initState() {
    super.initState();
    _currentUserId = supabase.auth.currentUser!.id;
    _loadMessages();
    _listenToRealtime();
    _listenToTyping();
    _controller.addListener(_onTyping);
  }

  void _onTyping() {
    _setTyping(true);
    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 2), () => _setTyping(false));
  }

  void _setTyping(bool isTyping) {
    supabase.from('typing_status').upsert({
      'user_id': _currentUserId,
      'receiver_id': widget.otherUserId,
      'is_typing': isTyping,
    });
  }

  void _listenToTyping() {
    supabase
        .channel('public:typing_status')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'typing_status',
          callback: (payload) {
            final data = payload.newRecord;
            if (data['user_id'] == widget.otherUserId &&
                data['receiver_id'] == _currentUserId &&
                data['is_typing'] == true) {
              setState(() => _isTyping = true);
              Future.delayed(const Duration(seconds: 3), () {
                setState(() => _isTyping = false);
              });
            }
          },
        )
        .subscribe();
  }

  void _loadMessages() async {
    final response = await supabase
        .from('messages')
        .select()
        .or('and(sender_id.eq.$_currentUserId,receiver_id.eq.${widget.otherUserId}),and(sender_id.eq.${widget.otherUserId},receiver_id.eq.$_currentUserId)')
        .order('created_at');

    final data = response as List;
    final filtered = data.cast<Map<String, dynamic>>().where((msg) =>
        (msg['sender_id'] == _currentUserId &&
            msg['receiver_id'] == widget.otherUserId) ||
        (msg['receiver_id'] == _currentUserId &&
            msg['sender_id'] == widget.otherUserId));

    setState(() {
      _messages.clear();
      _messages.addAll(filtered.toList().reversed);
    });

    _scrollToBottom();
  }

  void _listenToRealtime() {
    supabase
        .channel('public:messages')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          callback: (payload) {
            final msg = payload.newRecord;
            if ((msg['sender_id'] == _currentUserId &&
                    msg['receiver_id'] == widget.otherUserId) ||
                (msg['receiver_id'] == _currentUserId &&
                    msg['sender_id'] == widget.otherUserId)) {
              setState(() {
                _messages.add(msg);
              });
              _scrollToBottom();
            }
          },
        )
        .subscribe();
  }

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final translated = await _translateIfNeeded(text);
    await supabase.from('messages').insert({
      'sender_id': _currentUserId,
      'receiver_id': widget.otherUserId,
      'content': translated,
    });

    _controller.clear();
    _setTyping(false);
  }

  Future<String> _translateIfNeeded(String text) async {
    const apiKey = 'YOUR_GOOGLE_API_KEY';
    final url = Uri.parse(
        'https://translation.googleapis.com/language/translate/v2?key=$apiKey');

    final response = await http.post(url, body: {
      'q': text,
      'target': 'en',
    });

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data']['translations'][0]['translatedText'];
    } else {
      return text;
    }
  }

  Widget _buildBubble(Map<String, dynamic> msg) {
    final isMine = msg['sender_id'] == _currentUserId;
    return BubbleSpecialThree(
      text: msg['content'],
      isSender: isMine,
      color: isMine ? Colors.green.shade400 : Colors.grey.shade300,
      textStyle: TextStyle(
        color: isMine ? Colors.white : Colors.black87,
        fontSize: 16,
      ),
      tail: true,
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _typingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(" Chat "),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          if (_isTyping)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text("Typing...", style: TextStyle(color: Colors.grey)),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              reverse: false,
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (_, index) => _buildBubble(_messages[index]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.emoji_emotions_outlined),
                      onPressed: () {
                        FocusScope.of(context).unfocus();
                        setState(() => _showEmojiPicker = !_showEmojiPicker);
                      },
                    ),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: const InputDecoration(
                          hintText: "Type a message...",
                          border: InputBorder.none,
                        ),
                        onChanged: (_) => _onTyping(),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.send),
                      onPressed: _sendMessage,
                    ),
                  ],
                ),
                if (_showEmojiPicker)
                  SizedBox(
                    height: 250,
                    child: EmojiPicker(
                      onEmojiSelected: (category, emoji) {
                        _controller.text += emoji.emoji;
                        _controller.selection = TextSelection.fromPosition(
                          TextPosition(offset: _controller.text.length),
                        );
                      },
                      config: const Config(
                        columns: 7,
                        emojiSizeMax: 32,
                        bgColor: Color(0xFFF2F2F2),
                        indicatorColor: Colors.green,
                        iconColor: Colors.grey,
                        iconColorSelected: Colors.green,
                        backspaceColor: Colors.red,
                        recentsLimit: 28,
                        categoryIcons: CategoryIcons(),
                        buttonMode: ButtonMode.MATERIAL,
                      ),
                    ),
                  ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
