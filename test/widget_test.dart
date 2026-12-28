import 'package:flutter_test/flutter_test.dart';
import 'package:farmer/app/app.dart';

void main() {
  testWidgets('Shows Supabase configuration page when not configured',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const FarmAssistRoot(supabaseClient: null),
    );

    expect(find.text('Configure Supabase'), findsOneWidget);
    expect(find.textContaining('.env.example'), findsOneWidget);
    expect(find.text('Farmer setup'), findsOneWidget);
  });
}
