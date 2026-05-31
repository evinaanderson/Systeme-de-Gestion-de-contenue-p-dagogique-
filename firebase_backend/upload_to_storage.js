#!/usr/bin/env node
// ============================================================
// upload_to_storage.js
// Upload tous les fichiers locaux vers Firebase Storage émulateur
// et conserve la structure de dossiers
// ============================================================
// Prérequis :
//   npm install firebase-admin
//
// Lancer :
//   node upload_to_storage.js
//
// Structure exemple attendue :
//   ./fichiers_locaux/
//   ├── cours/
//   │   ├── INF301/
//   │   │   ├── intro_ml.pdf
//   │   │   └── tp1.pdf
//   │   └── INF302/
//   │       └── nlp_cours.pdf
//   ├── examens/
//   │   └── INF301/
//   │       └── sujet_cc.pdf
//   └── groupes/
//       └── tuto_git/
//           └── init_projet.mp4
// ============================================================

const admin  = require('firebase-admin');
const fs     = require('fs');
const path   = require('path');
const mime   = require('mime-types'); // npm install mime-types

// ── Pointer vers l'émulateur Storage ────────────────────────
process.env.FIREBASE_STORAGE_EMULATOR_HOST = 'localhost:9199';
process.env.FIRESTORE_EMULATOR_HOST        = 'localhost:8080';

admin.initializeApp({
  projectId : 'sgcp-a4c3c',           // ← ton project ID Firebase
  storageBucket: 'sgcp-a4c3c.firebasestorage.app', // ← ton bucket
});

const bucket = admin.storage().bucket();

// ============================================================
// CONFIGURATION
// ============================================================
const LOCAL_ROOT   = './fichiers_locaux'; // dossier local sur ton PC
const STORAGE_ROOT = '';                  // racine dans Storage (vide = racine)

// ============================================================
// FONCTIONS
// ============================================================

// Lister tous les fichiers récursivement
function getAllFiles(dirPath, arrayOfFiles = []) {
  if (!fs.existsSync(dirPath)) {
    console.error(`❌ Dossier introuvable : ${dirPath}`);
    process.exit(1);
  }

  const files = fs.readdirSync(dirPath);

  files.forEach((file) => {
    const fullPath = path.join(dirPath, file);
    if (fs.statSync(fullPath).isDirectory()) {
      getAllFiles(fullPath, arrayOfFiles);
    } else {
      arrayOfFiles.push(fullPath);
    }
  });

  return arrayOfFiles;
}

// Upload un fichier en conservant le chemin relatif
async function uploadFile(localPath) {
  // Chemin relatif depuis LOCAL_ROOT
  const relativePath = path.relative(LOCAL_ROOT, localPath);

  // Chemin dans Storage (utiliser / même sur Windows)
  const storagePath = STORAGE_ROOT
    ? `${STORAGE_ROOT}/${relativePath.replace(/\\/g, '/')}`
    : relativePath.replace(/\\/g, '/');

  const contentType = mime.lookup(localPath) || 'application/octet-stream';

  try {
    await bucket.upload(localPath, {
      destination : storagePath,
      metadata    : { contentType },
    });
    console.log(`  ✅ ${storagePath}`);
    return storagePath;
  } catch (err) {
    console.error(`  ❌ Erreur upload ${storagePath} :`, err.message);
    return null;
  }
}

// ============================================================
// MAIN
// ============================================================
async function main() {
  console.log('\n🚀 Début upload vers Firebase Storage émulateur...\n');
  console.log(`📂 Dossier local  : ${path.resolve(LOCAL_ROOT)}`);
  console.log(`☁️  Bucket Storage : ${bucket.name}\n`);

  const allFiles = getAllFiles(LOCAL_ROOT);

  if (allFiles.length === 0) {
    console.log('⚠️  Aucun fichier trouvé dans', LOCAL_ROOT);
    return;
  }

  console.log(`📄 ${allFiles.length} fichier(s) trouvé(s)\n`);

  let success = 0;
  let errors  = 0;

  for (const filePath of allFiles) {
    const result = await uploadFile(filePath);
    if (result) success++;
    else errors++;
  }

  console.log(`\n✅ Upload terminé : ${success} succès, ${errors} erreur(s)\n`);
}

main().catch((err) => {
  console.error('❌ Erreur fatale :', err);
  process.exit(1);
});
