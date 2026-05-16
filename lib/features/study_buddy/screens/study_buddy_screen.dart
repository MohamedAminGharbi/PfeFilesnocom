// Provides the conversational interface for interacting with the AI study assistant.

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../../core/theme/app_colors.dart';
import '../models/chat_message.dart';
import '../services/ai_service.dart';

class StudyBuddyScreen extends StatefulWidget {
  const StudyBuddyScreen({super.key});

  @override
  State<StudyBuddyScreen> createState() => _StudyBuddyScreenState();
}

class _StudyBuddyScreenState extends State<StudyBuddyScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _messages.add(
      ChatMessage(
        text: "Hello! I am your ISET Study Buddy. How can I help you with your IT and Engineering studies today?",
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
  }

  void _startNewChat() {
    setState(() {
      _messages.clear();
      _messages.add(
        ChatMessage(
          text: "Hello! I am your ISET Study Buddy. How can I help you with your IT and Engineering studies today?",
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
      _isLoading = false;
    });
  }

  Future<void> _sendMessage() async {
    if (_controller.text.trim().isEmpty) return;

    final userText = _controller.text.trim();
    _controller.clear();

    setState(() {
      _messages.add(
        ChatMessage(
          text: userText,
          isUser: true,
          timestamp: DateTime.now(),
        ),
      );
      _isLoading = true;
    });

    _scrollToBottom();

    final reply = await AiService.sendMessage(userText, _messages);

    setState(() {
      _messages.add(
        ChatMessage(
          text: reply,
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
      _isLoading = false;
    });

    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 200,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(
          'AI Course Assistant',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.headerText(context))
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add_comment_rounded, color: AppColors.accentBlue),
            tooltip: 'New Chat',
            onPressed: _startNewChat,
          ),
          const SizedBox(width: 12),
        ],
        backgroundColor: AppColors.surfaceBg(context),
        elevation: 1,
        iconTheme: IconThemeData(color: AppColors.headerText(context)),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 80),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(message);
              },
            ),
          ),
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accentBlue)),
                  const SizedBox(width: 8),
                  Text("Study Buddy is thinking...", style: TextStyle(color: AppColors.mutedText(context))),
                ],
              ),
            ),
          _buildMessageInput(context),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!message.isUser) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.accentBlue.withValues(alpha: 0.2),
              child: Icon(Icons.smart_toy_rounded, size: 18, color: AppColors.accentBlue),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
              decoration: BoxDecoration(
                color: message.isUser ? AppColors.accentBlue : AppColors.cardBg(context),
                borderRadius: BorderRadius.circular(20).copyWith(
                  bottomRight: message.isUser ? const Radius.circular(4) : const Radius.circular(20),
                  bottomLeft: !message.isUser ? const Radius.circular(4) : const Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(color: AppColors.shadowColor(context), blurRadius: 4, offset: const Offset(0, 2))
                ],
              ),
              child: message.isUser
                  ? Text(
                      message.text,
                      style: const TextStyle(fontSize: 15, color: Colors.white),
                    )
                  : MarkdownBody(
                      data: message.text,
                      selectable: true,
                      styleSheet: MarkdownStyleSheet(
                        p: TextStyle(fontSize: 15, color: AppColors.mainText(context)),
                        code: TextStyle(backgroundColor: AppColors.scaffoldBg(context), color: AppColors.accentBlue),
                        codeblockDecoration: BoxDecoration(
                          color: AppColors.scaffoldBg(context),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
            ),
          ),
          if (message.isUser) const SizedBox(width: 24),
        ],
      ),
    );
  }

  Widget _buildMessageInput(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.transparent,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBg(context),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderColor(context)),
                ),
                child: TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.send,
                  style: TextStyle(color: AppColors.mainText(context)),
                  decoration: InputDecoration(
                    hintText: 'Ask your study buddy...',
                    hintStyle: TextStyle(color: AppColors.mutedText(context)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: InputBorder.none,
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _sendMessage,
              child: CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.accentBlue,
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
