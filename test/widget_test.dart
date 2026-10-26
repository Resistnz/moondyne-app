import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moondyne_band/main.dart';

void main() {
  testWidgets('MoondyneBandApp loads without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MoondyneBandApp(),
      ),
    );
    expect(find.byType(MoondyneBandApp), findsOneWidget);
  });
}
