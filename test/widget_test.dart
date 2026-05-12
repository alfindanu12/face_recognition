import 'package:flutter_test/flutter_test.dart';

import 'package:face_recognition_app/main.dart';

void main() {
  testWidgets('Face recognition app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const FaceRecognitionApp());
    await tester.pumpAndSettle();

    expect(find.text('FACE ID'), findsOneWidget);
    expect(find.text('Register Face'), findsOneWidget);
  });
}
