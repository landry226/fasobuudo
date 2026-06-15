/**
 * Cloud Functions Firebase — FASO BÛÛDO
 *
 * Déploiement :
 *   npm install -g firebase-tools
 *   firebase login
 *   cd firestore_functions && npm install
 *   firebase deploy --only functions
 */

const { onDocumentUpdated } = require('firebase-functions/v2/firestore');
const { initializeApp }     = require('firebase-admin/app');
const { getFirestore }      = require('firebase-admin/firestore');
const { getMessaging }      = require('firebase-admin/messaging');

initializeApp();

const db        = getFirestore();
const messaging = getMessaging();

// Libellés des statuts (doit correspondre à l'enum RequeteStatut dans Flutter)
const STATUT_LABELS = [
  'En attente',
  'En cours',
  'Approuvée',
  'Rejetée',
  'Audience programmée',
  'Clôturée',
];

/**
 * Se déclenche à chaque mise à jour d'une requête.
 * Si le statut change, envoie une notification push à l'avocat concerné.
 */
exports.notifierChangementStatut = onDocumentUpdated(
  'requetes/{requeteId}',
  async (event) => {
    const before = event.data.before.data();
    const after  = event.data.after.data();

    // Pas de changement de statut → on ne fait rien
    if (before.statut === after.statut) return null;

    const avocatId = after.avocatId;
    if (!avocatId) return null;

    // Récupérer le token FCM de l'avocat
    const userDoc = await db.collection('users').doc(avocatId).get();
    if (!userDoc.exists) return null;

    const fcmToken = userDoc.data().fcmToken;
    if (!fcmToken) return null;

    const nouveauStatut = STATUT_LABELS[after.statut] ?? 'Statut mis à jour';
    const titre         = after.titre ?? 'Requête';

    const message = {
      token: fcmToken,
      notification: {
        title: `Requête mise à jour : ${nouveauStatut}`,
        body: titre,
      },
      data: {
        requeteId: event.params.requeteId,
        statut:    String(after.statut),
        type:      'statut_change',
      },
      android: {
        notification: {
          channelId: 'requetes',
          priority:  'high',
        },
      },
      apns: {
        payload: {
          aps: { badge: 1 },
        },
      },
    };

    try {
      await messaging.send(message);
      console.log(`Notification envoyée à l'avocat ${avocatId} — statut: ${nouveauStatut}`);
    } catch (err) {
      console.error('Erreur envoi FCM:', err);
    }

    return null;
  }
);
