import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_storage_mocks/firebase_storage_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sampatti_bazar/features/properties/data/property_repository.dart';

Map<String, dynamic> _property(int i, {String owner = 'owner'}) => {
      'ownerId': owner,
      'title': 'Home $i',
      'description': '',
      'type': 'Sale',
      'propertyType': 'Apartment',
      'price': 1000000.0 + i,
      'location': 'Vijay Nagar',
      'city': 'Indore',
      'bedrooms': 2,
      'bathrooms': 2,
      'areaSqFt': 900.0,
      'imageUrls': <String>[],
      'amenities': <String>[],
      'createdAt': DateTime(2026, 1, 1).add(Duration(days: i)).toIso8601String(),
      'isVerified': false,
      'isZeroBrokerage': false,
    };

void main() {
  late FakeFirebaseFirestore firestore;
  late PropertyRepository repo;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    repo = PropertyRepository(firestore, MockFirebaseStorage());
    for (var i = 0; i < 40; i++) {
      await firestore.collection('properties').doc('p$i').set(_property(i));
    }
  });

  test('feed is limited and newest first', () async {
    final page = await repo.streamProperties(limit: 10).first;
    expect(page, hasLength(10));
    expect(page.first.id, 'p39');
    expect(page.last.id, 'p30');
  });

  test('streamProperty emits null for a missing listing', () async {
    expect((await repo.streamProperty('p3').first)!.title, 'Home 3');
    expect(await repo.streamProperty('missing').first, isNull);
  });

  test('saved properties load in chunks beyond the 30-id whereIn cap', () async {
    for (var i = 0; i < 35; i++) {
      await repo.toggleSaveProperty('buyer', 'p$i');
    }
    await repo.toggleSaveProperty('someoneElse', 'p39');

    final saved = await repo.streamSavedProperties('buyer').first;
    expect(saved, hasLength(35));
    expect(saved.map((p) => p.id), isNot(contains('p39')));
  });

  test('toggleSaveProperty removes an already saved listing', () async {
    await repo.toggleSaveProperty('buyer', 'p1');
    await repo.toggleSaveProperty('buyer', 'p1');
    expect(await repo.streamSavedProperties('buyer').first, isEmpty);
  });
}
