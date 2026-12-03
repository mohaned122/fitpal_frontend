import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/models/chat_message.dart';

abstract class AiCoachRepository {
  Future<List<ChatMessage>> getInitialMessages();
  Future<ChatMessage> sendMessage(String userPrompt);
}

class AiCoachException implements Exception {
  final String message;

  const AiCoachException(this.message);
}

class ApiAiCoachRepository implements AiCoachRepository {
  final ApiClient _apiClient;
  final List<ChatMessage> _messages = [
    ChatMessage(
      id: 'msg_1',
      content: 'Hello! I am your FitPal AI Coach. How can I help you today?',
      sender: MessageSender.ai,
      timestamp: DateTime.now(),
    ),
  ];

  ApiAiCoachRepository(this._apiClient);

  @override
  Future<List<ChatMessage>> getInitialMessages() async {
    return List.unmodifiable(_messages);
  }

  @override
  Future<ChatMessage> sendMessage(String userPrompt) async {
    late final Response<Map<String, dynamic>> response;
    try {
      response = await _apiClient.dio.post<Map<String, dynamic>>(
        AppConfig.aiApiUrl,
        data: {'message': userPrompt},
      );
    } on DioException catch (error) {
      throw AiCoachException(_messageFor(error));
    }

    final replyText = response.data?['answer'];
    final rawSources = response.data?['sources'];
    if (replyText is! String ||
        replyText.trim().isEmpty ||
        rawSources is! List ||
        rawSources.any((source) => source is! Map<String, dynamic>)) {
      throw const AiCoachException(
        'FitPal AI returned an invalid response. Please try again.',
      );
    }
    late final List<ChatSource> sources;
    try {
      sources = rawSources
          .cast<Map<String, dynamic>>()
          .map(ChatSource.fromJson)
          .toList();
    } on FormatException {
      throw const AiCoachException(
        'FitPal AI returned invalid source details. Please try again.',
      );
    }

    final responseMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: replyText.trim(),
      sender: MessageSender.ai,
      timestamp: DateTime.now(),
      sources: sources,
      hasSourceMetadata: true,
    );

    _messages.add(responseMsg);
    return responseMsg;
  }

  String _messageFor(DioException error) {
    return switch (error.response?.statusCode) {
      401 => 'Your session has expired. Please sign in again.',
      422 =>
        'Your message could not be processed. Please check it and try again.',
      502 ||
      503 => 'FitPal AI is temporarily unavailable. Please try again later.',
      null =>
        'Could not connect to FitPal. Check your connection and try again.',
      _ => 'FitPal AI could not answer right now. Please try again.',
    };
  }
}

final aiCoachRepositoryProvider = Provider<AiCoachRepository>((ref) {
  return ApiAiCoachRepository(ref.watch(apiClientProvider));
});
