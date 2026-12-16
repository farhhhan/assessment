import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:assesment/core/services/cloudinary_service.dart';
import 'package:assesment/core/utils/age_category.dart';
import 'package:assesment/core/utils/validators.dart';
import 'package:assesment/features/auth/bloc/auth_bloc.dart';
import 'package:assesment/features/auth/models/auth_user_model.dart';
import 'package:assesment/features/auth/repositories/auth_repository.dart';
import 'package:assesment/features/auth/views/login_screen.dart';
import 'package:assesment/features/users/bloc/users_bloc.dart';
import 'package:assesment/features/users/models/paginated_model.dart';
import 'package:assesment/features/users/models/user_model.dart';
import 'package:assesment/features/users/repositories/user_repository.dart';
import 'package:assesment/features/users/views/home_screen.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  AuthUserModel? getCurrentUser() => null;

  @override
  Future<AuthUserModel?> signInWithGoogle() async => null;

  @override
  Future<void> signOut() async {}
}

class _FakeUserRepository implements UserRepository {
  final List<UserModel> _seedUsers = [
    UserModel(
      id: '1',
      name: 'Martin Dokidis',
      age: 34,
      phoneNumber: '9876543210',
      createdAt: DateTime(2026, 1, 2),
    ),
    UserModel(
      id: '2',
      name: 'Sam Curren',
      age: 65,
      phoneNumber: '9123456789',
      createdAt: DateTime(2026, 1, 1),
    ),
  ];

  @override
  Future<PaginatedUsers> fetchUsers({
    DocumentSnapshot<Map<String, dynamic>>? startAfter,
    int limit = 10,
  }) async {
    return PaginatedUsers(
      users: _seedUsers,
      lastDocument: null,
      hasMore: false,
    );
  }

  @override
  Future<UserModel> addUser({
    required String name,
    required int age,
    required String phoneNumber,
    File? imageFile,
  }) async {
    return UserModel(
      id: '3',
      name: name,
      age: age,
      phoneNumber: phoneNumber,
      createdAt: DateTime.now(),
    );
  }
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

  group('CloudinaryService', () {
    test('generates deterministic SHA-1 signature', () {
      final signature = CloudinaryService.generateSignature(
        folder: 'totalx_users',
        timestamp: '1700000000',
        apiSecret: 'secret123',
      );
      expect(signature.length, 40);
      expect(
        signature,
        CloudinaryService.generateSignature(
          folder: 'totalx_users',
          timestamp: '1700000000',
          apiSecret: 'secret123',
        ),
      );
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

  group('HomeScreen features', () {
    Widget buildHome() {
      return MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AuthBloc(_FakeAuthRepository())),
          BlocProvider(create: (_) => UsersBloc(_FakeUserRepository())),
        ],
        child: const MaterialApp(home: HomeScreen()),
      );
    }

    testWidgets('displays users, searches by phone/name, sorts, and opens Add dialog',
        (tester) async {
      await tester.pumpWidget(buildHome());
      await tester.pumpAndSettle();

      expect(find.text('Nilambur'), findsOneWidget);
      expect(find.text('Martin Dokidis'), findsOneWidget);
      expect(find.text('Sam Curren'), findsOneWidget);

      // Search by phone number
      await tester.enterText(find.byType(TextField), '912345');
      await tester.pumpAndSettle();
      expect(find.text('Sam Curren'), findsOneWidget);
      expect(find.text('Martin Dokidis'), findsNothing);

      // Clear search
      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();
      expect(find.text('Martin Dokidis'), findsOneWidget);

      // Open Sort bottom sheet and filter Older (>= 60)
      await tester.tap(find.byIcon(Icons.filter_list));
      await tester.pumpAndSettle();
      expect(find.text('Sort'), findsOneWidget);
      await tester.tap(find.text(AgeCategory.older.label));
      await tester.pumpAndSettle();

      expect(find.text('Sam Curren'), findsOneWidget);
      expect(find.text('Martin Dokidis'), findsNothing);

      // Open Add A New User dialog
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text('Add A New User'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);

      // Tapping Save with empty fields & no image shows all validations
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Please select a profile picture'), findsOneWidget);
      expect(find.text('Please enter a name'), findsOneWidget);
      expect(find.text('Please enter age'), findsOneWidget);
      expect(find.text('Please enter phone number'), findsOneWidget);
    });
  });
}
