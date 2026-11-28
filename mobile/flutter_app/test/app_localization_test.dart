import 'package:cutawan_mobile/l10n/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _localizationHarness(Locale locale, String source) {
  return MaterialApp(
    locale: locale,
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Builder(
      builder: (context) => Scaffold(
        body: Text(cutawanText(context, source)),
      ),
    ),
  );
}

void main() {
  testWidgets('Arabic UI copy is translated when English is selected', (tester) async {
    await tester.pumpWidget(
      _localizationHarness(const Locale('en'), 'الشركة والطراز'),
    );

    expect(find.text('Manufacturer and model'), findsOneWidget);
  });

  testWidgets('English UI labels are translated when Arabic is selected', (tester) async {
    await tester.pumpWidget(
      _localizationHarness(const Locale('ar'), 'Dashboard'),
    );

    expect(find.text('الرئيسية'), findsOneWidget);
  });

  testWidgets('dynamic Arabic captions remain complete in English', (tester) async {
    await tester.pumpWidget(
      _localizationHarness(
        const Locale('en'),
        'المجموعة 2 من 5 · 00:10–00:20',
      ),
    );

    expect(find.text('Group 2 of 5 · 00:10–00:20'), findsOneWidget);
  });
  testWidgets('Arabic locale reverses English navigation and dynamic labels', (tester) async {
    await tester.pumpWidget(
      _localizationHarness(const Locale('ar'), 'Dashboard'),
    );
    expect(find.text('الرئيسية'), findsOneWidget);

    await tester.pumpWidget(
      _localizationHarness(const Locale('ar'), 'Frame at 00:04'),
    );
    expect(find.text('إطار عند 00:04'), findsOneWidget);
  });

  testWidgets('dynamic pipeline summaries are translated as a complete sentence', (tester) async {
    await tester.pumpWidget(
      _localizationHarness(
        const Locale('en'),
        'اكتمل خط المعالجة: 2 ملف MP4 جديد، 1 نتيجة مستعادة، 3 مقطع مقترح.',
      ),
    );
    expect(
      find.text('Processing completed: 2 new MP4 files, 1 recovered results, and 3 suggested clips.'),
      findsOneWidget,
    );
  });
}
