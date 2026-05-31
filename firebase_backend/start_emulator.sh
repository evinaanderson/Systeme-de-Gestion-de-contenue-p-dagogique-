#!/bin/bash
# ============================================================
# start_emulator.sh
# Lance l'émulateur Firebase avec persistance Firestore + Storage
# ============================================================
# Rendre exécutable : chmod +x start_emulator.sh
# Lancer            : ./start_emulator.sh
# ============================================================

FIREBASE_DATA="./firebase-data"
STORAGE_DATA="./storage-data"   # dossier de persistance Storage

echo ""
echo "🔥 SGCP — Démarrage émulateur Firebase"
echo "======================================="

# ── Vérifier si données existantes ──────────────────────────
if [ -d "$FIREBASE_DATA" ]; then
  echo "📦 Données Firestore trouvées → import depuis $FIREBASE_DATA"
  echo "📦 Données Storage  trouvées → import depuis $STORAGE_DATA"
  echo ""

  firebase emulators:start \
    --import="$FIREBASE_DATA" \
    --export-on-exit="$FIREBASE_DATA"

else
  echo "🆕 Premier lancement — démarrage à vide"
  echo ""
  echo "👉 Après démarrage, lance dans un autre terminal :"
  echo "   node seed_firestore.js      (données Firestore)"
  echo "   node upload_to_storage.js   (fichiers Storage)"
  echo ""

  firebase emulators:start \
    --export-on-exit="$FIREBASE_DATA"
fi
