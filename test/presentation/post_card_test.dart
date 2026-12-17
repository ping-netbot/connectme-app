import 'package:connectme_app/domain/entities/post.dart';
import 'package:connectme_app/presentation/widgets/post_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows the author, the text and a relative time', (
    WidgetTester tester,
  ) async {
    final Post post = Post(
      id: '1',
      authorId: 'uid-1',
      authorName: 'Amr Elsherif',
      content: 'First post in the community',
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PostCard(post: post)),
      ),
    );

    expect(find.text('Amr Elsherif'), findsOneWidget);
    expect(find.text('First post in the community'), findsOneWidget);
    expect(find.text('5 minutes ago'), findsOneWidget);
  });
}
