import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/chat_message.dart';

abstract class AiCoachRepository {
  Future<List<ChatMessage>> getInitialMessages();
  Future<ChatMessage> sendMessage(String userPrompt);
}

class MockAiCoachRepository implements AiCoachRepository {
  final List<ChatMessage> _messages = [
    ChatMessage(
      id: 'msg_1',
      content:
          "Hello Alex! 👋 I'm your FitPal AI Coach. I've analyzed your daily goals: you're 750 calories away from your target today with 40g protein remaining. How can I help you smash your fitness targets?",
      sender: MessageSender.ai,
      timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
    ),
  ];

  @override
  Future<List<ChatMessage>> getInitialMessages() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.unmodifiable(_messages);
  }

  @override
  Future<ChatMessage> sendMessage(String userPrompt) async {
    await Future.delayed(const Duration(milliseconds: 800));

    String replyText =
        "Great question! Based on your target weight of 70kg, staying consistent with high protein post-workout meals and 3L of water daily will maximize your fat loss while preserving muscle mass.";

    final lower = userPrompt.toLowerCase();
    if (lower.contains('protein') || lower.contains('food') || lower.contains('eat')) {
      replyText =
          "To reach your remaining 40g protein target today, I recommend a grilled salmon fillet with quinoa or a double-scoop whey isolate shake!";
    } else if (lower.contains('workout') || lower.contains('exercise') || lower.contains('bench')) {
      replyText =
          "Your upper body power workout today includes 4 sets of Barbell Bench Press! Make sure to warm up your rotator cuffs and maintain full range of motion.";
    } else if (lower.contains('water') || lower.contains('hydrate')) {
      replyText =
          "You have logged 2.1L out of your 3.0L water goal today. Drink another 2 glasses (900ml) before your workout session!";
    }

    final responseMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: replyText,
      sender: MessageSender.ai,
      timestamp: DateTime.now(),
    );

    _messages.add(responseMsg);
    return responseMsg;
  }
}

final aiCoachRepositoryProvider = Provider<AiCoachRepository>((ref) {
  return MockAiCoachRepository();
});
