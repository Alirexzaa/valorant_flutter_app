import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:new_block/features/weapons/data/datasources/weapon_favorites_remote_data_source_impl.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockFirebaseUser extends Mock implements User {}

void main() {
  late MockFirebaseAuth mockFirebaseAuth;
  late MockFirebaseUser mockFirebaseUser;
  late FakeFirebaseFirestore fakeFirestore;
  late WeaponFavoritesRemoteDataSourceImpl dataSource;

  setUp(() {
    mockFirebaseAuth = MockFirebaseAuth();
    mockFirebaseUser = MockFirebaseUser();
    fakeFirestore = FakeFirebaseFirestore();

    when(() => mockFirebaseAuth.currentUser).thenReturn(null);

    dataSource = WeaponFavoritesRemoteDataSourceImpl(
      firestore: fakeFirestore,
      firebaseAuth: mockFirebaseAuth,
    );
  });

  group('WeaponFavoritesRemoteDataSourceImpl', () {
    test(
      'should throw when getting favorites without a logged-in user',
      () async {
        await expectLater(
          dataSource.getFavoriteIds(),
          throwsA(
            isA<Exception>().having(
              (error) => error.toString(),
              'message',
              'Exception: User is not logged in',
            ),
          ),
        );
      },
    );

    test(
      'should throw when toggling a favorite without a logged-in user',
      () async {
        await expectLater(
          dataSource.toggleFavorite('weapon-id', true),
          throwsA(
            isA<Exception>().having(
              (error) => error.toString(),
              'message',
              'Exception: User is not logged in',
            ),
          ),
        );
      },
    );

    test('should delete favorite using the logged-in user ID', () async {
      when(() => mockFirebaseAuth.currentUser).thenReturn(mockFirebaseUser);
      when(() => mockFirebaseUser.uid).thenReturn('test-user-id');

      final favoriteRef = fakeFirestore
          .collection('users')
          .doc('test-user-id')
          .collection('weapon_favorites')
          .doc('weapon-id');

      await favoriteRef.set({'addedAt': Timestamp.now()});

      await dataSource.toggleFavorite('weapon-id', false);

      final deletedFavorite = await favoriteRef.get();
      expect(deletedFavorite.exists, isFalse);
    });

    test('should add favorite using the logged-in user ID', () async {
      when(() => mockFirebaseAuth.currentUser).thenReturn(mockFirebaseUser);
      when(() => mockFirebaseUser.uid).thenReturn('test-user-id');

      await dataSource.toggleFavorite('weapon-id', true);

      final favoriteRef = fakeFirestore
          .collection('users')
          .doc('test-user-id')
          .collection('weapon_favorites')
          .doc('weapon-id');

      final addedFavorite = await favoriteRef.get();

      expect(addedFavorite.exists, isTrue);
      expect(addedFavorite.data(), contains('addedAt'));
    });
  });
}
