import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'cloud_envelope.dart';
import 'cloud_sync_client.dart';
import 'firebase_options.dart';

final cloudSyncClientProvider = Provider<CloudSyncClient>((ref) {
  if (!firebaseSyncReady) {
    return const UnavailableCloudSync();
  }
  return FirebaseCloudSync();
});

/// Firestore без своего офлайн-кэша: пока нет сети, правду хранит Hive.
class FirebaseCloudSync implements CloudSyncClient {
  bool _prepared = false;

  @override
  bool get isConfigured => true;

  @override
  Future<void> prepare() async {
    if (_prepared) {
      return;
    }
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: firebaseApiKey,
          appId: firebaseAppId,
          messagingSenderId: firebaseMessagingSenderId,
          projectId: firebaseProjectId,
        ),
      );
    }
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: false,
    );
    await GoogleSignIn.instance.initialize(
      serverClientId: firebaseGoogleWebClientId.isEmpty
          ? null
          : firebaseGoogleWebClientId,
    );
    _prepared = true;
  }

  @override
  Future<CloudAccount?> currentAccount() async {
    return _account(FirebaseAuth.instance.currentUser);
  }

  @override
  Future<CloudAccount> signInAnonymously() async {
    try {
      final credential = await FirebaseAuth.instance.signInAnonymously();
      final account = _account(credential.user);
      if (account == null) {
        throw const SyncException(SyncProblem.failed);
      }
      return account;
    } on FirebaseAuthException catch (error, stack) {
      throw _auth(error, stack);
    }
  }

  @override
  Future<CloudAccount> signInWithGoogle() async {
    final linked = await linkGoogle();
    return linked.account;
  }

  @override
  Future<GoogleLink> linkGoogle() async {
    final google = await _googleAccount();
    final token = google.authentication.idToken;
    if (token == null || token.isEmpty) {
      throw const SyncException(SyncProblem.failed);
    }
    final credential = GoogleAuthProvider.credential(idToken: token);
    final current = FirebaseAuth.instance.currentUser;
    try {
      if (current == null) {
        final signed = await FirebaseAuth.instance.signInWithCredential(
          credential,
        );
        final account = _account(signed.user);
        if (account == null) {
          throw const SyncException(SyncProblem.failed);
        }
        return GoogleLink(account: account, switched: true);
      }
      final linked = await current.linkWithCredential(credential);
      final account = _account(linked.user);
      if (account == null) {
        throw const SyncException(SyncProblem.failed);
      }
      return GoogleLink(account: account, switched: false);
    } on FirebaseAuthException catch (error, stack) {
      // Уже привязан к этому же входу — дом тот же.
      if (error.code == 'provider-already-linked') {
        final account = _account(current);
        if (account == null) {
          throw const SyncException(SyncProblem.failed);
        }
        return GoogleLink(account: account, switched: false);
      }
      // Google уже живёт на другом uid. Входим туда и дальше спрашиваем, какой дом оставить.
      if (error.code == 'credential-already-in-use' ||
          error.code == 'email-already-in-use') {
        try {
          final signed = await FirebaseAuth.instance.signInWithCredential(
            credential,
          );
          final account = _account(signed.user);
          if (account == null) {
            throw const SyncException(SyncProblem.failed);
          }
          return GoogleLink(account: account, switched: true);
        } on FirebaseAuthException catch (again, againStack) {
          throw _auth(again, againStack);
        }
      }
      throw _auth(error, stack);
    }
  }

  @override
  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    try {
      await GoogleSignIn.instance.signOut();
    } on Object {
      // Анонимный вход Google не открывал. Документ в облаке остаётся.
    }
  }

  @override
  Future<CloudEnvelope?> pull() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return null;
    }
    try {
      final doc = await FirebaseFirestore.instance
          .collection('homes')
          .doc(uid)
          .get();
      if (!doc.exists) {
        return null;
      }
      final data = doc.data();
      if (data == null) {
        return null;
      }
      return CloudEnvelope.fromDocument(Map<String, dynamic>.from(data));
    } on FirebaseException catch (error, stack) {
      throw _io(error, stack);
    }
  }

  @override
  Future<void> push(CloudEnvelope envelope) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw const SyncException(SyncProblem.failed);
    }
    try {
      await FirebaseFirestore.instance
          .collection('homes')
          .doc(uid)
          .set(envelope.toDocument());
    } on FirebaseException catch (error, stack) {
      throw _io(error, stack);
    }
  }

  Future<GoogleSignInAccount> _googleAccount() async {
    if (!GoogleSignIn.instance.supportsAuthenticate()) {
      throw const SyncException(SyncProblem.failed);
    }
    try {
      return await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled ||
          error.code == GoogleSignInExceptionCode.interrupted) {
        throw const SyncException(SyncProblem.cancelled);
      }
      developer.log(
        'Google-вход не завершился',
        name: 'home_flow.sync',
        error: error,
      );
      throw const SyncException(SyncProblem.failed);
    }
  }

  CloudAccount? _account(User? user) {
    if (user == null) {
      return null;
    }
    final email = user.email?.trim() ?? '';
    final name = user.displayName?.trim() ?? '';
    return CloudAccount(
      uid: user.uid,
      anonymous: user.isAnonymous,
      label: email.isNotEmpty ? email : name,
    );
  }

  SyncException _auth(FirebaseAuthException error, StackTrace stack) {
    developer.log(
      'Вход не завершился',
      name: 'home_flow.sync',
      error: error,
      stackTrace: stack,
    );
    return SyncException(_problem(error.code));
  }

  SyncException _io(FirebaseException error, StackTrace stack) {
    developer.log(
      'Облако недоступно',
      name: 'home_flow.sync',
      error: error,
      stackTrace: stack,
    );
    return SyncException(_problem(error.code));
  }

  SyncProblem _problem(String code) {
    switch (code) {
      case 'network-request-failed':
      case 'unavailable':
      case 'deadline-exceeded':
        return SyncProblem.offline;
      default:
        return SyncProblem.failed;
    }
  }
}
