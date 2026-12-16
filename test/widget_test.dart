import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:assesment/core/utils/age_category.dart';
import 'package:assesment/core/utils/validators.dart';
import 'package:assesment/features/auth/bloc/auth_bloc.dart';
import 'package:assesment/features/auth/models/auth_user_model.dart';
import 'package:assesment/features/auth/repositories/auth_repository.dart';
import 'package:assesment/features/auth/views/login_screen.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  AuthUserModel? getCurrentUser() => null;

  @override
  Future<AuthUserModel?> signInWithGoogle() async => null;

  @override
  Future<void> signOut() async {}
}

void main() {
  group('AgeCategory', () {
    test('younger matches ages below 60 and older matches 60+', () {
      expect(AgeCategory.younger.matches(59), isTrue);
      expect(AgeCategory.younger.matches(60), isFalse);
      expect(AgeCategory.older.matches(60), isTrue);
      expect(AgeCategory.older.matches(59), isFalse);
      expect(AgeCategory.all.matches(25), isTrue);
    });
  });

  group('Validators', () {
    test('validates name, age, and phone number', () {
      expect(Validators.validateName(''), isNotNull);
      expect(Validators.validateName('Sam'), isNull);
      expect(Validators.validateAge('abc'), isNotNull);
      expect(Validators.validateAge('34'), isNull);
      expect(Validators.validatePhone('123'), isNotNull);
      expect(Validators.validatePhone('9876543210'), isNull);
    });
  });

  group('LoginScreen responsiveness', () {
    for (final testCase in [
      (name: 'small phone', size: const Size(320, 568), textScale: 1.0),
      (name: 'standard phone', size: const Size(390, 844), textScale: 1.0),
      (name: 'landscape phone', size: const Size(800, 360), textScale: 1.0),
      (name: 'tablet', size: const Size(800, 1280), textScale: 1.0),
      (name: 'large font scale', size: const Size(360, 640), textScale: 1.8),
    ]) {
      testWidgets('renders cleanly on ${testCase.name}', (tester) async {
        tester.view.physicalSize = testCase.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: testCase.size,
              textScaler: TextScaler.linear(testCase.textScale),
            ),
            child: MaterialApp(
              home: BlocProvider(
                create: (_) => AuthBloc(_FakeAuthRepository()),
                child: const LoginScreen(),
              ),
            ),
          ),
        );

        expect(find.text('Login or create an Account'), findsOneWidget);
        expect(find.text('Welcome'), findsOneWidget);
        expect(find.text('TOTAL-X'), findsOneWidget);
        expect(find.text('Continue With Google'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
