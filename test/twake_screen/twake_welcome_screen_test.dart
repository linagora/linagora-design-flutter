import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';

Future<void> _pumpScreen(WidgetTester tester, ThemeData theme) =>
    tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const TwakeWelcomeScreen(
          description: 'Welcome',
          signInTitle: 'Sign in',
          useCompanyServerTitle: 'Company server',
          privacyPolicy: 'Privacy',
          descriptionPrivacyPolicy: 'By continuing',
        ),
      ),
    );

Color? _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

Color? _signInBackground(WidgetTester tester) {
  final container = tester.widget<Container>(
    find
        .ancestor(of: find.text('Sign in'), matching: find.byType(Container))
        .first,
  );
  return (container.decoration as ShapeDecoration).color;
}

void main() {
  const description = 'Безопасный мессенджер\nна основе протокола Matrix';
  const createTwakeId = 'Создать Twake ID';
  const signIn = 'Войти';
  const companyServer = 'Корпоративный сервер';
  const privacyPolicy = 'Политику конфиденциальности';
  const consent = 'Продолжая, вы принимаете';

  Future<List<String>> pumpWelcomeScreen(
    WidgetTester tester, {
    required Size size,
    required double textScale,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final taps = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: TwakeWelcomeScreen(
          logo: const SizedBox(width: 225, height: 147),
          description: description,
          createTwakeIdTitle: createTwakeId,
          signInTitle: signIn,
          useCompanyServerTitle: companyServer,
          descriptionPrivacyPolicy: consent,
          privacyPolicy: privacyPolicy,
          onCreateTwakeIdOnTap: () => taps.add(createTwakeId),
          onSignInOnTap: () => taps.add(signIn),
          onUseCompanyServerOnTap: () => taps.add(companyServer),
          onPrivacyPolicyOnTap: () => taps.add(privacyPolicy),
        ),
      ),
    );
    return taps;
  }

  for (final (name, size, textScale) in [
    ('small phone with large text', const Size(360, 640), 1.3),
    ('very small phone with huge text', const Size(320, 480), 2.0),
    ('regular phone', const Size(393, 852), 1.0),
  ]) {
    testWidgets('$name: buttons never cover the description', (tester) async {
      await pumpWelcomeScreen(tester, size: size, textScale: textScale);

      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.text(description)).bottom,
        lessThanOrEqualTo(tester.getRect(find.text(createTwakeId)).top),
      );
    });

    testWidgets('$name: every action receives its tap', (tester) async {
      final taps = await pumpWelcomeScreen(
        tester,
        size: size,
        textScale: textScale,
      );

      for (final label in [
        createTwakeId,
        signIn,
        companyServer,
        privacyPolicy,
      ]) {
        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
      }

      expect(taps, [createTwakeId, signIn, companyServer, privacyPolicy]);
    });
  }

  group('the privacy policy link is a real target (A20)', () {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('its own semantic node is a link or a button, 48 dp high at '
          '${scale * 100}%, apart from the sentence', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpWelcomeScreen(
          tester,
          size: const Size(393, 852),
          textScale: scale,
        );
        await tester.ensureVisible(find.text(privacyPolicy));
        await tester.pump();

        final node = tester.getSemantics(find.text(privacyPolicy));
        expect(node.label, privacyPolicy);
        expect(node.rect.height, greaterThanOrEqualTo(48));
        expect(
          node.getSemanticsData().flagsCollection.isLink ||
              node.getSemanticsData().flagsCollection.isButton,
          isTrue,
          reason: 'the privacy link must be announced as a link or a button',
        );
        semantics.dispose();
      });
    }

    testWidgets('tapping 22 dp under the text, inside the target, opens the '
        'policy once', (tester) async {
      final taps = await pumpWelcomeScreen(
        tester,
        size: const Size(393, 852),
        textScale: 1.0,
      );
      await tester.ensureVisible(find.text(privacyPolicy));
      await tester.pump();

      final link = tester.getRect(find.text(privacyPolicy));
      await tester.tapAt(link.center + const Offset(0, 22));
      await tester.pump();

      expect(taps, [privacyPolicy]);
    });

    testWidgets('tapping the sentence before the link does nothing', (
      tester,
    ) async {
      final taps = await pumpWelcomeScreen(
        tester,
        size: const Size(393, 852),
        textScale: 1.0,
      );
      await tester.ensureVisible(find.text(consent));
      await tester.pump();

      await tester.tap(find.text(consent));
      await tester.pump();

      expect(taps, isEmpty);
    });
  });

  for (final scale in [1.0, 1.5, 2.0]) {
    testWidgets('the company server target is 48 dp high at ${scale * 100}%', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpWelcomeScreen(
        tester,
        size: const Size(393, 852),
        textScale: scale,
      );
      await tester.ensureVisible(find.text(companyServer));
      await tester.pump();

      expect(
        tester.getSemantics(find.text(companyServer)).rect.height,
        greaterThanOrEqualTo(48),
      );
      semantics.dispose();
    });
  }

  testWidgets('keeps the light colours when the theme is light', (
    tester,
  ) async {
    await _pumpScreen(tester, ThemeData(brightness: Brightness.light));

    expect(_textColor(tester, 'Welcome'), Colors.black);
    expect(
      _textColor(tester, 'By continuing'),
      LinagoraSysColors.material().outlineVariantDark,
    );
    expect(_signInBackground(tester), LinagoraSysColors.material().surface);
    expect(_textColor(tester, 'Sign in'), LinagoraSysColors.material().primary);
  });

  testWidgets('paints the text and the sign-in button from the dark tokens', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      ThemeData(brightness: Brightness.dark, extensions: [TwakeUiColors.dark]),
    );

    expect(_textColor(tester, 'Welcome'), TwakeUiColors.dark.text.primary);
    expect(
      _textColor(tester, 'By continuing'),
      TwakeUiColors.dark.text.secondary,
    );
    expect(_signInBackground(tester), TwakeUiColors.dark.background.paper);
    expect(_textColor(tester, 'Sign in'), TwakeUiColors.dark.text.primary);
  });
}
