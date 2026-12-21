import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/user_model.dart';
import 'auth_repository.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(FirebaseFirestore.instance, FirebaseStorage.instance);
});

final currentUserDataProvider = FutureProvider<UserModel?>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return null;
  final repo = ref.watch(userRepositoryProvider);
  return repo.getUser(user.uid);
});

final userProfileProvider = FutureProvider.family<UserModel?, String>((ref, uid) async {
  if (uid.isEmpty) return null;
  final repo = ref.watch(userRepositoryProvider);
  return repo.getUser(uid);
});

class UserRepository {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  static const String _userCacheKey = 'cached_user_profile';

  UserRepository(
    this._firestore,
    this._storage, {
    String? Function()? currentUid,
  }) : _currentUid =
            currentUid ?? (() => FirebaseAuth.instance.currentUser?.uid);

  final String? Function() _currentUid;

  /// Owner-only document holding the phone number while it is masked.
  DocumentReference<Map<String, dynamic>> _privateContact(String uid) =>
      _firestore.collection('users').doc(uid).collection('private').doc('contact');

  Future<String> uploadProfileImage(File imageFile, String uid) async {
    debugPrint('📤 [UserRepository] Uploading profile image for UID: $uid');
    try {
      final ref = _storage.ref().child('users/$uid/profile_pic.jpg');
      final uploadTask = await ref.putFile(
        imageFile,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final url = await uploadTask.ref.getDownloadURL();
      debugPrint('✅ [UserRepository] Profile image uploaded: $url');
      return url;
    } catch (e, st) {
      debugPrint('❌ [UserRepository] Error uploading profile image: $e\n$st');
      rethrow;
    }
  }

  Future<void> saveUser(UserModel user) async {
    debugPrint('💾 [UserRepository] Saving user profile for UID: ${user.uid}');
    try {
      // Save to Firestore
      // Approval is admin-owned; the client never writes it.
      final publicData = user.toMap()..remove('providerApproved');
      final batch = _firestore.batch();
      if (user.maskPhone) {
        publicData['phoneNumber'] = '';
        batch.set(_privateContact(user.uid), {'phoneNumber': user.phoneNumber});
      } else {
        batch.delete(_privateContact(user.uid));
      }
      batch.set(
        _firestore.collection('users').doc(user.uid),
        publicData,
        SetOptions(merge: true),
      );
      await batch.commit();
      
      // Cache locally
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userCacheKey, jsonEncode(user.toMap()));
      
      debugPrint('✅ [UserRepository] User profile saved and cached successfully!');
    } catch (e, st) {
      debugPrint('❌ [UserRepository] Error saving user profile: $e\n$st');
      rethrow;
    }
  }

  /// Changes only the phone-privacy fields, leaving the rest of the profile
  /// as stored. [phoneNumber] is the owner's real number.
  Future<void> setMaskPhone(String uid, String phoneNumber, bool maskPhone) async {
    final batch = _firestore.batch();
    if (maskPhone) {
      batch.set(_privateContact(uid), {'phoneNumber': phoneNumber});
    } else {
      batch.delete(_privateContact(uid));
    }
    batch.set(
      _firestore.collection('users').doc(uid),
      {'maskPhone': maskPhone, 'phoneNumber': maskPhone ? '' : phoneNumber},
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  Future<UserModel?> getUser(String uid) async {
    debugPrint('🔍 [UserRepository] Fetching profile for UID: $uid');
    try {
      // Try local cache first if we want extreme speed, but generally we fetch once per session or on splash
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        var user = UserModel.fromMap(doc.data()!);
        final isSelf = uid == _currentUid();

        if (isSelf) {
          // The owner sees their own number even while it is masked.
          if (user.phoneNumber.isEmpty) {
            final contact = await _privateContact(uid).get();
            final phone = contact.data()?['phoneNumber'] as String?;
            if (phone != null && phone.isNotEmpty) {
              user = user.copyWith(phoneNumber: phone);
            }
          }
          // Only the signed-in user's own profile belongs in the cache.
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_userCacheKey, jsonEncode(user.toMap()));
        }
        
        debugPrint('✅ [UserRepository] Profile found and cached for UID: $uid');
        return user;
      }
      debugPrint('⚠️ [UserRepository] No profile found for UID: $uid');
      return null;
    } catch (e, st) {
      debugPrint('❌ [UserRepository] Error fetching user profile: $e\n$st');
      rethrow;
    }
  }

  /// Synchronously get the cached user profile if available
  Future<UserModel?> getCachedUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(_userCacheKey);
      if (cachedData != null) {
        return UserModel.fromMap(jsonDecode(cachedData));
      }
    } catch (e) {
      debugPrint('❌ [UserRepository] Error reading cached user: $e');
    }
    return null;
  }

  Future<void> updatePreApprovalStatus(String uid, bool isPreApproved, double amount, int cibil) async {
    debugPrint('🏦 [UserRepository] Updating pre-approval for UID: $uid');
    try {
      await _firestore.collection('users').doc(uid).update({
        'isPreApproved': isPreApproved,
        'preApprovalAmount': amount,
        'cibilScore': cibil,
      });

      // Clear local cache to force refresh
      await clearCache();
      debugPrint('✅ [UserRepository] Pre-approval updated successfully');
    } catch (e, st) {
      debugPrint('❌ [UserRepository] Error updating pre-approval: $e\n$st');
      rethrow;
    }
  }

  Future<void> updateUserRating(String uid, double newRating) async {
    debugPrint('⭐ [UserRepository] Updating rating for UID: $uid');
    try {
      final docRef = _firestore.collection('users').doc(uid);
      
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(docRef);
        if (!snapshot.exists) throw Exception("User doesn't exist");
        
        final currentCount = (snapshot.data()?['ratingCount'] as int?) ?? 0;
        final currentScore = (snapshot.data()?['trustScore'] as num?)?.toDouble() ?? 0.0;
        final currentDeals = (snapshot.data()?['totalDeals'] as int?) ?? 0;

        final newCount = currentCount + 1;
        final newScore = ((currentScore * currentCount) + newRating) / newCount;
        
        // Let's increment deals slightly per rating functionally to simulate activity
        final newDeals = currentDeals == 0 ? 1 : currentDeals;

        transaction.update(docRef, {
          'ratingCount': newCount,
          'trustScore': newScore,
          'totalDeals': newDeals,
        });
      });

      // Clear local cache
      await clearCache();
      debugPrint('✅ [UserRepository] Rating updated successfully');
    } catch (e, st) {
      debugPrint('❌ [UserRepository] Error updating rating: $e\n$st');
      rethrow;
    }
  }

  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userCacheKey);
  }

  Future<UserModel?> getUserByEmail(String email) async {
    debugPrint('🔍 [UserRepository] Searching for user by email: $email');
    try {
      final query = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        final user = UserModel.fromMap(query.docs.first.data());
        debugPrint('✅ [UserRepository] User found with email: $email');
        return user;
      }
      debugPrint('⚠️ [UserRepository] No user found with email: $email');
      return null;
    } catch (e, st) {
      debugPrint('❌ [UserRepository] Error searching for user by email: $e\n$st');
      return null;
    }
  }
}
