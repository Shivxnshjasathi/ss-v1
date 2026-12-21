import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_storage_mocks/firebase_storage_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sampatti_bazar/features/auth/data/user_repository.dart';
import 'package:sampatti_bazar/features/auth/domain/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

UserModel _user({bool maskPhone = true}) => UserModel(
      uid: 'owner',
      phoneNumber: '+919999999999',
      email: 'owner@example.com',
      name: 'Owner',
      createdAt: DateTime(2026),
      maskPhone: maskPhone,
    );

void main() {
  late FakeFirebaseFirestore firestore;

  UserRepository repoAs(String? uid) =>
      UserRepository(firestore, MockFirebaseStorage(), currentUid: () => uid);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    firestore = FakeFirebaseFirestore();
  });

  test('masked phone is kept out of the public profile', () async {
    await repoAs('owner').saveUser(_user());

    final public = await firestore.collection('users').doc('owner').get();
    expect(public.data()!['phoneNumber'], '');
    expect(public.data()!['maskPhone'], isTrue);

    final private = await firestore.doc('users/owner/private/contact').get();
    expect(private.data()!['phoneNumber'], '+919999999999');
  });

  test('other users cannot call a masked owner', () async {
    await repoAs('owner').saveUser(_user());
    final seen = await repoAs('buyer').getUser('owner');
    expect(seen!.phoneNumber, '');
    expect(seen.callablePhone, isNull);
  });

  test('owner still sees their own masked number', () async {
    await repoAs('owner').saveUser(_user());
    final self = await repoAs('owner').getUser('owner');
    expect(self!.phoneNumber, '+919999999999');
  });

  test('unmasking publishes the number and removes the private copy', () async {
    await repoAs('owner').saveUser(_user());
    await repoAs('owner').saveUser(_user(maskPhone: false));

    final seen = await repoAs('buyer').getUser('owner');
    expect(seen!.callablePhone, '+919999999999');
    final private = await firestore.doc('users/owner/private/contact').get();
    expect(private.exists, isFalse);
  });

  test("viewing another profile does not overwrite the cached session", () async {
    await repoAs('owner').saveUser(_user());
    await firestore.collection('users').doc('buyer').set(
          UserModel(
            uid: 'buyer',
            phoneNumber: '',
            email: 'b@example.com',
            createdAt: DateTime(2026),
          ).toMap(),
        );
    final buyerRepo = repoAs('buyer');
    await buyerRepo.getUser('buyer');
    await buyerRepo.getUser('owner');
    expect((await buyerRepo.getCachedUser())!.uid, 'buyer');
  });

  test('toggling masking leaves other profile fields untouched', () async {
    final repo = repoAs('owner');
    await repo.saveUser(_user());
    await repo.updatePreApprovalStatus('owner', true, 5000000, 780);

    await repo.setMaskPhone('owner', '+919999999999', false);

    final seen = await repoAs('buyer').getUser('owner');
    expect(seen!.callablePhone, '+919999999999');
    expect(seen.isPreApproved, isTrue);
    expect(seen.cibilScore, 780);
  });

  test('profiles without the flag default to masked', () {
    final map = _user().toMap()..remove('maskPhone');
    expect(UserModel.fromMap(map).maskPhone, isTrue);
  });
}
