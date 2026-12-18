import 'package:flutter_test/flutter_test.dart';
import 'package:final_whistle_app/core/network/dio_helper.dart';
import 'package:final_whistle_app/main.dart';
import 'package:final_whistle_app/services/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('new users are sent to onboarding and the form validates',
      (WidgetTester tester) async {
    // Empty storage = first launch (onboarding not completed yet).
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorage.create();
    DioHelper.init();

    await tester.pumpWidget(MyApp(storage: storage));
    await tester.pumpAndSettle();

    // The route guard redirected to the onboarding screen.
    expect(find.text('Get started'), findsOneWidget);

    // Submitting an empty name shows the validation message.
    await tester.tap(find.text('Get started'));
    await tester.pump();
    expect(find.text('Please enter your name'), findsOneWidget);
  });
}
