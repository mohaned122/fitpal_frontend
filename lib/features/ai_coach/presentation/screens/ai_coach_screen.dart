import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../data/repositories/ai_coach_repository.dart';
import '../../domain/models/chat_message.dart';

class AiCoachScreen extends ConsumerStatefulWidget {
  const AiCoachScreen({super.key});

  @override
  ConsumerState<AiCoachScreen> createState() => _AiCoachScreenState();
}

class _AiCoachScreenState extends ConsumerState<AiCoachScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  final List<String> _suggestedPrompts = [
    'How can I meet my daily protein needs?',
    'What helps recovery after strength training?',
    'Suggest a balanced workout for my goals.',
  ];

  @override
  void initState() {
    super.initState();
    _loadInitialMessages();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialMessages() async {
    final repo = ref.read(aiCoachRepositoryProvider);
    final initial = await repo.getInitialMessages();
    if (mounted) {
      setState(() {
        _messages.addAll(initial);
      });
      _scrollToBottom();
    }
  }

  Future<void> _sendMessage([String? customPrompt]) async {
    final text = customPrompt ?? _inputController.text.trim();
    if (text.isEmpty || _isLoading) return;

    if (customPrompt == null) {
      _inputController.clear();
    }

    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: text,
      sender: MessageSender.user,
      timestamp: DateTime.now(),
    );

    setState(() {
      _messages.add(userMessage);
      _isLoading = true;
    });

    _scrollToBottom();

    final repo = ref.read(aiCoachRepositoryProvider);
    late final ChatMessage aiReply;
    try {
      aiReply = await repo.sendMessage(text);
    } on AiCoachException catch (error) {
      aiReply = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: error.message,
        sender: MessageSender.ai,
        timestamp: DateTime.now(),
      );
    }

    if (mounted) {
      setState(() {
        _messages.add(aiReply);
        _isLoading = false;
      });
      _scrollToBottom();
    }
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.accentPurple,
              size: 22,
            ),
            SizedBox(width: 8),
            Text('FitPal AI Coach'),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Suggested Prompts horizontal bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppColors.darkSurface.withValues(alpha: 0.5),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _suggestedPrompts.map((prompt) {
                    return GestureDetector(
                      onTap: () => _sendMessage(prompt),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.darkSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.accentPurple.withValues(
                              alpha: 0.4,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.bolt,
                              color: AppColors.accentPurple,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              prompt,
                              style: const TextStyle(
                                color: AppColors.textPrimaryDark,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // Messages ListView
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];
                  final isUser = message.sender == MessageSender.user;

                  return Align(
                    alignment: isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.78,
                      ),
                      decoration: BoxDecoration(
                        color: isUser
                            ? AppColors.primary
                            : AppColors.darkSurface,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: Radius.circular(isUser ? 16 : 4),
                          bottomRight: Radius.circular(isUser ? 4 : 16),
                        ),
                        border: isUser
                            ? null
                            : Border.all(color: AppColors.darkBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!isUser) ...[
                            const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_awesome,
                                  color: AppColors.accentPurple,
                                  size: 14,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'FitPal AI',
                                  style: TextStyle(
                                    color: AppColors.accentPurple,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                          ],
                          Text(
                            message.content,
                            style: TextStyle(
                              color: isUser
                                  ? Colors.white
                                  : AppColors.textPrimaryDark,
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                          if (!isUser && message.hasSourceMetadata) ...[
                            const SizedBox(height: 10),
                            Text(
                              message.sources.isEmpty
                                  ? 'No knowledge-base sources were retrieved; profile context is used only when relevant.'
                                  : 'Knowledge sources',
                              style: const TextStyle(
                                color: AppColors.textMutedDark,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            ...message.sources.map(
                              (source) => Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '${source.source}'
                                  '${source.page == null ? '' : ' · page ${source.page}'}',
                                  style: const TextStyle(
                                    color: AppColors.accentPurple,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Typing Indicator
            if (_isLoading) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.accentPurple,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'AI Coach is thinking...',
                      style: AppTextStyles.labelMedium().copyWith(
                        color: AppColors.accentPurple,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Chat Input Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.darkSurface,
                border: Border(top: BorderSide(color: AppColors.darkBorder)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      style: const TextStyle(color: AppColors.textPrimaryDark),
                      decoration: const InputDecoration(
                        hintText: 'Ask your AI fitness coach...',
                        hintStyle: TextStyle(
                          color: AppColors.textMutedDark,
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _sendMessage(),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.send_rounded, size: 20),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
