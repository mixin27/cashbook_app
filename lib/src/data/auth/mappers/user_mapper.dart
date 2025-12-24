import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

extension FirebaseUserMapper on User {
  UserModel toUserModel({DateTime? createdAt, DateTime? lastSyncAt}) {
    final now = DateTime.now();

    return UserModel(
      id: uid, // Firebase UID (primary key)
      googleId:
          providerData
              .firstWhere(
                (p) => p.providerId == 'google.com',
                orElse: () => providerData.first,
              )
              .uid ??
          '',
      email: email ?? '',
      displayName: displayName ?? '',
      photoUrl: photoURL,
      createdAt: createdAt ?? now,
      updatedAt: now,
      lastSyncAt: lastSyncAt,
    );
  }
}
