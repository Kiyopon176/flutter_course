import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/storage/secure_store.dart';
import 'package:reading_tracker/features/account/data/fake_auth_repository.dart';
import 'package:reading_tracker/features/account/state/auth_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAuthRepository repository;
  late AuthModel model;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    repository = FakeAuthRepository(SecureStore(), delay: Duration.zero);
    model = AuthModel(repository);
  });

  test('correct credentials sign in', () async {
    expect(await model.signIn('emilys', 'emilyspass'), isTrue);
    expect(model.isSignedIn, isTrue);
    expect(model.error, isNull);
  });

  test('NoConnection → error kept for the screen, still signed out', () async {
    repository.failWith = const NoConnectionException();
    expect(await model.signIn('emilys', 'emilyspass'), isFalse);
    expect(model.error, isA<NoConnectionException>());
    expect(model.isSignedIn, isFalse);
    expect(model.busy, isFalse);
  });

  test('a second tap while in flight sends no second request', () async {
    final slow = FakeAuthRepository(
      SecureStore(),
      delay: const Duration(milliseconds: 20),
    );
    final m = AuthModel(slow);
    final first = m.signIn('emilys', 'emilyspass');
    expect(m.busy, isTrue);
    expect(await m.signIn('emilys', 'emilyspass'), isFalse); // ignored
    expect(await first, isTrue);
  });

  test('sign out forgets the account', () async {
    await model.signIn('emilys', 'emilyspass');
    await model.signOut();
    expect(model.isSignedIn, isFalse);
    expect(await repository.restore(), isNull);
  });
}
