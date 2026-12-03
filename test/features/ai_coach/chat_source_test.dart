import 'package:flutter_test/flutter_test.dart';

import 'package:fitpal/features/ai_coach/domain/models/chat_message.dart';

void main() {
  test('parses source metadata returned by the chat API', () {
    final source = ChatSource.fromJson({
      'source': 'training-guide.pdf',
      'category': 'strength',
      'page': 4,
    });

    expect(source.source, 'training-guide.pdf');
    expect(source.category, 'strength');
    expect(source.page, 4);
  });

  test('rejects malformed source metadata', () {
    expect(
      () => ChatSource.fromJson({'source': 42, 'page': 'four'}),
      throwsFormatException,
    );
  });
}
