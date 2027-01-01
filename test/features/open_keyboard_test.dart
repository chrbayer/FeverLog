import 'package:feverlog/features/common/open_keyboard.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<int Function()> start(WidgetTester tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: OpenKeyboard(
          focusNode: focus,
          child: TextField(focusNode: focus, autofocus: true),
        ),
      ),
    ));
    await tester.pump();
    tester.testTextInput.log.clear();
    return () => tester.testTextInput.log
        .where((call) => call.method == 'TextInput.show')
        .length;
  }

  testWidgets('asks again until the keyboard shows, then never', (
    tester,
  ) async {
    final shows = await start(tester);
    await tester.pump(const Duration(milliseconds: 600));
    expect(shows(), greaterThan(0));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump(const Duration(milliseconds: 300));
    final before = shows();
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pump(const Duration(seconds: 5));
    expect(shows(), before);
  });

  testWidgets('waits while the app is not in front', (tester) async {
    final shows = await start(tester);
    final binding = tester.binding;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump(const Duration(seconds: 10));
    expect(shows(), 0);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 1));
    expect(shows(), greaterThan(0));
  });
}
