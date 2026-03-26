import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class SecurityService {
  static const String _adminDirectoryCollection = 'admin_directory';

  static Future<bool> isCurrentUserAdmin({bool forceRefresh = false}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return false;
    }

    try {
      final tokenResult = await user.getIdTokenResult(forceRefresh);
      if (tokenResult.claims?['admin'] == true) {
        return true;
      }
    } catch (error) {
      debugPrint('Failed to read Firebase admin claim: $error');
    }

    if (!kDebugMode) {
      return false;
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final isLegacyAdmin = snapshot.data()?['role'] == 'admin';

      if (isLegacyAdmin) {
        debugPrint(
          'Using legacy Firestore admin role because the app is running in debug mode.',
        );
      }

      return isLegacyAdmin;
    } catch (error) {
      debugPrint('Failed to read legacy admin role: $error');
      return false;
    }
  }

  static Future<String?> resolveAdminUserId() async {
    try {
      final directorySnapshot = await FirebaseFirestore.instance
          .collection(_adminDirectoryCollection)
          .where('active', isEqualTo: true)
          .limit(1)
          .get();

      if (directorySnapshot.docs.isNotEmpty) {
        return directorySnapshot.docs.first.id;
      }
    } catch (error) {
      debugPrint('Failed to resolve admin from admin_directory: $error');
    }

    if (!kDebugMode) {
      return null;
    }

    try {
      final legacySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'admin')
          .limit(1)
          .get();

      if (legacySnapshot.docs.isNotEmpty) {
        debugPrint(
          'Using legacy users.role lookup because the app is running in debug mode.',
        );
        return legacySnapshot.docs.first.id;
      }
    } catch (error) {
      debugPrint('Failed to resolve legacy admin user: $error');
    }

    return null;
  }
}
