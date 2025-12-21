/**
 * Import function triggers from their respective submodules:
 *
 * const {onCall} = require("firebase-functions/v2/https");
 * const {onDocumentWritten} = require("firebase-functions/v2/firestore");
 *
 * See a full list of supported triggers at https://firebase.google.com/docs/functions
 */

const {onRequest} = require("firebase-functions/v2/https");
const logger = require("firebase-functions/logger");

// Create and deploy your first functions
// https://firebase.google.com/docs/functions/get-started

// exports.helloWorld = onRequest((request, response) => {
//   logger.info("Hello logs!", {structuredData: true});
//   response.send("Hello from Firebase!");
// });

const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.onDeleteTransaksi = functions.firestore
  .document("Transaksi/{id}")
  .onDelete(async (snap) => {
    const transaksi = snap.data();
    const itemsSnap = await snap.ref.collection("Items").get();

    const batch = admin.firestore().batch();

    for (const doc of itemsSnap.docs) {
      const item = doc.data();

      const barangRef = admin.firestore()
        .collection("Barang")
        .doc(item.barangId);

         const delta =
        data.jenisTransaksi === "masuk"
          ? -item.jumlah   // rollback masuk
          : item.jumlah;   // rollback keluar

      // asumsi transaksi MASUK
      batch.update(barangRef, {
        stok: admin.firestore.FieldValue.increment(delta),
      });
    }

    await batch.commit();
  });

