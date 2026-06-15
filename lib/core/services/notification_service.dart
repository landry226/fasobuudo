import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'firestore_service.dart';

/// Handler de messages FCM reçus en arrière-plan.
/// Doit être une fonction top-level (pas une méthode de classe).
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('FCM message reçu en arrière-plan: ${message.messageId}');
}

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirestoreService _firestoreService;

  NotificationService(this._firestoreService);

  /// Initialise FCM : demande les permissions, enregistre le token
  /// et met à jour le profil Firestore de l'utilisateur.
  Future<void> initialize(String uid) async {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      final token = await _messaging.getToken();
      if (token != null) {
        await _firestoreService.updateFcmToken(uid, token);
      }

      _messaging.onTokenRefresh.listen((newToken) {
        _firestoreService.updateFcmToken(uid, newToken);
      });
    }

    // Écoute les notifications reçues quand l'application est au premier plan.
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint(
        'Notification reçue (premier plan): ${message.notification?.title}',
      );
    });
  }

  Future<String?> getToken() => _messaging.getToken();
}
