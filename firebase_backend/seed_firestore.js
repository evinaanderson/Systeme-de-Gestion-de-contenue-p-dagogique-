// ============================================================
// seed_firestore.js — SGCP v4 FIXED
// Fix : fichier autonome (pas de double admin.initializeApp)
//       + correction du champ 'annee' dans description (typo }})
// ============================================================

const admin = require("firebase-admin");

process.env.FIRESTORE_EMULATOR_HOST        = "localhost:8080";
process.env.FIREBASE_AUTH_EMULATOR_HOST    = "localhost:9099";
process.env.FIREBASE_STORAGE_EMULATOR_HOST = "localhost:9199";

// ✅ Une seule initialisation
if (!admin.apps.length) {
  admin.initializeApp({ projectId: "sgcp-a4c3c" });
}

const db     = admin.firestore();
const BUCKET = "sgcp-a4c3c.Documents.app";

async function set(collection, id, data) {
  await db.collection(collection).doc(id).set(data);
  console.log(`  ✅ ${collection}/${id}`);
}

async function setSub(parentPath, collection, id, data) {
  await db.doc(parentPath).collection(collection).doc(id).set(data);
  console.log(`  ✅ ${parentPath}/${collection}/${id}`);
}

function gs(...segments) {
  return `${BUCKET}/${segments.join("/")}`;
}

const UE_META = {
  TIC111: { nom: "Introduction à l'Algorithmique",                       sem: "SEMESTRE_1", niv: "NIVEAU_1" },
  TIC121: { nom: "Introduction aux Bases de Données",                    sem: "SEMESTRE_1", niv: "NIVEAU_1" },
  TIC131: { nom: "Programmation Structurée",                             sem: "SEMESTRE_1", niv: "NIVEAU_1" },
  TIC141: { nom: "Algèbre 1",                                            sem: "SEMESTRE_1", niv: "NIVEAU_1" },
  TIC161: { nom: "Formation Bilingue et Éthique",                        sem: "SEMESTRE_1", niv: "NIVEAU_1" },
  TIC171: { nom: "Probabilités et Statistiques",                         sem: "SEMESTRE_1", niv: "NIVEAU_1" },
  TIC112: { nom: "Sécurité des Systèmes d'Information",                  sem: "SEMESTRE_2", niv: "NIVEAU_1" },
  TIC122: { nom: "Introduction aux Réseaux Informatiques",               sem: "SEMESTRE_2", niv: "NIVEAU_1" },
  TIC132: { nom: "Introduction aux Systèmes d'Exploitation",             sem: "SEMESTRE_2", niv: "NIVEAU_1" },
  TIC142: { nom: "Analyse I",                                            sem: "SEMESTRE_2", niv: "NIVEAU_1" },
  TIC162: { nom: "Entrepreneuriat",                                      sem: "SEMESTRE_2", niv: "NIVEAU_1" },
  TIC172: { nom: "Statistique",                                          sem: "SEMESTRE_2", niv: "NIVEAU_1" },
  TIC213: { nom: "Programmation Orientée Objet",                         sem: "SEMESTRE_1", niv: "NIVEAU_2" },
  TIC223: { nom: "Architecture des Ordinateurs",                         sem: "SEMESTRE_1", niv: "NIVEAU_2" },
  TIC233: { nom: "Structures de Données Avancées et Implémentations",    sem: "SEMESTRE_1", niv: "NIVEAU_2" },
  TIC243: { nom: "Analyse II",                                           sem: "SEMESTRE_1", niv: "NIVEAU_2" },
  TIC263: { nom: "Droit du Travail",                                     sem: "SEMESTRE_1", niv: "NIVEAU_2" },
  TIC273: { nom: "Gestion de l'Entreprise",                              sem: "SEMESTRE_1", niv: "NIVEAU_2" },
  TIC214: { nom: "Analyse et Conception des Systèmes d'Information",     sem: "SEMESTRE_2", niv: "NIVEAU_2" },
  TIC224: { nom: "Développement Logiciel",                               sem: "SEMESTRE_2", niv: "NIVEAU_2" },
  TIC234: { nom: "Architecture des Logiciels",                           sem: "SEMESTRE_2", niv: "NIVEAU_2" },
  TIC244: { nom: "Génie Logiciel",                                       sem: "SEMESTRE_2", niv: "NIVEAU_2" },
  TIC264: { nom: "Projet Tutoré",                                        sem: "SEMESTRE_2", niv: "NIVEAU_2" },
  TIC274: { nom: "Stage",                                                sem: "SEMESTRE_2", niv: "NIVEAU_2", hasRS: true },
};

const ANNEES_L1 = ["2022_2023", "2023_2024", "2024_2025", "2025_2026"];
const ANNEES_L2 = ["2023_2024", "2024_2025", "2025_2026"];

const L1_CODES = ["TIC111","TIC121","TIC131","TIC141","TIC161","TIC171",
                  "TIC112","TIC122","TIC132","TIC142","TIC162","TIC172"];
const L2_CODES = ["TIC213","TIC223","TIC233","TIC243","TIC263","TIC273",
                  "TIC214","TIC224","TIC234","TIC244","TIC264","TIC274"];

const EXAM_TYPES = [
  { code: "CC",  label: "Contrôle Continu",          typeExamen: "controle_continue"        },
  { code: "SN",  label: "Session Normale",            typeExamen: "session_normale"           },
  { code: "SR",  label: "Session de Rattrapage",      typeExamen: "session_rattrapage"        },
  { code: "TP",  label: "Travaux Pratiques",          typeExamen: "travaux_pratique"          },
  { code: "TPE", label: "Travaux Pratiques Étudiant", typeExamen: "travaux_pratique_etudiant" },
];
const EXAM_RS = { code: "RS", label: "Rapport de Stage", typeExamen: "rapport_stage" };

function uePath(code) {
  const m = UE_META[code];
  return ["universite_Ebolowa", "FS", "DI", "TIC", "LICENCE", m.niv, m.sem, code];
}

function coursId(code, annee)     { return `${code}_${annee}_ens_001`; }
function examenId(code, annee, t) { return `${code}_${annee}_${t}_ens_001`; }

async function seed() {
  console.log("\n🚀 Seed Firestore SGCP v4 (fixed)...\n");

  // ── 1. UNIVERSITES
  console.log("📌 universites");
  await set("universites", "uni_maroua", {
    nom_universite: "Université de Maroua",
    description: "Université du Grand Nord Cameroun",
    code: "universite_Maroua", site_web: "", contact: "",
    campus_principal: "campus principale de Maroua",
  });
  await set("universites", "uni_ebolowa", {
    nom_universite: "Université d'Ebolowa",
    description: "Université créée le 5 janvier 2022, Metyipkwale, Ebolowa.",
    code: "universite_Ebolowa", date_creation: "2022-01-05",
    recteur: "Prof. Jean Bosco Etoa Etoa",
    campus_principal: "Metyipkwale, Ebolowa",
    site_web: "http://unv-ebolowa.cm",
    contact: "697 232 878 / 697 583 422 / 699 277 397",
    region: "Sud, Cameroun",
  });

  // ── 2. FACULTES
  console.log("\n📌 facultes");
  await set("facultes","fac_sciences_maroua",  { nom_faculte:"Faculté des Sciences", description:"Sciences exactes et appliquées", id_universite:"uni_maroua",  code:"FS" });
  await set("facultes","fac_sciences_ebolowa", { nom_faculte:"Faculté des Sciences", description:"Sciences exactes, appliquées et technologies", id_universite:"uni_ebolowa", code:"FS" });
  await set("facultes","fac_medecine_ebolowa", { nom_faculte:"Faculté de Médecine et des Sciences Pharmaceutiques", id_universite:"uni_ebolowa", code:"FMSP" });
  await set("facultes","fac_alsh_ebolowa",     { nom_faculte:"Faculté des Arts, Lettres et Sciences Humaines", id_universite:"uni_ebolowa", code:"FALSH" });
  await set("facultes","fac_fseg_ebolowa",     { nom_faculte:"Faculté des Sciences Économiques et de Gestion", id_universite:"uni_ebolowa", code:"FSEG" });
  await set("facultes","fac_fsjp_ebolowa",     { nom_faculte:"Faculté des Sciences Juridiques et Politiques",  id_universite:"uni_ebolowa", code:"FSJP" });
  await set("facultes","inst_isabee_ebolowa",  { nom_faculte:"ISABEE", id_universite:"uni_ebolowa", code:"ISABEE", type:"institut" });
  await set("facultes","ecole_enstmo_ebolowa", { nom_faculte:"ENSTMO", id_universite:"uni_ebolowa", code:"ENSTMO", type:"ecole"   });
  await set("facultes","ecole_enset_ebolowa",  { nom_faculte:"ENSET",  id_universite:"uni_ebolowa", code:"ENSET",  type:"ecole"   });
  await set("facultes","ecole_estlc_ebolowa",  { nom_faculte:"ESTLC",  id_universite:"uni_ebolowa", code:"ESTLC",  type:"ecole"   });

  // ── 3. DEPARTEMENTS
  console.log("\n📌 departements");
  await set("departements","dept_info_maroua",    { nom_departement:"Département Informatique",   description:"Informatique, systèmes et réseaux",       id_faculte:"fac_sciences_maroua",  id_enseignant:"ens_001", code:"DI" });
  await set("departements","dept_maths_maroua",   { nom_departement:"Département Mathématiques",  description:"Mathématiques et statistiques",           id_faculte:"fac_sciences_maroua",  id_enseignant:"ens_002", code:"DM" });
  await set("departements","dept_info_ebolowa",   { nom_departement:"Département Informatique",   description:"TIC, IA, Big Data",                       id_faculte:"fac_sciences_ebolowa", id_enseignant:"ens_001", code:"DI" });
  await set("departements","dept_maths_ebolowa",  { nom_departement:"Département Mathématiques",  description:"RO, Statistiques, Économétrie, GFA",      id_faculte:"fac_sciences_ebolowa", id_enseignant:"ens_002", code:"DM" });
  await set("departements","dept_chimie_ebolowa", { nom_departement:"Département de Chimie",      description:"Chimie industrielle et analytique",       id_faculte:"fac_sciences_ebolowa", id_enseignant:"ens_003", code:"DC" });
  await set("departements","dept_physique_ebolowa",{ nom_departement:"Département de Physique",   description:"Systèmes électriques, automatique",       id_faculte:"fac_sciences_ebolowa", id_enseignant:"ens_004", code:"DP" });
  await set("departements","dept_sde_ebolowa",    { nom_departement:"Département STE",            description:"Géologie minière, géotechnique",          id_faculte:"fac_sciences_ebolowa", id_enseignant:"ens_005", code:"DSTE" });
  await set("departements","dept_bio_ebolowa",    { nom_departement:"Département Sciences Bio",   description:"Sciences alimentaires, phytopathologie",  id_faculte:"fac_sciences_ebolowa", id_enseignant:"ens_006", code:"DSB" });
  await set("departements","dept_biomed_ebolowa", { nom_departement:"Département Sciences Bmed",  description:"Sciences biomédicales",                   id_faculte:"fac_sciences_ebolowa", id_enseignant:"ens_007", code:"DSBMS" });

  // ── 4. FILIERES
  console.log("\n📌 filieres");
  await set("filieres","fil_ia_maroua",      { nom_filiere:"Intelligence Artificielle", id_departement:"dept_info_maroua",  id_enseignant:"ens_001", code:"IA",  cycles_disponibles:["MASTER","DOCTORAT"] });
  await set("filieres","fil_tic_maroua",     { nom_filiere:"TIC",                       id_departement:"dept_info_maroua",  id_enseignant:"ens_001", code:"TIC", cycles_disponibles:["LICENCE"]           });
  await set("filieres","fil_tic_ebolowa",    { nom_filiere:"Technologies de l'Information et de la Communication", id_departement:"dept_info_ebolowa", id_enseignant:"ens_001", code:"TIC", cycles_disponibles:["LICENCE"] });
  await set("filieres","fil_ia_ebolowa",     { nom_filiere:"Intelligence Artificielle", id_departement:"dept_info_ebolowa", id_enseignant:"ens_001", code:"IA",  cycles_disponibles:["MASTER","DOCTORAT"] });
  await set("filieres","fil_bigdata_ebolowa",{ nom_filiere:"Big Data",                  id_departement:"dept_info_ebolowa", id_enseignant:"ens_001", code:"BD",  cycles_disponibles:["MASTER","DOCTORAT"] });
  await set("filieres","fil_stateco_ebolowa",{ nom_filiere:"Statistiques et Économétrie",id_departement:"dept_maths_ebolowa",id_enseignant:"ens_002",code:"SE",  cycles_disponibles:["MASTER","DOCTORAT"] });
  await set("filieres","fil_gfa_ebolowa",    { nom_filiere:"Gestion Financière et Actuariat",id_departement:"dept_maths_ebolowa",id_enseignant:"ens_002",code:"GFA",cycles_disponibles:["MASTER","DOCTORAT"] });

  // ── 5. CYCLES
  console.log("\n📌 cycles");
  await set("cycles","cyc_licence_ia_maroua",  { libelle:"Licence", id_filiere:"fil_ia_maroua",       code:"LICENCE"  });
  await set("cycles","cyc_master_ia_maroua",   { libelle:"Master",  id_filiere:"fil_ia_maroua",       code:"MASTER"   });
  await set("cycles","cyc_licence_tic_maroua", { libelle:"Licence", id_filiere:"fil_tic_maroua",      code:"LICENCE"  });
  await set("cycles","cyc_master_tic_maroua",  { libelle:"Master",  id_filiere:"fil_tic_maroua",      code:"MASTER"   });
  await set("cycles","cyc_licence_tic_ebolowa",{ libelle:"Licence", id_filiere:"fil_tic_ebolowa",     code:"LICENCE"  });
  await set("cycles","cyc_master_ia_ebolowa",  { libelle:"Master",  id_filiere:"fil_ia_ebolowa",      code:"MASTER"   });
  await set("cycles","cyc_doctorat_ia_ebolowa",{ libelle:"Doctorat",id_filiere:"fil_ia_ebolowa",      code:"DOCTORAT" });
  await set("cycles","cyc_master_bd_ebolowa",  { libelle:"Master",  id_filiere:"fil_bigdata_ebolowa", code:"MASTER"   });
  await set("cycles","cyc_doctorat_bd_ebolowa",{ libelle:"Doctorat",id_filiere:"fil_bigdata_ebolowa", code:"DOCTORAT" });

  // ── 6. NIVEAUX
  console.log("\n📌 niveaux");
  await set("niveaux","niv_m1_ia_maroua",  { libelle:"Niveau 1", id_cycle:"cyc_master_ia_maroua",    code:"NIVEAU_1" });
  await set("niveaux","niv_m2_ia_maroua",  { libelle:"Niveau 2", id_cycle:"cyc_master_ia_maroua",    code:"NIVEAU_2" });
  await set("niveaux","niv_l1_tic_ebolowa",{ libelle:"Niveau 1", id_cycle:"cyc_licence_tic_ebolowa",  code:"NIVEAU_1" });
  await set("niveaux","niv_l2_tic_ebolowa",{ libelle:"Niveau 2", id_cycle:"cyc_licence_tic_ebolowa",  code:"NIVEAU_2" });
  await set("niveaux","niv_l3_tic_ebolowa",{ libelle:"Niveau 3", id_cycle:"cyc_licence_tic_ebolowa",  code:"NIVEAU_3" });
  await set("niveaux","niv_m1_ia_ebolowa", { libelle:"Niveau 1", id_cycle:"cyc_master_ia_ebolowa",    code:"NIVEAU_1" });
  await set("niveaux","niv_m2_ia_ebolowa", { libelle:"Niveau 2", id_cycle:"cyc_master_ia_ebolowa",    code:"NIVEAU_2" });
  await set("niveaux","niv_m1_bd_ebolowa", { libelle:"Niveau 1", id_cycle:"cyc_master_bd_ebolowa",    code:"NIVEAU_1" });
  await set("niveaux","niv_m2_bd_ebolowa", { libelle:"Niveau 2", id_cycle:"cyc_master_bd_ebolowa",    code:"NIVEAU_2" });

  // ── 7. SEMESTRES
  console.log("\n📌 semestres");
  await set("semestres","sem_1_m1_ia_maroua",  { libelle:"Semestre 1", id_niveau:"niv_m1_ia_maroua",   code:"SEMESTRE_1" });
  await set("semestres","sem_2_m1_ia_maroua",  { libelle:"Semestre 2", id_niveau:"niv_m1_ia_maroua",   code:"SEMESTRE_2" });
  await set("semestres","sem_1_l1_tic_ebolowa",{ libelle:"Semestre 1", id_niveau:"niv_l1_tic_ebolowa",  code:"SEMESTRE_1" });
  await set("semestres","sem_2_l1_tic_ebolowa",{ libelle:"Semestre 2", id_niveau:"niv_l1_tic_ebolowa",  code:"SEMESTRE_2" });
  await set("semestres","sem_1_l2_tic_ebolowa",{ libelle:"Semestre 1", id_niveau:"niv_l2_tic_ebolowa",  code:"SEMESTRE_1" });
  await set("semestres","sem_2_l2_tic_ebolowa",{ libelle:"Semestre 2", id_niveau:"niv_l2_tic_ebolowa",  code:"SEMESTRE_2" });
  await set("semestres","sem_1_m1_ia_ebolowa", { libelle:"Semestre 1", id_niveau:"niv_m1_ia_ebolowa",   code:"SEMESTRE_1" });
  await set("semestres","sem_2_m1_ia_ebolowa", { libelle:"Semestre 2", id_niveau:"niv_m1_ia_ebolowa",   code:"SEMESTRE_2" });

  // ── 8. MODULES
  console.log("\n📌 modules");
  await set("modules","mod_fond",{ libelle:"Fondamentale",  nombre_credit:6 });
  await set("modules","mod_opt", { libelle:"Optionnel",      nombre_credit:3 });
  await set("modules","mod_comp",{ libelle:"Complémentaire", nombre_credit:3 });

  // ── 9. UES
  console.log("\n📌 ues");
  await set("ues","INF301",{
    code_ue:"INF301", nom_ue:"Apprentissage Automatique", semestre:"Semestre 1",
    description:"Introduction au Machine Learning.",
    onlineImagePath: gs("universite_Maroua","FS","DI","IA","MASTER","NIVEAU_1","SEMESTRE_1","INF301","defaultImage.png"),
    folderPathOnline:gs("universite_Maroua","FS","DI","IA","MASTER","NIVEAU_1","SEMESTRE_1","INF301"),
    id_module:"mod_fond", id_semestre:"sem_1_m1_ia_maroua",
  });

  const UE_DATA = {
    TIC111:{ nom_ue:"Introduction à l'Algorithmique",              description:"Variables, structures de contrôle, tableaux, fonctions.", id_module:"mod_fond", id_semestre:"sem_1_l1_tic_ebolowa" },
    TIC121:{ nom_ue:"Introduction aux Bases de Données",           description:"SGBD relationnels, MCD, algèbre relationnelle, SQL.",      id_module:"mod_fond", id_semestre:"sem_1_l1_tic_ebolowa" },
    TIC131:{ nom_ue:"Programmation Structurée",                    description:"Programmation en C : pointeurs, structures, fichiers.",     id_module:"mod_fond", id_semestre:"sem_1_l1_tic_ebolowa" },
    TIC141:{ nom_ue:"Algèbre 1",                                   description:"Algèbre linéaire : matrices, déterminants, espaces vect.", id_module:"mod_fond", id_semestre:"sem_1_l1_tic_ebolowa" },
    TIC161:{ nom_ue:"Formation Bilingue et Éthique",               description:"Anglais technique, français académique, éthique numérique.",id_module:"mod_comp", id_semestre:"sem_1_l1_tic_ebolowa" },
    TIC171:{ nom_ue:"Probabilités et Statistiques",                description:"Espaces proba, VA discrètes/continues, lois usuelles.",    id_module:"mod_comp", id_semestre:"sem_1_l1_tic_ebolowa" },
    TIC112:{ nom_ue:"Sécurité des Systèmes d'Information",         description:"CIA, cryptographie de base, menaces.",                    id_module:"mod_fond", id_semestre:"sem_2_l1_tic_ebolowa" },
    TIC122:{ nom_ue:"Introduction aux Réseaux Informatiques",      description:"OSI, TCP/IP, adressage IP, équipements.",                 id_module:"mod_fond", id_semestre:"sem_2_l1_tic_ebolowa" },
    TIC132:{ nom_ue:"Introduction aux Systèmes d'Exploitation",    description:"Processus, mémoire, FS, Linux, scripts shell.",           id_module:"mod_fond", id_semestre:"sem_2_l1_tic_ebolowa" },
    TIC142:{ nom_ue:"Analyse I",                                   description:"Suites, limites, dérivabilité, intégration de Riemann.",  id_module:"mod_fond", id_semestre:"sem_2_l1_tic_ebolowa" },
    TIC162:{ nom_ue:"Entrepreneuriat",                             description:"Culture entrepreneuriale, business plan, financement.",    id_module:"mod_comp", id_semestre:"sem_2_l1_tic_ebolowa" },
    TIC172:{ nom_ue:"Statistique",                                 description:"Statistique descriptive, régression linéaire.",           id_module:"mod_comp", id_semestre:"sem_2_l1_tic_ebolowa" },
    TIC213:{ nom_ue:"Programmation Orientée Objet",                description:"Classes, héritage, polymorphisme, patrons. Java/Python.", id_module:"mod_fond", id_semestre:"sem_1_l2_tic_ebolowa" },
    TIC223:{ nom_ue:"Architecture des Ordinateurs",               description:"Processeur, mémoire, bus, assembleur, pipeline.",          id_module:"mod_fond", id_semestre:"sem_1_l2_tic_ebolowa" },
    TIC233:{ nom_ue:"Structures de Données Avancées",             description:"Arbres AVL, tas, graphes, parcours. C/C++ ou Java.",       id_module:"mod_fond", id_semestre:"sem_1_l2_tic_ebolowa" },
    TIC243:{ nom_ue:"Analyse II",                                 description:"Fonctions plusieurs variables, EDO, séries Fourier.",      id_module:"mod_fond", id_semestre:"sem_1_l2_tic_ebolowa" },
    TIC263:{ nom_ue:"Droit du Travail",                           description:"Contrat de travail, droits, licenciement, protection.",    id_module:"mod_comp", id_semestre:"sem_1_l2_tic_ebolowa" },
    TIC273:{ nom_ue:"Gestion de l'Entreprise",                   description:"Fonctions entreprise, management de projet, SI.",           id_module:"mod_fond", id_semestre:"sem_1_l2_tic_ebolowa" },
    TIC214:{ nom_ue:"Analyse et Conception des Systèmes d'Information", description:"UML, Merise, modélisation SI.",                      id_module:"mod_fond", id_semestre:"sem_2_l2_tic_ebolowa" },
    TIC224:{ nom_ue:"Développement Logiciel",                           description:"Git, tests unitaires, intégration continue.",        id_module:"mod_fond", id_semestre:"sem_2_l2_tic_ebolowa" },
    TIC234:{ nom_ue:"Architecture des Logiciels",                       description:"MVC, microservices, SOA, API REST, SOLID.",          id_module:"mod_fond", id_semestre:"sem_2_l2_tic_ebolowa" },
    TIC244:{ nom_ue:"Génie Logiciel",                                   description:"Cycle de vie, spécification, Scrum, Kanban.",        id_module:"mod_fond", id_semestre:"sem_2_l2_tic_ebolowa" },
    TIC264:{ nom_ue:"Projet Tutoré",                                    description:"CDC, conception, développement, soutenance.",        id_module:"mod_comp", id_semestre:"sem_2_l2_tic_ebolowa" },
    TIC274:{ nom_ue:"Stage",                                            description:"Stage entreprise ≥ 4 semaines, rapport, soutenance.",id_module:"mod_comp", id_semestre:"sem_2_l2_tic_ebolowa" },
  };

  for (const [code, data] of Object.entries(UE_DATA)) {
    const seg = uePath(code);
    await set("ues", code, {
      code_ue: code,
      nom_ue:  data.nom_ue,
      semestre: seg[6] === "SEMESTRE_1" ? "Semestre 1" : "Semestre 2",
      description: data.description,
      onlineImagePath:  gs(...seg, "defaultImage.png"),
      folderPathOnline: gs(...seg),
      id_module:   data.id_module,
      id_semestre: data.id_semestre,
    });
  }

  // ── 10. USERS
  console.log("\n📌 users");
  await set("users","user_ens001",{ nom:"Amadou",  prenom:"Ibrahim",  email:"amadou.ibrahim@univ-maroua.cm",  password:"hashed_password_here", device_id:"", onlinePhoto:"", role:"ENSEIGNANT" });
  await set("users","user_etu001",{ nom:"Moussa",  prenom:"Hamidou",  email:"moussa.hamidou@etudiant.cm",     password:"hashed_password_here", device_id:"", onlinePhoto:"", role:"ETUDIANT"   });

  // ── 11. ENSEIGNANTS
  console.log("\n📌 enseignants");
  await set("enseignants","ens_001",{ matricule:"ENS2025001", numero_tel:"+237600000001", specialiter:"Informatique et Réseaux",       status:1, id_user:"user_ens001" });
  await set("enseignants","ens_002",{ matricule:"ENS2025002", numero_tel:"+237600000002", specialiter:"Mathématiques et Statistiques", status:1, id_user:"user_ens001" });

  // ── 12. ETUDIANTS
  console.log("\n📌 etudiants");
  await set("etudiants","etu_001",{
    matricule:"ETU2025001", id_user:"user_etu001",
    parcours:{
      id_universite:"uni_ebolowa", id_faculte:"fac_sciences_ebolowa",
      id_departement:"dept_info_ebolowa", id_filiere:"fil_tic_ebolowa",
      id_cycle:"cyc_licence_tic_ebolowa", id_niveau:"niv_l2_tic_ebolowa",
      code_uni:"universite_Ebolowa", code_fac:"FS", code_dept:"DI",
      code_fil:"TIC", code_cycle:"LICENCE", code_niveau:"NIVEAU_2",
      storageFolderRoot:"universite_Ebolowa/FS/DI/TIC/LICENCE/NIVEAU_2",
    },
    annee:"2025",
  });

  // ── 13. ENREGISTREMENTS
  console.log("\n📌 enregistrements");
  await set("enregistrements","enreg_001",{ id_etudiant:"etu_001", id_niveau:"niv_l2_tic_ebolowa", annee:"2025" });

  // ── 14. COURS
  console.log("\n📌 cours (génération automatique)");

  const cMa = "INF301_2025_2026_ens_001";
  await set("cours", cMa, {
    id: cMa, code_ue:"INF301", id_enseignant:"ens_001",
    description:"Cours de Machine Learning — Master 1 IA, Maroua",
    annee:"2025_2026", status:"non certifier", etat:"en cour",
    onlineImagePath:  gs("universite_Maroua","FS","DI","IA","MASTER","NIVEAU_1","SEMESTRE_1","INF301","COURS","2025_2026","cover.jpg"),
    folderPath:       "universite_Maroua/FS/DI/IA/MASTER/NIVEAU_1/SEMESTRE_1/INF301/COURS/2025_2026",
    folderPathOnline: gs("universite_Maroua","FS","DI","IA","MASTER","NIVEAU_1","SEMESTRE_1","INF301","COURS","2025_2026"),
    date: admin.firestore.Timestamp.now(),
  });

  async function seedCours(codes, annees) {
    for (const code of codes) {
      const seg = uePath(code);
      const m   = UE_META[code];
      for (const annee of annees) {
        const id = coursId(code, annee);
        await set("cours", id, {
          id, code_ue: code, id_enseignant:"ens_001",
          // ✅ Fix : plus de }} parasite dans la description
          description: `Cours de ${m.nom} — ${seg[5]} TIC, Ebolowa (${annee.replace("_","/")})`,
          annee, status:"non certifier", etat:"en cour",
          onlineImagePath:  gs(...seg, "COURS", annee, "defaultImage.png"),
          folderPath:       [...seg, "COURS", annee].join("/"),
          folderPathOnline: gs(...seg, "COURS", annee),
          date: admin.firestore.Timestamp.now(),
        });

        await setSub(`cours/${id}`, "chapitres", "chap_001", {
          titre:`Chapitre 1 — Introduction à ${m.nom}`,
          id_cours: id, ordre: 1,
        });
        await setSub(`cours/${id}/chapitres/chap_001`, "fichiers", "fich_001", {
          id:"fich_001",
          titre:`${code}_chap1_${annee}.pdf`,
          session: annee.replace("_","/"),
          path:       [...seg, "COURS", annee, "chap_001", `${code}_chap1.pdf`].join("/"),
          pathOnline: gs(...seg, "COURS", annee, "chap_001", `${code}_chap1.pdf`),
          description:`Support cours chapitre 1 — ${m.nom}`,
          status:1, id_enseignant:"ens_001",
        });
      }
    }
  }

  await seedCours(L1_CODES, ANNEES_L1);
  await seedCours(L2_CODES, ANNEES_L2);

  // ── 15. EXAMENS
  console.log("\n📌 examens (génération automatique)");

  async function seedExamens(codes, annees) {
    for (const code of codes) {
      const seg = uePath(code);
      const m   = UE_META[code];
      for (const annee of annees) {
        const allTypes = [...EXAM_TYPES];
        if (m.hasRS) allTypes.push(EXAM_RS);

        for (const t of allTypes) {
          const id = examenId(code, annee, t.code);
          await set("examens", id, {
            id,
            // ✅ Fix : plus de }} parasite dans le titre
            titre:       `${t.label} — ${m.nom} (${annee.replace("_","/")})`,
            code_ue:     code,
            id_enseignant:"ens_001",
            annee,
            type_examen: t.typeExamen,
            description: `${t.label} de l'UE ${code} — ${m.nom}`,
            folderPath:       [...seg, t.code, annee].join("/"),
            folderPathOnline: gs(...seg, t.code, annee),
          });

          await setSub(`examens/${id}`, "fichiers_examens", "fich_001", {
            id:          "fich_001",
            titre:       `${t.code}_${code}_${annee}.pdf`,
            status:      1,
            type_fichier:"documents",
            annee,
            path:       [...seg, t.code, annee, `sujet_${t.code.toLowerCase()}.pdf`].join("/"),
            pathOnline: gs(...seg, t.code, annee, `sujet_${t.code.toLowerCase()}.pdf`),
          });
        }
      }
    }
  }

  await seedExamens(L1_CODES, ANNEES_L1);
  await seedExamens(L2_CODES, ANNEES_L2);

  // ── 16. FORUMS
  console.log("\n📌 forums");
  const fCours = coursId("TIC214","2025_2026");
  await set("forums","forum_tic214_001",{
    titre:"Questions TIC214 — ACSI 2025/2026",
    description:"Forum UML et Merise", id_cours: fCours,
    id_user:"user_etu001", created_at: admin.firestore.Timestamp.now(), status:"ouvert",
  });
  await setSub("forums/forum_tic214_001","messages","msg_001",{
    id:"msg_001", contenu:"Comment différencier un diagramme de classes UML d'un MCD Merise ?",
    id_user:"user_etu001", id_parent: null, created_at: admin.firestore.Timestamp.now(), likes:0,
  });
  await setSub("forums/forum_tic214_001","messages","msg_002",{
    id:"msg_002", contenu:"Le MCD Merise est orienté données tandis que le diagramme UML intègre méthodes et attributs.",
    id_user:"user_ens001", id_parent:"msg_001", created_at: admin.firestore.Timestamp.now(), likes:3,
  });

  const nbCours   = (L1_CODES.length * ANNEES_L1.length) + (L2_CODES.length * ANNEES_L2.length) + 1;
  const nbExamens = (L1_CODES.length * ANNEES_L1.length * EXAM_TYPES.length)
                  + (L2_CODES.length * ANNEES_L2.length * EXAM_TYPES.length)
                  + ANNEES_L2.length;
  console.log(`\n✅ Seed v4 FIXED complet !`);
  console.log(`   → ${nbCours} cours générés`);
  console.log(`   → ${nbExamens} examens générés`);
}

seed().catch((err) => {
  console.error("❌ Erreur seed :", err);
  process.exit(1);
});


























// // ============================================================
// // seed_firestore.js — SGCP v4
// // Nouveautés :
// //   - Génération automatique COURS + CC + SN + SR + TP + TPE + RS
// //     pour chaque UE de TIC L1 (4 années) et L2 (3 années)
// //   - ID cours   : {code_ue}_{annee}_ens_001
// //   - ID examen  : {code_ue}_{annee}_{TYPE}_ens_001
// //   - Chemins folderPathOnline cohérents avec le type
// //   - RS uniquement pour TIC274 (Stage)
// // ============================================================

// const admin = require("firebase-admin");

// process.env.FIRESTORE_EMULATOR_HOST        = "localhost:8080";
// process.env.FIREBASE_AUTH_EMULATOR_HOST    = "localhost:9099";
// process.env.FIREBASE_STORAGE_EMULATOR_HOST = "localhost:9199";

// admin.initializeApp({ projectId: "sgcp-a4c3c" });

// const db     = admin.firestore();
// const BUCKET = "sgcp-a4c3c.Documents.app";

// // ── Helpers ──────────────────────────────────────────────────
// async function set(collection, id, data) {
//   await db.collection(collection).doc(id).set(data);
//   console.log(`  ✅ ${collection}/${id}`);
// }

// async function setSub(parentPath, collection, id, data) {
//   await db.doc(parentPath).collection(collection).doc(id).set(data);
//   console.log(`  ✅ ${parentPath}/${collection}/${id}`);
// }

// function gs(...segments) {
//   return `${BUCKET}/${segments.join("/")}`;
// }

// // ── Métadonnées des UEs (semestre + niveau + descriptions) ───
// const UE_META = {
//   // L1 S1
//   TIC111: { nom: "Introduction à l'Algorithmique",                       sem: "SEMESTRE_1", niv: "NIVEAU_1" },
//   TIC121: { nom: "Introduction aux Bases de Données",                    sem: "SEMESTRE_1", niv: "NIVEAU_1" },
//   TIC131: { nom: "Programmation Structurée",                             sem: "SEMESTRE_1", niv: "NIVEAU_1" },
//   TIC141: { nom: "Algèbre 1",                                            sem: "SEMESTRE_1", niv: "NIVEAU_1" },
//   TIC161: { nom: "Formation Bilingue et Éthique",                        sem: "SEMESTRE_1", niv: "NIVEAU_1" },
//   TIC171: { nom: "Probabilités et Statistiques",                         sem: "SEMESTRE_1", niv: "NIVEAU_1" },
//   // L1 S2
//   TIC112: { nom: "Sécurité des Systèmes d'Information",                  sem: "SEMESTRE_2", niv: "NIVEAU_1" },
//   TIC122: { nom: "Introduction aux Réseaux Informatiques",               sem: "SEMESTRE_2", niv: "NIVEAU_1" },
//   TIC132: { nom: "Introduction aux Systèmes d'Exploitation",             sem: "SEMESTRE_2", niv: "NIVEAU_1" },
//   TIC142: { nom: "Analyse I",                                            sem: "SEMESTRE_2", niv: "NIVEAU_1" },
//   TIC162: { nom: "Entrepreneuriat",                                      sem: "SEMESTRE_2", niv: "NIVEAU_1" },
//   TIC172: { nom: "Statistique",                                          sem: "SEMESTRE_2", niv: "NIVEAU_1" },
//   // L2 S1
//   TIC213: { nom: "Programmation Orientée Objet",                         sem: "SEMESTRE_1", niv: "NIVEAU_2" },
//   TIC223: { nom: "Architecture des Ordinateurs",                         sem: "SEMESTRE_1", niv: "NIVEAU_2" },
//   TIC233: { nom: "Structures de Données Avancées et Implémentations",    sem: "SEMESTRE_1", niv: "NIVEAU_2" },
//   TIC243: { nom: "Analyse II",                                           sem: "SEMESTRE_1", niv: "NIVEAU_2" },
//   TIC263: { nom: "Droit du Travail",                                     sem: "SEMESTRE_1", niv: "NIVEAU_2" },
//   TIC273: { nom: "Gestion de l'Entreprise",                              sem: "SEMESTRE_1", niv: "NIVEAU_2" },
//   // L2 S2
//   TIC214: { nom: "Analyse et Conception des Systèmes d'Information",     sem: "SEMESTRE_2", niv: "NIVEAU_2" },
//   TIC224: { nom: "Développement Logiciel",                               sem: "SEMESTRE_2", niv: "NIVEAU_2" },
//   TIC234: { nom: "Architecture des Logiciels",                           sem: "SEMESTRE_2", niv: "NIVEAU_2" },
//   TIC244: { nom: "Génie Logiciel",                                       sem: "SEMESTRE_2", niv: "NIVEAU_2" },
//   TIC264: { nom: "Projet Tutoré",                                        sem: "SEMESTRE_2", niv: "NIVEAU_2" },
//   TIC274: { nom: "Stage",                                                sem: "SEMESTRE_2", niv: "NIVEAU_2", hasRS: true },
// };

// // ── Années académiques par niveau ────────────────────────────
// const ANNEES_L1 = ["2022_2023", "2023_2024", "2024_2025", "2025_2026"]; // 4 ans
// const ANNEES_L2 = ["2023_2024", "2024_2025", "2025_2026"];               // 3 ans

// const L1_CODES = ["TIC111","TIC121","TIC131","TIC141","TIC161","TIC171",
//                   "TIC112","TIC122","TIC132","TIC142","TIC162","TIC172"];
// const L2_CODES = ["TIC213","TIC223","TIC233","TIC243","TIC263","TIC273",
//                   "TIC214","TIC224","TIC234","TIC244","TIC264","TIC274"];

// // ── Types d'examens ──────────────────────────────────────────
// const EXAM_TYPES = [
//   { code: "CC",  label: "Contrôle Continu",          typeExamen: "controle_continue"        },
//   { code: "SN",  label: "Session Normale",            typeExamen: "session_normale"           },
//   { code: "SR",  label: "Session de Rattrapage",      typeExamen: "session_rattrapage"        },
//   { code: "TP",  label: "Travaux Pratiques",          typeExamen: "travaux_pratique"          },
//   { code: "TPE", label: "Travaux Pratiques Étudiant", typeExamen: "travaux_pratique_etudiant" },
// ];
// const EXAM_RS = { code: "RS", label: "Rapport de Stage", typeExamen: "rapport_stage" };

// // ── Générateur de chemin UE ───────────────────────────────────
// function uePath(code) {
//   const m = UE_META[code];
//   return ["universite_Ebolowa", "FS", "DI", "TIC", "LICENCE", m.niv, m.sem, code];
// }

// // ── Générateur d'id cours/examen ─────────────────────────────
// function coursId(code, annee)      { return `${code}_${annee}_ens_001`; }
// function examenId(code, annee, t)  { return `${code}_${annee}_${t}_ens_001`; }

// // ── MAIN ─────────────────────────────────────────────────────
// async function seed() {
//   console.log("\n🚀 Seed Firestore SGCP v4...\n");

//   // ════════════════════════════════════════════════════════════
//   // 1 → 13 : Structure inchangée (université → enregistrements)
//   // ════════════════════════════════════════════════════════════

//   // ── 1. UNIVERSITES ───────────────────────────────────────
//   console.log("📌 universites");
//   await set("universites", "uni_maroua", {
//     nom_universite: "Université de Maroua",
//     description: "Université du Grand Nord Cameroun",
//     code: "universite_Maroua", site_web: "", contact: "",
//     campus_principal: "campus principale de Maroua",
//   });
//   await set("universites", "uni_ebolowa", {
//     nom_universite: "Université d'Ebolowa",
//     description: "Université créée le 5 janvier 2022, Metyipkwale, Ebolowa.",
//     code: "universite_Ebolowa", date_creation: "2022-01-05",
//     recteur: "Prof. Jean Bosco Etoa Etoa",
//     campus_principal: "Metyipkwale, Ebolowa",
//     site_web: "http://unv-ebolowa.cm",
//     contact: "697 232 878 / 697 583 422 / 699 277 397",
//     region: "Sud, Cameroun",
//   });

//   // ── 2. FACULTES ──────────────────────────────────────────
//   console.log("\n📌 facultes");
//   await set("facultes","fac_sciences_maroua",  { nom_faculte:"Faculté des Sciences", description:"Sciences exactes et appliquées", id_universite:"uni_maroua",  code:"FS" });
//   await set("facultes","fac_sciences_ebolowa", { nom_faculte:"Faculté des Sciences", description:"Sciences exactes, appliquées et technologies", id_universite:"uni_ebolowa", code:"FS" });
//   await set("facultes","fac_medecine_ebolowa", { nom_faculte:"Faculté de Médecine et des Sciences Pharmaceutiques", id_universite:"uni_ebolowa", code:"FMSP" });
//   await set("facultes","fac_alsh_ebolowa",     { nom_faculte:"Faculté des Arts, Lettres et Sciences Humaines", id_universite:"uni_ebolowa", code:"FALSH" });
//   await set("facultes","fac_fseg_ebolowa",     { nom_faculte:"Faculté des Sciences Économiques et de Gestion", id_universite:"uni_ebolowa", code:"FSEG" });
//   await set("facultes","fac_fsjp_ebolowa",     { nom_faculte:"Faculté des Sciences Juridiques et Politiques",  id_universite:"uni_ebolowa", code:"FSJP" });
//   await set("facultes","inst_isabee_ebolowa",  { nom_faculte:"ISABEE", id_universite:"uni_ebolowa", code:"ISABEE", type:"institut" });
//   await set("facultes","ecole_enstmo_ebolowa", { nom_faculte:"ENSTMO", id_universite:"uni_ebolowa", code:"ENSTMO", type:"ecole"   });
//   await set("facultes","ecole_enset_ebolowa",  { nom_faculte:"ENSET",  id_universite:"uni_ebolowa", code:"ENSET",  type:"ecole"   });
//   await set("facultes","ecole_estlc_ebolowa",  { nom_faculte:"ESTLC",  id_universite:"uni_ebolowa", code:"ESTLC",  type:"ecole"   });

//   // ── 3. DEPARTEMENTS ──────────────────────────────────────
//   console.log("\n📌 departements");
//   await set("departements","dept_info_maroua",   { nom_departement:"Département Informatique",   description:"Informatique, systèmes et réseaux",       id_faculte:"fac_sciences_maroua",  id_enseignant:"ens_001", code:"DI" });
//   await set("departements","dept_maths_maroua",  { nom_departement:"Département Mathématiques",  description:"Mathématiques et statistiques",           id_faculte:"fac_sciences_maroua",  id_enseignant:"ens_002", code:"DM" });
//   await set("departements","dept_info_ebolowa",  { nom_departement:"Département Informatique",   description:"TIC, IA, Big Data",                       id_faculte:"fac_sciences_ebolowa", id_enseignant:"ens_001", code:"DI" });
//   await set("departements","dept_maths_ebolowa", { nom_departement:"Département Mathématiques",  description:"RO, Statistiques, Économétrie, GFA",      id_faculte:"fac_sciences_ebolowa", id_enseignant:"ens_002", code:"DM" });
//   await set("departements","dept_chimie_ebolowa",{ nom_departement:"Département de Chimie",      description:"Chimie industrielle et analytique",       id_faculte:"fac_sciences_ebolowa", id_enseignant:"ens_003", code:"DC" });
//   await set("departements","dept_physique_ebolowa",{ nom_departement:"Département de Physique",  description:"Systèmes électriques, automatique",       id_faculte:"fac_sciences_ebolowa", id_enseignant:"ens_004", code:"DP" });
//   await set("departements","dept_sde_ebolowa",   { nom_departement:"Département STE",            description:"Géologie minière, géotechnique",          id_faculte:"fac_sciences_ebolowa", id_enseignant:"ens_005", code:"DSTE" });
//   await set("departements","dept_bio_ebolowa",   { nom_departement:"Département Sciences Bio",   description:"Sciences alimentaires, phytopathologie",  id_faculte:"fac_sciences_ebolowa", id_enseignant:"ens_006", code:"DSB" });
//   await set("departements","dept_biomed_ebolowa",{ nom_departement:"Département Sciences Bmed",  description:"Sciences biomédicales",                   id_faculte:"fac_sciences_ebolowa", id_enseignant:"ens_007", code:"DSBMS" });

//   // ── 4. FILIERES ──────────────────────────────────────────
//   console.log("\n📌 filieres");
//   await set("filieres","fil_ia_maroua",      { nom_filiere:"Intelligence Artificielle", id_departement:"dept_info_maroua",  id_enseignant:"ens_001", code:"IA",  cycles_disponibles:["MASTER","DOCTORAT"] });
//   await set("filieres","fil_tic_maroua",     { nom_filiere:"TIC",                       id_departement:"dept_info_maroua",  id_enseignant:"ens_001", code:"TIC", cycles_disponibles:["LICENCE"]           });
//   await set("filieres","fil_tic_ebolowa",    { nom_filiere:"Technologies de l'Information et de la Communication", id_departement:"dept_info_ebolowa", id_enseignant:"ens_001", code:"TIC", cycles_disponibles:["LICENCE"]           });
//   await set("filieres","fil_ia_ebolowa",     { nom_filiere:"Intelligence Artificielle", id_departement:"dept_info_ebolowa", id_enseignant:"ens_001", code:"IA",  cycles_disponibles:["MASTER","DOCTORAT"] });
//   await set("filieres","fil_bigdata_ebolowa",{ nom_filiere:"Big Data",                  id_departement:"dept_info_ebolowa", id_enseignant:"ens_001", code:"BD",  cycles_disponibles:["MASTER","DOCTORAT"] });
//   await set("filieres","fil_stateco_ebolowa",{ nom_filiere:"Statistiques et Économétrie",id_departement:"dept_maths_ebolowa",id_enseignant:"ens_002",code:"SE",  cycles_disponibles:["MASTER","DOCTORAT"] });
//   await set("filieres","fil_gfa_ebolowa",    { nom_filiere:"Gestion Financière et Actuariat",id_departement:"dept_maths_ebolowa",id_enseignant:"ens_002",code:"GFA",cycles_disponibles:["MASTER","DOCTORAT"] });

//   // ── 5. CYCLES ─────────────────────────────────────────────
//   console.log("\n📌 cycles");
//   await set("cycles","cyc_licence_ia_maroua",  { libelle:"Licence", id_filiere:"fil_ia_maroua",       code:"LICENCE"  });
//   await set("cycles","cyc_master_ia_maroua",   { libelle:"Master",  id_filiere:"fil_ia_maroua",       code:"MASTER"   });
//   await set("cycles","cyc_licence_tic_maroua", { libelle:"Licence", id_filiere:"fil_tic_maroua",      code:"LICENCE"  });
//   await set("cycles","cyc_master_tic_maroua",  { libelle:"Master",  id_filiere:"fil_tic_maroua",      code:"MASTER"   });
//   await set("cycles","cyc_licence_tic_ebolowa",{ libelle:"Licence", id_filiere:"fil_tic_ebolowa",     code:"LICENCE"  });
//   await set("cycles","cyc_master_ia_ebolowa",  { libelle:"Master",  id_filiere:"fil_ia_ebolowa",      code:"MASTER"   });
//   await set("cycles","cyc_doctorat_ia_ebolowa",{ libelle:"Doctorat",id_filiere:"fil_ia_ebolowa",      code:"DOCTORAT" });
//   await set("cycles","cyc_master_bd_ebolowa",  { libelle:"Master",  id_filiere:"fil_bigdata_ebolowa", code:"MASTER"   });
//   await set("cycles","cyc_doctorat_bd_ebolowa",{ libelle:"Doctorat",id_filiere:"fil_bigdata_ebolowa", code:"DOCTORAT" });

//   // ── 6. NIVEAUX ────────────────────────────────────────────
//   console.log("\n📌 niveaux");
//   await set("niveaux","niv_m1_ia_maroua",  { libelle:"Niveau 1", id_cycle:"cyc_master_ia_maroua",   code:"NIVEAU_1" });
//   await set("niveaux","niv_m2_ia_maroua",  { libelle:"Niveau 2", id_cycle:"cyc_master_ia_maroua",   code:"NIVEAU_2" });
//   await set("niveaux","niv_l1_tic_ebolowa",{ libelle:"Niveau 1", id_cycle:"cyc_licence_tic_ebolowa", code:"NIVEAU_1" });
//   await set("niveaux","niv_l2_tic_ebolowa",{ libelle:"Niveau 2", id_cycle:"cyc_licence_tic_ebolowa", code:"NIVEAU_2" });
//   await set("niveaux","niv_l3_tic_ebolowa",{ libelle:"Niveau 3", id_cycle:"cyc_licence_tic_ebolowa", code:"NIVEAU_3" });
//   await set("niveaux","niv_m1_ia_ebolowa", { libelle:"Niveau 1", id_cycle:"cyc_master_ia_ebolowa",   code:"NIVEAU_1" });
//   await set("niveaux","niv_m2_ia_ebolowa", { libelle:"Niveau 2", id_cycle:"cyc_master_ia_ebolowa",   code:"NIVEAU_2" });
//   await set("niveaux","niv_m1_bd_ebolowa", { libelle:"Niveau 1", id_cycle:"cyc_master_bd_ebolowa",   code:"NIVEAU_1" });
//   await set("niveaux","niv_m2_bd_ebolowa", { libelle:"Niveau 2", id_cycle:"cyc_master_bd_ebolowa",   code:"NIVEAU_2" });

//   // ── 7. SEMESTRES ──────────────────────────────────────────
//   console.log("\n📌 semestres");
//   await set("semestres","sem_1_m1_ia_maroua",  { libelle:"Semestre 1", id_niveau:"niv_m1_ia_maroua",  code:"SEMESTRE_1" });
//   await set("semestres","sem_2_m1_ia_maroua",  { libelle:"Semestre 2", id_niveau:"niv_m1_ia_maroua",  code:"SEMESTRE_2" });
//   await set("semestres","sem_1_l1_tic_ebolowa",{ libelle:"Semestre 1", id_niveau:"niv_l1_tic_ebolowa", code:"SEMESTRE_1" });
//   await set("semestres","sem_2_l1_tic_ebolowa",{ libelle:"Semestre 2", id_niveau:"niv_l1_tic_ebolowa", code:"SEMESTRE_2" });
//   await set("semestres","sem_1_l2_tic_ebolowa",{ libelle:"Semestre 1", id_niveau:"niv_l2_tic_ebolowa", code:"SEMESTRE_1" });
//   await set("semestres","sem_2_l2_tic_ebolowa",{ libelle:"Semestre 2", id_niveau:"niv_l2_tic_ebolowa", code:"SEMESTRE_2" });
//   await set("semestres","sem_1_m1_ia_ebolowa", { libelle:"Semestre 1", id_niveau:"niv_m1_ia_ebolowa",  code:"SEMESTRE_1" });
//   await set("semestres","sem_2_m1_ia_ebolowa", { libelle:"Semestre 2", id_niveau:"niv_m1_ia_ebolowa",  code:"SEMESTRE_2" });

//   // ── 8. MODULES ────────────────────────────────────────────
//   console.log("\n📌 modules");
//   await set("modules","mod_fond",{ libelle:"Fondamentale",  nombre_credit:6 });
//   await set("modules","mod_opt", { libelle:"Optionnel",      nombre_credit:3 });
//   await set("modules","mod_comp",{ libelle:"Complémentaire", nombre_credit:3 });

//   // ── 9. UES ────────────────────────────────────────────────
//   console.log("\n📌 ues");
//   // (UE Maroua IA existante)
//   await set("ues","INF301",{
//     code_ue:"INF301", nom_ue:"Apprentissage Automatique", semestre:"Semestre 1",
//     description:"Introduction au Machine Learning.",
//     onlineImagePath: gs("universite_Maroua","FS","DI","IA","MASTER","NIVEAU_1","SEMESTRE_1","INF301","defaultImage.png"),
//     folderPathOnline:gs("universite_Maroua","FS","DI","IA","MASTER","NIVEAU_1","SEMESTRE_1","INF301"),
//     id_module:"mod_fond", id_semestre:"sem_1_m1_ia_maroua",
//   });

//   // ── UEs TIC L1 S1 ─────────────────────────────────────
//   const L1S1 = {
//     TIC111:{ nom_ue:"Introduction à l'Algorithmique",              description:"Variables, structures de contrôle, tableaux, fonctions.", id_module:"mod_fond", id_semestre:"sem_1_l1_tic_ebolowa" },
//     TIC121:{ nom_ue:"Introduction aux Bases de Données",           description:"SGBD relationnels, MCD, algèbre relationnelle, SQL.",      id_module:"mod_fond", id_semestre:"sem_1_l1_tic_ebolowa" },
//     TIC131:{ nom_ue:"Programmation Structurée",                    description:"Programmation en C : pointeurs, structures, fichiers.",     id_module:"mod_fond", id_semestre:"sem_1_l1_tic_ebolowa" },
//     TIC141:{ nom_ue:"Algèbre 1",                                   description:"Algèbre linéaire : matrices, déterminants, espaces vect.", id_module:"mod_fond", id_semestre:"sem_1_l1_tic_ebolowa" },
//     TIC161:{ nom_ue:"Formation Bilingue et Éthique",               description:"Anglais technique, français académique, éthique numérique.",id_module:"mod_comp", id_semestre:"sem_1_l1_tic_ebolowa" },
//     TIC171:{ nom_ue:"Probabilités et Statistiques",                description:"Espaces proba, VA discrètes/continues, lois usuelles.",    id_module:"mod_comp", id_semestre:"sem_1_l1_tic_ebolowa" },
//   };
//   // ── UEs TIC L1 S2 ─────────────────────────────────────
//   const L1S2 = {
//     TIC112:{ nom_ue:"Sécurité des Systèmes d'Information",         description:"CIA, cryptographie de base, menaces.",                    id_module:"mod_fond", id_semestre:"sem_2_l1_tic_ebolowa" },
//     TIC122:{ nom_ue:"Introduction aux Réseaux Informatiques",      description:"OSI, TCP/IP, adressage IP, équipements.",                 id_module:"mod_fond", id_semestre:"sem_2_l1_tic_ebolowa" },
//     TIC132:{ nom_ue:"Introduction aux Systèmes d'Exploitation",    description:"Processus, mémoire, FS, Linux, scripts shell.",           id_module:"mod_fond", id_semestre:"sem_2_l1_tic_ebolowa" },
//     TIC142:{ nom_ue:"Analyse I",                                   description:"Suites, limites, dérivabilité, intégration de Riemann.",  id_module:"mod_fond", id_semestre:"sem_2_l1_tic_ebolowa" },
//     TIC162:{ nom_ue:"Entrepreneuriat",                             description:"Culture entrepreneuriale, business plan, financement.",    id_module:"mod_comp", id_semestre:"sem_2_l1_tic_ebolowa" },
//     TIC172:{ nom_ue:"Statistique",                                 description:"Statistique descriptive, régression linéaire.",           id_module:"mod_comp", id_semestre:"sem_2_l1_tic_ebolowa" },
//   };
//   // ── UEs TIC L2 S1 ─────────────────────────────────────
//   const L2S1 = {
//     TIC213:{ nom_ue:"Programmation Orientée Objet",                description:"Classes, héritage, polymorphisme, patrons. Java/Python.", id_module:"mod_fond", id_semestre:"sem_1_l2_tic_ebolowa" },
//     TIC223:{ nom_ue:"Architecture des Ordinateurs",               description:"Processeur, mémoire, bus, assembleur, pipeline.",          id_module:"mod_fond", id_semestre:"sem_1_l2_tic_ebolowa" },
//     TIC233:{ nom_ue:"Structures de Données Avancées",             description:"Arbres AVL, tas, graphes, parcours. C/C++ ou Java.",       id_module:"mod_fond", id_semestre:"sem_1_l2_tic_ebolowa" },
//     TIC243:{ nom_ue:"Analyse II",                                 description:"Fonctions plusieurs variables, EDO, séries Fourier.",      id_module:"mod_fond", id_semestre:"sem_1_l2_tic_ebolowa" },
//     TIC263:{ nom_ue:"Droit du Travail",                           description:"Contrat de travail, droits, licenciement, protection.",    id_module:"mod_comp", id_semestre:"sem_1_l2_tic_ebolowa" },
//     TIC273:{ nom_ue:"Gestion de l'Entreprise",                   description:"Fonctions entreprise, management de projet, SI.",           id_module:"mod_fond", id_semestre:"sem_1_l2_tic_ebolowa" },
//   };
//   // ── UEs TIC L2 S2 ─────────────────────────────────────
//   const L2S2 = {
//     TIC214:{ nom_ue:"Analyse et Conception des Systèmes d'Information", description:"UML, Merise, modélisation SI.",                      id_module:"mod_fond", id_semestre:"sem_2_l2_tic_ebolowa" },
//     TIC224:{ nom_ue:"Développement Logiciel",                           description:"Git, tests unitaires, intégration continue.",        id_module:"mod_fond", id_semestre:"sem_2_l2_tic_ebolowa" },
//     TIC234:{ nom_ue:"Architecture des Logiciels",                       description:"MVC, microservices, SOA, API REST, SOLID.",          id_module:"mod_fond", id_semestre:"sem_2_l2_tic_ebolowa" },
//     TIC244:{ nom_ue:"Génie Logiciel",                                   description:"Cycle de vie, spécification, Scrum, Kanban.",        id_module:"mod_fond", id_semestre:"sem_2_l2_tic_ebolowa" },
//     TIC264:{ nom_ue:"Projet Tutoré",                                    description:"CDC, conception, développement, soutenance.",        id_module:"mod_comp", id_semestre:"sem_2_l2_tic_ebolowa" },
//     TIC274:{ nom_ue:"Stage",                                            description:"Stage entreprise ≥ 4 semaines, rapport, soutenance.",id_module:"mod_comp", id_semestre:"sem_2_l2_tic_ebolowa" },
//   };

//   for (const [code, data] of Object.entries({...L1S1,...L1S2,...L2S1,...L2S2})) {
//     const seg = uePath(code);
//     await set("ues", code, {
//       code_ue: code,
//       nom_ue:  data.nom_ue,
//       semestre: seg[6] === "SEMESTRE_1" ? "Semestre 1" : "Semestre 2",
//       description: data.description,
//       onlineImagePath:  gs(...seg, "defaultImage.png"),
//       folderPathOnline: gs(...seg),
//       id_module:   data.id_module,
//       id_semestre: data.id_semestre,
//     });
//   }

//   // ── 10. USERS ─────────────────────────────────────────────
//   console.log("\n📌 users");
//   await set("users","user_ens001",{ nom:"Amadou",  prenom:"Ibrahim",  email:"amadou.ibrahim@univ-maroua.cm",  password:"hashed_password_here", device_id:"", onlinePhoto:"", role:"ENSEIGNANT" });
//   await set("users","user_etu001",{ nom:"Moussa",  prenom:"Hamidou",  email:"moussa.hamidou@etudiant.cm",     password:"hashed_password_here", device_id:"", onlinePhoto:"", role:"ETUDIANT"   });

//   // ── 11. ENSEIGNANTS ───────────────────────────────────────
//   console.log("\n📌 enseignants");
//   await set("enseignants","ens_001",{ matricule:"ENS2025001", numero_tel:"+237600000001", specialiter:"Informatique et Réseaux",   status:1, id_user:"user_ens001" });
//   await set("enseignants","ens_002",{ matricule:"ENS2025002", numero_tel:"+237600000002", specialiter:"Mathématiques et Statistiques", status:1, id_user:"user_ens001" });

//   // ── 12. ETUDIANTS ─────────────────────────────────────────
//   console.log("\n📌 etudiants");
//   await set("etudiants","etu_001",{
//     matricule:"ETU2025001", id_user:"user_etu001",
//     parcours:{
//       id_universite:"uni_ebolowa", id_faculte:"fac_sciences_ebolowa",
//       id_departement:"dept_info_ebolowa", id_filiere:"fil_tic_ebolowa",
//       id_cycle:"cyc_licence_tic_ebolowa", id_niveau:"niv_l2_tic_ebolowa",
//       code_uni:"universite_Ebolowa", code_fac:"FS", code_dept:"DI",
//       code_fil:"TIC", code_cycle:"LICENCE", code_niveau:"NIVEAU_2",
//       storageFolderRoot:"universite_Ebolowa/FS/DI/TIC/LICENCE/NIVEAU_2",
//     },
//     annee:"2025",
//   });

//   // ── 13. ENREGISTREMENTS ───────────────────────────────────
//   console.log("\n📌 enregistrements");
//   await set("enregistrements","enreg_001",{ id_etudiant:"etu_001", id_niveau:"niv_l2_tic_ebolowa", annee:"2025" });

//   // ══════════════════════════════════════════════════════════
//   // 14. COURS — génération systématique
//   //     L1 : 4 années × 12 UEs = 48 cours
//   //     L2 : 3 années × 12 UEs = 36 cours
//   // ══════════════════════════════════════════════════════════
//   console.log("\n📌 cours (génération automatique)");

//   // UE Maroua IA existante
//   const cMa = "INF301_2025_2026_ens_001";
//   await set("cours", cMa, {
//     id: cMa, code_ue:"INF301", id_enseignant:"ens_001",
//     description:"Cours de Machine Learning — Master 1 IA, Maroua",
//     annee:"2025_2026", status:"non certifier", etat:"en cour",
//     onlineImagePath:  gs("universite_Maroua","FS","DI","IA","MASTER","NIVEAU_1","SEMESTRE_1","INF301","COURS","2025_2026","cover.jpg"),
//     folderPath:       "universite_Maroua/FS/DI/IA/MASTER/NIVEAU_1/SEMESTRE_1/INF301/COURS/2025_2026",
//     folderPathOnline: gs("universite_Maroua","FS","DI","IA","MASTER","NIVEAU_1","SEMESTRE_1","INF301","COURS","2025_2026"),
//     date: admin.firestore.Timestamp.now(),
//   });

//   async function seedCours(codes, annees) {
//     for (const code of codes) {
//       const seg = uePath(code);
//       const m   = UE_META[code];
//       for (const annee of annees) {
//         const id = coursId(code, annee);
//         await set("cours", id, {
//           id,
//           code_ue:      code,
//           id_enseignant:"ens_001",
//           description:  `Cours de ${m.nom} — ${seg[5]} TIC, Ebolowa (${annee.replace("_","/")}})`,
//           annee,
//           status:"non certifier",
//           etat:"en cour",
//           onlineImagePath:  gs(...seg, "COURS", annee, "defaultImage.png"),
//           folderPath:       [...seg, "COURS", annee].join("/"),
//           folderPathOnline: gs(...seg, "COURS", annee),
//           date: admin.firestore.Timestamp.now(),
//         });

//         // Chapitre 1 par défaut
//         await setSub(`cours/${id}`, "chapitres", "chap_001", {
//           titre:`Chapitre 1 — Introduction à ${m.nom}`,
//           id_cours: id, ordre: 1,
//         });
//         // Fichier cours placeholder
//         await setSub(`cours/${id}/chapitres/chap_001`, "fichiers", "fich_001", {
//           id:"fich_001",
//           titre:`${code}_chap1_${annee}.pdf`,
//           session: annee.replace("_","/"),
//           path:       [...seg, "COURS", annee, "chap_001", `${code}_chap1.pdf`].join("/"),
//           pathOnline: gs(...seg, "COURS", annee, "chap_001", `${code}_chap1.pdf`),
//           description:`Support cours chapitre 1 — ${m.nom}`,
//           status:1, id_enseignant:"ens_001",
//         });
//       }
//     }
//   }

//   await seedCours(L1_CODES, ANNEES_L1);
//   await seedCours(L2_CODES, ANNEES_L2);

//   // ══════════════════════════════════════════════════════════
//   // 15. EXAMENS — génération systématique
//   //     Pour chaque UE × année : CC, SN, SR, TP, TPE
//   //     + RS pour TIC274 uniquement
//   // ══════════════════════════════════════════════════════════
//   console.log("\n📌 examens (génération automatique)");

//   async function seedExamens(codes, annees) {
//     for (const code of codes) {
//       const seg = uePath(code);
//       const m   = UE_META[code];
//       for (const annee of annees) {

//         const allTypes = [...EXAM_TYPES];
//         if (m.hasRS) allTypes.push(EXAM_RS);

//         for (const t of allTypes) {
//           const id = examenId(code, annee, t.code);
//           await set("examens", id, {
//             id,
//             titre:       `${t.label} — ${m.nom} (${annee.replace("_","/")}})`,
//             code_ue:     code,
//             id_enseignant:"ens_001",
//             annee,
//             type_examen: t.typeExamen,
//             description: `${t.label} de l'UE ${code} — ${m.nom}`,
//             folderPath:       [...seg, t.code, annee].join("/"),
//             folderPathOnline: gs(...seg, t.code, annee),
//           });

//           // Fichier sujet placeholder
//           await setSub(`examens/${id}`, "fichiers_examens", "fich_001", {
//             id:          "fich_001",
//             titre:       `${t.code}_${code}_${annee}.pdf`,
//             status:      1,
//             type_fichier:"documents",
//             annee,
//             path:       [...seg, t.code, annee, `sujet_${t.code.toLowerCase()}.pdf`].join("/"),
//             pathOnline: gs(...seg, t.code, annee, `sujet_${t.code.toLowerCase()}.pdf`),
//           });
//         }
//       }
//     }
//   }

//   await seedExamens(L1_CODES, ANNEES_L1);
//   await seedExamens(L2_CODES, ANNEES_L2);

//   // ── 16. FORUMS ────────────────────────────────────────────
//   console.log("\n📌 forums");
//   const fCours = coursId("TIC214","2025_2026");
//   await set("forums","forum_tic214_001",{
//     titre:"Questions TIC214 — ACSI 2025/2026",
//     description:"Forum UML et Merise", id_cours: fCours,
//     id_user:"user_etu001", created_at: admin.firestore.Timestamp.now(), status:"ouvert",
//   });
//   await setSub("forums/forum_tic214_001","messages","msg_001",{
//     id:"msg_001", contenu:"Comment différencier un diagramme de classes UML d'un MCD Merise ?",
//     id_user:"user_etu001", id_parent: null, created_at: admin.firestore.Timestamp.now(), likes:0,
//   });
//   await setSub("forums/forum_tic214_001","messages","msg_002",{
//     id:"msg_002", contenu:"Le MCD Merise est orienté données tandis que le diagramme UML intègre méthodes et attributs.",
//     id_user:"user_ens001", id_parent:"msg_001", created_at: admin.firestore.Timestamp.now(), likes:3,
//   });

//   // ── Résumé ─────────────────────────────────────────────────
//   const nbCours   = (L1_CODES.length * ANNEES_L1.length) + (L2_CODES.length * ANNEES_L2.length) + 1;
//   const nbExamens = (L1_CODES.length * ANNEES_L1.length * EXAM_TYPES.length)
//                   + (L2_CODES.length * ANNEES_L2.length * EXAM_TYPES.length)
//                   + ANNEES_L2.length; // RS TIC274
//   console.log(`\n✅ Seed v4 complet !`);
//   console.log(`   → ${nbCours} cours générés`);
//   console.log(`   → ${nbExamens} examens générés (CC+SN+SR+TP+TPE + RS stage)`);
// }

// seed().catch((err) => {
//   console.error("❌ Erreur seed :", err);
//   process.exit(1);
// });











































// // ============================================================
// // seed_firestore.js — SGCP v3
// // Améliorations :
// //   - Données réelles Université d'Ebolowa (créée le 05/01/2022)
// //   - Recteur : Prof. Jean Bosco Etoa Etoa
// //   - Campus : Metyipkwale, Ebolowa
// //   - Facultés, Instituts, Écoles officiels
// //   - Faculté des Sciences : 6 départements dont DI et DM séparés
// //   - Filières TIC (Licence tronc commun), IA et Big Data (Master/Doctorat)
// //   - Niveaux L1/L2 TIC avec semestres et UEs réelles
// //   - Modules : mod_opt et mod_comp → 3 crédits
// // ============================================================

// const admin = require("firebase-admin");

// process.env.FIRESTORE_EMULATOR_HOST = "localhost:8080";
// process.env.FIREBASE_AUTH_EMULATOR_HOST = "localhost:9099";
// process.env.FIREBASE_STORAGE_EMULATOR_HOST = "localhost:9199";

// admin.initializeApp({ projectId: "sgcp-a4c3c" });

// const db = admin.firestore();
// const BUCKET = "sgcp-a4c3c.Documents.app";

// // ============================================================
// // HELPERS
// // ============================================================
// async function set(collection, id, data) {
//   await db.collection(collection).doc(id).set(data);
//   console.log(`  ✅ ${collection}/${id}`);
// }

// async function setSub(parentPath, collection, id, data) {
//   await db.doc(parentPath).collection(collection).doc(id).set(data);
//   console.log(`  ✅ ${parentPath}/${collection}/${id}`);
// }

// function storagePath(...segments) {
//   return segments.join("/");
// }

// function gs(...segments) {
//   return `${BUCKET}/${storagePath(...segments)}`;
// }

// // ============================================================
// // MAIN
// // ============================================================
// async function seed() {
//   console.log("\n🚀 Seed Firestore SGCP v3...\n");

//   // ── 1. UNIVERSITES ────────────────────────────────────────
//   console.log("📌 universites");

//   await set("universites", "uni_maroua", {
//     nom_universite: "Université de Maroua",
//     description: "Université du Grand Nord Cameroun",
//     code: "universite_Maroua",
//     site_web: "",
//     contact: "",
//     campus_principal: "campus principale de Maroua",
//   });

//   await set("universites", "uni_ebolowa", {
//     nom_universite: "Université d'Ebolowa",
//     description:
//       "Université créée le 5 janvier 2022, située à Metyipkwale, Ebolowa. " +
//       "Elle hérite de plusieurs annexes d'autres universités existantes à Ebolowa avant 2022.",
//     code: "universite_Ebolowa",
//     date_creation: "2022-01-05",
//     recteur: "Prof. Jean Bosco Etoa Etoa",
//     campus_principal: "Metyipkwale, Ebolowa",
//     site_web: "http://unv-ebolowa.cm",
//     contact: "697 232 878 / 697 583 422 / 699 277 397",
//     region: "Sud, Cameroun",
//   });

//   // ── 2. FACULTES ───────────────────────────────────────────
//   console.log("\n📌 facultes");

//   // --- Maroua ---
//   await set("facultes", "fac_sciences_maroua", {
//     nom_faculte: "Faculté des Sciences",
//     description: "Sciences exactes et appliquées",
//     id_universite: "uni_maroua",
//     code: "FS",
//   });

//   // --- Ebolowa : 5 facultés officielles ---
//   await set("facultes", "fac_sciences_ebolowa", {
//     nom_faculte: "Faculté des Sciences",
//     description: "Sciences exactes, appliquées et technologies",
//     id_universite: "uni_ebolowa",
//     code: "FS",
//   });
//   await set("facultes", "fac_medecine_ebolowa", {
//     nom_faculte: "Faculté de Médecine et des Sciences Pharmaceutiques d'Ebolowa",
//     description: "Formation médicale et pharmaceutique",
//     id_universite: "uni_ebolowa",
//     code: "FMSP",
//   });
//   await set("facultes", "fac_alsh_ebolowa", {
//     nom_faculte: "Faculté des Arts, Lettres et Sciences Humaines",
//     description: "Arts, Lettres, Sciences Humaines et Sociales",
//     id_universite: "uni_ebolowa",
//     code: "FALSH",
//   });
//   await set("facultes", "fac_fseg_ebolowa", {
//     nom_faculte: "Faculté des Sciences Économiques et de Gestion",
//     description: "Sciences économiques, gestion et management",
//     id_universite: "uni_ebolowa",
//     code: "FSEG",
//   });
//   await set("facultes", "fac_fsjp_ebolowa", {
//     nom_faculte: "Faculté des Sciences Juridiques et Politiques",
//     description: "Droit, sciences politiques et relations internationales",
//     id_universite: "uni_ebolowa",
//     code: "FSJP",
//   });

//   // --- Ebolowa : Instituts ---
//   await set("facultes", "inst_isabee_ebolowa", {
//     nom_faculte: "Institut Supérieur d'Agriculture, du Bois, de l'Eau et de l'Environnement d'Ebolowa",
//     description: "Agriculture, forêt, eau et environnement",
//     id_universite: "uni_ebolowa",
//     code: "ISABEE",
//     type: "institut",
//   });

//   // --- Ebolowa : Écoles ---
//   await set("facultes", "ecole_enstmo_ebolowa", {
//     nom_faculte: "École Nationale Supérieure des Sciences et Techniques Maritimes et Océaniques",
//     description: "Sciences et techniques maritimes et océaniques",
//     id_universite: "uni_ebolowa",
//     code: "ENSTMO",
//     type: "ecole",
//   });
//   await set("facultes", "ecole_enset_ebolowa", {
//     nom_faculte: "École Normale Supérieure de l'Enseignement Technique d'Ebolowa",
//     description: "Formation des enseignants de l'enseignement technique",
//     id_universite: "uni_ebolowa",
//     code: "ENSET",
//     type: "ecole",
//   });
//   await set("facultes", "ecole_estlc_ebolowa", {
//     nom_faculte: "École Supérieure des Transports, de Logistique et de Commerce",
//     description: "Transports, logistique et commerce international",
//     id_universite: "uni_ebolowa",
//     code: "ESTLC",
//     type: "ecole",
//   });

//   // ── 3. DEPARTEMENTS ───────────────────────────────────────
//   console.log("\n📌 departements");

//   // --- Maroua ---
//   await set("departements", "dept_info_maroua", {
//     nom_departement: "Département Informatique",
//     description: "Informatique, systèmes et réseaux",
//     id_faculte: "fac_sciences_maroua",
//     id_enseignant: "ens_001",
//     code: "DI",
//   });
//   await set("departements", "dept_maths_maroua", {
//     nom_departement: "Département Mathématiques",
//     description: "Mathématiques et statistiques",
//     id_faculte: "fac_sciences_maroua",
//     id_enseignant: "ens_002",
//     code: "DM",
//   });

//   // --- Ebolowa FS : 6 départements (DI et DM séparés) ---
//   await set("departements", "dept_info_ebolowa", {
//     nom_departement: "Département Informatique",
//     description:
//       "Technologies de l'Information et de la Communication, " +
//       "Intelligence Artificielle, Big Data",
//     id_faculte: "fac_sciences_ebolowa",
//     id_enseignant: "ens_001",
//     code: "DI",
//   });
//   await set("departements", "dept_maths_ebolowa", {
//     nom_departement: "Département Mathématiques",
//     description:
//       "Recherche Opérationnelle, Statistiques, Économétrie, " +
//       "Gestion Financière et Actuariat",
//     id_faculte: "fac_sciences_ebolowa",
//     id_enseignant: "ens_002",
//     code: "DM",
//   });
//   await set("departements", "dept_chimie_ebolowa", {
//     nom_departement: "Département de Chimie",
//     description: "Chimie industrielle, analytique, fine et thérapeutique",
//     id_faculte: "fac_sciences_ebolowa",
//     id_enseignant: "ens_003",
//     code: "DC",
//   });
//   await set("departements", "dept_physique_ebolowa", {
//     nom_departement: "Département de Physique",
//     description: "Systèmes électriques, automatique, énergies renouvelables",
//     id_faculte: "fac_sciences_ebolowa",
//     id_enseignant: "ens_004",
//     code: "DP",
//   });
//   await set("departements", "dept_sde_ebolowa", {
//     nom_departement: "Département des Sciences de la Terre et de l'Environnement",
//     description: "Géologie minière, géotechnique, hydrotechnique",
//     id_faculte: "fac_sciences_ebolowa",
//     id_enseignant: "ens_005",
//     code: "DSTE",
//   });
//   await set("departements", "dept_bio_ebolowa", {
//     nom_departement: "Département des Sciences Biologiques",
//     description: "Sciences alimentaires, nutrition animale, phytopathologie",
//     id_faculte: "fac_sciences_ebolowa",
//     id_enseignant: "ens_006",
//     code: "DSB",
//   });
//   await set("departements", "dept_biomed_ebolowa", {
//     nom_departement: "Département des Sciences Biomédicales et Médico-Sanitaires",
//     description: "Sciences biomédicales et médico-sanitaires",
//     id_faculte: "fac_sciences_ebolowa",
//     id_enseignant: "ens_007",
//     code: "DSBMS",
//   });

//   // ── 4. FILIERES ───────────────────────────────────────────
//   console.log("\n📌 filieres");

//   // --- Maroua ---
//   await set("filieres", "fil_ia_maroua", {
//     nom_filiere: "Intelligence Artificielle",
//     description: "IA et apprentissage automatique — cycle Master et Doctorat",
//     id_departement: "dept_info_maroua",
//     id_enseignant: "ens_001",
//     code: "IA",
//     cycles_disponibles: ["MASTER", "DOCTORAT"],
//   });
//   await set("filieres", "fil_tic_maroua", {
//     nom_filiere: "Technologies de l'Information et de la Communication",
//     description: "Réseaux et systèmes d'information — cycle Licence (tronc commun)",
//     id_departement: "dept_info_maroua",
//     id_enseignant: "ens_001",
//     code: "TIC",
//     cycles_disponibles: ["LICENCE"],
//   });

//   // --- Ebolowa DI ---
//   await set("filieres", "fil_tic_ebolowa", {
//     nom_filiere: "Technologies de l'Information et de la Communication",
//     description:
//       "Filière tronc commun — cycle Licence uniquement. " +
//       "Couvre les fondamentaux en informatique, réseaux, systèmes et développement.",
//     id_departement: "dept_info_ebolowa",
//     id_enseignant: "ens_001",
//     code: "TIC",
//     cycles_disponibles: ["LICENCE"],
//   });
//   await set("filieres", "fil_ia_ebolowa", {
//     nom_filiere: "Intelligence Artificielle",
//     description:
//       "Filière spécialisée — cycles Master et Doctorat uniquement. " +
//       "Formation en IA, apprentissage automatique et systèmes intelligents.",
//     id_departement: "dept_info_ebolowa",
//     id_enseignant: "ens_001",
//     code: "IA",
//     cycles_disponibles: ["MASTER", "DOCTORAT"],
//   });
//   await set("filieres", "fil_bigdata_ebolowa", {
//     nom_filiere: "Big Data",
//     description:
//       "Filière spécialisée — cycles Master et Doctorat uniquement. " +
//       "Formation en traitement massif des données et fouille de données.",
//     id_departement: "dept_info_ebolowa",
//     id_enseignant: "ens_001",
//     code: "BD",
//     cycles_disponibles: ["MASTER", "DOCTORAT"],
//   });

//   // --- Ebolowa DM ---
//   await set("filieres", "fil_stateco_ebolowa", {
//     nom_filiere: "Statistiques et Économétrie",
//     description: "Statistiques appliquées et économétrie — Master et Doctorat",
//     id_departement: "dept_maths_ebolowa",
//     id_enseignant: "ens_002",
//     code: "SE",
//     cycles_disponibles: ["MASTER", "DOCTORAT"],
//   });
//   await set("filieres", "fil_gfa_ebolowa", {
//     nom_filiere: "Gestion Financière et Actuariat",
//     description: "Actuariat, gestion financière — Master et Doctorat",
//     id_departement: "dept_maths_ebolowa",
//     id_enseignant: "ens_002",
//     code: "GFA",
//     cycles_disponibles: ["MASTER", "DOCTORAT"],
//   });

//   // ── 5. CYCLES ─────────────────────────────────────────────
//   console.log("\n📌 cycles");

//   // Maroua
//   await set("cycles", "cyc_licence_ia_maroua",  { libelle: "Licence", id_filiere: "fil_ia_maroua",  code: "LICENCE" });
//   await set("cycles", "cyc_master_ia_maroua",   { libelle: "Master",  id_filiere: "fil_ia_maroua",  code: "MASTER"  });
//   await set("cycles", "cyc_licence_tic_maroua", { libelle: "Licence", id_filiere: "fil_tic_maroua", code: "LICENCE" });
//   await set("cycles", "cyc_master_tic_maroua",  { libelle: "Master",  id_filiere: "fil_tic_maroua", code: "MASTER"  });

//   // Ebolowa TIC (Licence uniquement)
//   await set("cycles", "cyc_licence_tic_ebolowa", { libelle: "Licence", id_filiere: "fil_tic_ebolowa", code: "LICENCE" });

//   // Ebolowa IA (Master + Doctorat)
//   await set("cycles", "cyc_master_ia_ebolowa",   { libelle: "Master",   id_filiere: "fil_ia_ebolowa", code: "MASTER"   });
//   await set("cycles", "cyc_doctorat_ia_ebolowa", { libelle: "Doctorat", id_filiere: "fil_ia_ebolowa", code: "DOCTORAT" });

//   // Ebolowa Big Data (Master + Doctorat)
//   await set("cycles", "cyc_master_bd_ebolowa",   { libelle: "Master",   id_filiere: "fil_bigdata_ebolowa", code: "MASTER"   });
//   await set("cycles", "cyc_doctorat_bd_ebolowa", { libelle: "Doctorat", id_filiere: "fil_bigdata_ebolowa", code: "DOCTORAT" });

//   // ── 6. NIVEAUX ────────────────────────────────────────────
//   console.log("\n📌 niveaux");

//   // Maroua IA Master
//   await set("niveaux", "niv_m1_ia_maroua", { libelle: "Niveau 1", id_cycle: "cyc_master_ia_maroua",   code: "NIVEAU_1" });
//   await set("niveaux", "niv_m2_ia_maroua", { libelle: "Niveau 2", id_cycle: "cyc_master_ia_maroua",   code: "NIVEAU_2" });
//   // Maroua IA Licence
//   await set("niveaux", "niv_l1_ia_maroua", { libelle: "Niveau 1", id_cycle: "cyc_licence_ia_maroua",  code: "NIVEAU_1" });
//   await set("niveaux", "niv_l2_ia_maroua", { libelle: "Niveau 2", id_cycle: "cyc_licence_ia_maroua",  code: "NIVEAU_2" });
//   await set("niveaux", "niv_l3_ia_maroua", { libelle: "Niveau 3", id_cycle: "cyc_licence_ia_maroua",  code: "NIVEAU_3" });
//   // Maroua TIC Licence
//   await set("niveaux", "niv_l2_tic_maroua", { libelle: "Niveau 2", id_cycle: "cyc_licence_tic_maroua", code: "NIVEAU_2" });
//   await set("niveaux", "niv_l3_tic_maroua", { libelle: "Niveau 3", id_cycle: "cyc_licence_tic_maroua", code: "NIVEAU_3" });

//   // Ebolowa TIC Licence L1, L2, L3
//   await set("niveaux", "niv_l1_tic_ebolowa", { libelle: "Niveau 1", id_cycle: "cyc_licence_tic_ebolowa", code: "NIVEAU_1" });
//   await set("niveaux", "niv_l2_tic_ebolowa", { libelle: "Niveau 2", id_cycle: "cyc_licence_tic_ebolowa", code: "NIVEAU_2" });
//   await set("niveaux", "niv_l3_tic_ebolowa", { libelle: "Niveau 3", id_cycle: "cyc_licence_tic_ebolowa", code: "NIVEAU_3" });

//   // Ebolowa IA Master M1, M2
//   await set("niveaux", "niv_m1_ia_ebolowa", { libelle: "Niveau 1", id_cycle: "cyc_master_ia_ebolowa", code: "NIVEAU_1" });
//   await set("niveaux", "niv_m2_ia_ebolowa", { libelle: "Niveau 2", id_cycle: "cyc_master_ia_ebolowa", code: "NIVEAU_2" });

//   // Ebolowa Big Data Master M1, M2
//   await set("niveaux", "niv_m1_bd_ebolowa", { libelle: "Niveau 1", id_cycle: "cyc_master_bd_ebolowa", code: "NIVEAU_1" });
//   await set("niveaux", "niv_m2_bd_ebolowa", { libelle: "Niveau 2", id_cycle: "cyc_master_bd_ebolowa", code: "NIVEAU_2" });

//   // ── 7. SEMESTRES ──────────────────────────────────────────
//   console.log("\n📌 semestres");

//   // Maroua IA M1
//   await set("semestres", "sem_1_m1_ia_maroua", { libelle: "Semestre 1", id_niveau: "niv_m1_ia_maroua", code: "SEMESTRE_1" });
//   await set("semestres", "sem_2_m1_ia_maroua", { libelle: "Semestre 2", id_niveau: "niv_m1_ia_maroua", code: "SEMESTRE_2" });

//   // Ebolowa TIC L1
//   await set("semestres", "sem_1_l1_tic_ebolowa", { libelle: "Semestre 1", id_niveau: "niv_l1_tic_ebolowa", code: "SEMESTRE_1" });
//   await set("semestres", "sem_2_l1_tic_ebolowa", { libelle: "Semestre 2", id_niveau: "niv_l1_tic_ebolowa", code: "SEMESTRE_2" });

//   // Ebolowa TIC L2
//   await set("semestres", "sem_1_l2_tic_ebolowa", { libelle: "Semestre 1", id_niveau: "niv_l2_tic_ebolowa", code: "SEMESTRE_1" });
//   await set("semestres", "sem_2_l2_tic_ebolowa", { libelle: "Semestre 2", id_niveau: "niv_l2_tic_ebolowa", code: "SEMESTRE_2" });

//   // Ebolowa TIC L3
//   await set("semestres", "sem_1_l3_tic_ebolowa", { libelle: "Semestre 1", id_niveau: "niv_l3_tic_ebolowa", code: "SEMESTRE_1" });
//   await set("semestres", "sem_2_l3_tic_ebolowa", { libelle: "Semestre 2", id_niveau: "niv_l3_tic_ebolowa", code: "SEMESTRE_2" });

//   // Ebolowa IA M1
//   await set("semestres", "sem_1_m1_ia_ebolowa", { libelle: "Semestre 1", id_niveau: "niv_m1_ia_ebolowa", code: "SEMESTRE_1" });
//   await set("semestres", "sem_2_m1_ia_ebolowa", { libelle: "Semestre 2", id_niveau: "niv_m1_ia_ebolowa", code: "SEMESTRE_2" });

//   // ── 8. MODULES ────────────────────────────────────────────
//   console.log("\n📌 modules");
//   await set("modules", "mod_fond", { libelle: "Fondamentale",   nombre_credit: 6 });
//   await set("modules", "mod_opt",  { libelle: "Optionnel",       nombre_credit: 3 }); // modifié : 3 crédits
//   await set("modules", "mod_comp", { libelle: "Complémentaire",  nombre_credit: 3 }); // modifié : 3 crédits

//   // ── 9. UES ────────────────────────────────────────────────
//   console.log("\n📌 ues");

//   // ── UE existante Maroua IA M1 S1
//   await set("ues", "INF301", {
//     code_ue: "INF301",
//     nom_ue: "Apprentissage Automatique",
//     semestre: "Semestre 1",
//     description:
//       "Introduction au Machine Learning : régression, classification, " +
//       "clustering et évaluation de modèles. Utilisation de scikit-learn.",
//     onlineImagePath: gs("universite_Maroua","FS","DI","IA","MASTER","NIVEAU_1","SEMESTRE_1","INF301","defaultImage.png"),
//     folderPathOnline: gs("universite_Maroua","FS","DI","IA","MASTER","NIVEAU_1","SEMESTRE_1","INF301"),
//     id_module: "mod_fond",
//     id_semestre: "sem_1_m1_ia_maroua",
//   });

//   // ═══════════════════════════════════════════════════════════
//   //  TIC LICENCE 1 — SEMESTRE 1
//   // ═══════════════════════════════════════════════════════════
//   await set("ues", "TIC111", {
//     code_ue: "TIC111",
//     nom_ue: "Introduction à l'Algorithmique",
//     semestre: "Semestre 1",
//     description:
//       "Notions fondamentales d'algorithmique : variables, structures de contrôle, " +
//       "tableaux, fonctions et introduction à la complexité algorithmique.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_1","TIC111","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_1","TIC111"),
//     id_module: "mod_fond",
//     id_semestre: "sem_1_l1_tic_ebolowa",
//   });
//   await set("ues", "TIC121", {
//     code_ue: "TIC121",
//     nom_ue: "Introduction aux Bases de Données",
//     semestre: "Semestre 1",
//     description:
//       "Concepts de base des SGBD relationnels : modèle entité-association, " +
//       "algèbre relationnelle, SQL de base et administration d'une BDD.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_1","TIC121","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_1","TIC121"),
//     id_module: "mod_fond",
//     id_semestre: "sem_1_l1_tic_ebolowa",
//   });
//   await set("ues", "TIC131", {
//     code_ue: "TIC131",
//     nom_ue: "Programmation Structurée",
//     semestre: "Semestre 1",
//     description:
//       "Programmation en C : types de données, pointeurs, structures, fichiers " +
//       "et programmation modulaire avec compilation séparée.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_1","TIC131","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_1","TIC131"),
//     id_module: "mod_fond",
//     id_semestre: "sem_1_l1_tic_ebolowa",
//   });
//   await set("ues", "TIC141", {
//     code_ue: "TIC141",
//     nom_ue: "Algèbre 1",
//     semestre: "Semestre 1",
//     description:
//       "Algèbre linéaire appliquée à l'informatique : matrices, déterminants, " +
//       "systèmes d'équations linéaires et espaces vectoriels.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_1","TIC141","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_1","TIC141"),
//     id_module: "mod_fond",
//     id_semestre: "sem_1_l1_tic_ebolowa",
//   });
//   await set("ues", "TIC161", {
//     code_ue: "TIC161",
//     nom_ue: "Formation Bilingue et Éthique",
//     semestre: "Semestre 1",
//     description:
//       "Renforcement des compétences en anglais technique et français académique. " +
//       "Éthique professionnelle et déontologie dans le secteur numérique.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_1","TIC161","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_1","TIC161"),
//     id_module: "mod_comp",
//     id_semestre: "sem_1_l1_tic_ebolowa",
//   });
//   await set("ues", "TIC171", {
//     code_ue: "TIC171",
//     nom_ue: "Probabilités et Statistiques",
//     semestre: "Semestre 1",
//     description:
//       "Espaces de probabilité, variables aléatoires discrètes et continues, " +
//       "lois usuelles et introduction aux tests statistiques.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_1","TIC171","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_1","TIC171"),
//     id_module: "mod_comp",
//     id_semestre: "sem_1_l1_tic_ebolowa",
//   });

//   // ═══════════════════════════════════════════════════════════
//   //  TIC LICENCE 1 — SEMESTRE 2
//   // ═══════════════════════════════════════════════════════════
//   await set("ues", "TIC112", {
//     code_ue: "TIC112",
//     nom_ue: "Sécurité des Systèmes d'Information",
//     semestre: "Semestre 2",
//     description:
//       "Principes de sécurité informatique : confidentialité, intégrité, disponibilité, " +
//       "cryptographie de base, menaces et bonnes pratiques de sécurité.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_2","TIC112","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_2","TIC112"),
//     id_module: "mod_fond",
//     id_semestre: "sem_2_l1_tic_ebolowa",
//   });
//   await set("ues", "TIC122", {
//     code_ue: "TIC122",
//     nom_ue: "Introduction aux Réseaux Informatiques",
//     semestre: "Semestre 2",
//     description:
//       "Fondamentaux des réseaux : modèle OSI, protocole TCP/IP, adressage IP, " +
//       "équipements réseau et initiation à la configuration.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_2","TIC122","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_2","TIC122"),
//     id_module: "mod_fond",
//     id_semestre: "sem_2_l1_tic_ebolowa",
//   });
//   await set("ues", "TIC132", {
//     code_ue: "TIC132",
//     nom_ue: "Introduction aux Systèmes d'Exploitation",
//     semestre: "Semestre 2",
//     description:
//       "Concepts fondamentaux des OS : gestion des processus, mémoire, " +
//       "système de fichiers. Pratique sous Linux (commandes, scripts shell).",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_2","TIC132","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_2","TIC132"),
//     id_module: "mod_fond",
//     id_semestre: "sem_2_l1_tic_ebolowa",
//   });
//   await set("ues", "TIC142", {
//     code_ue: "TIC142",
//     nom_ue: "Analyse I",
//     semestre: "Semestre 2",
//     description:
//       "Suites numériques, limites, continuité, dérivabilité, " +
//       "développements limités et intégration de Riemann.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_2","TIC142","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_2","TIC142"),
//     id_module: "mod_fond",
//     id_semestre: "sem_2_l1_tic_ebolowa",
//   });
//   await set("ues", "TIC162", {
//     code_ue: "TIC162",
//     nom_ue: "Entrepreneuriat",
//     semestre: "Semestre 2",
//     description:
//       "Culture entrepreneuriale, création d'entreprise, business plan, " +
//       "financement de projets numériques et propriété intellectuelle.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_2","TIC162","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_2","TIC162"),
//     id_module: "mod_comp",
//     id_semestre: "sem_2_l1_tic_ebolowa",
//   });
//   await set("ues", "TIC172", {
//     code_ue: "TIC172",
//     nom_ue: "Statistique",
//     semestre: "Semestre 2",
//     description:
//       "Statistique descriptive uni et bivariée, régression linéaire simple, " +
//       "introduction aux logiciels de traitement statistique.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_2","TIC172","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_1","SEMESTRE_2","TIC172"),
//     id_module: "mod_comp",
//     id_semestre: "sem_2_l1_tic_ebolowa",
//   });

//   // ═══════════════════════════════════════════════════════════
//   //  TIC LICENCE 2 — SEMESTRE 1
//   // ═══════════════════════════════════════════════════════════
//   await set("ues", "TIC213", {
//     code_ue: "TIC213",
//     nom_ue: "Programmation Orientée Objet",
//     semestre: "Semestre 1",
//     description:
//       "Concepts de la POO : classes, objets, héritage, polymorphisme, " +
//       "encapsulation et patrons de conception. Pratique en Java ou Python.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_1","TIC213","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_1","TIC213"),
//     id_module: "mod_fond",
//     id_semestre: "sem_1_l2_tic_ebolowa",
//   });
//   await set("ues", "TIC223", {
//     code_ue: "TIC223",
//     nom_ue: "Architecture des Ordinateurs",
//     semestre: "Semestre 1",
//     description:
//       "Organisation interne d'un ordinateur : processeur, mémoire, bus, " +
//       "représentation binaire, assembleur et pipeline d'instructions.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_1","TIC223","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_1","TIC223"),
//     id_module: "mod_fond",
//     id_semestre: "sem_1_l2_tic_ebolowa",
//   });
//   await set("ues", "TIC233", {
//     code_ue: "TIC233",
//     nom_ue: "Structures de Données Avancées et Implémentations",
//     semestre: "Semestre 1",
//     description:
//       "Structures de données avancées : arbres binaires, arbres AVL, tas, " +
//       "graphes et algorithmes de parcours. Implémentation en C/C++ ou Java.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_1","TIC233","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_1","TIC233"),
//     id_module: "mod_fond",
//     id_semestre: "sem_1_l2_tic_ebolowa",
//   });
//   await set("ues", "TIC243", {
//     code_ue: "TIC243",
//     nom_ue: "Analyse II",
//     semestre: "Semestre 1",
//     description:
//       "Fonctions de plusieurs variables, intégrales multiples, " +
//       "équations différentielles ordinaires et séries de Fourier.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_1","TIC243","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_1","TIC243"),
//     id_module: "mod_fond",
//     id_semestre: "sem_1_l2_tic_ebolowa",
//   });
//   await set("ues", "TIC263", {
//     code_ue: "TIC263",
//     nom_ue: "Droit du Travail",
//     semestre: "Semestre 1",
//     description:
//       "Contrat de travail, droits et obligations des parties, " +
//       "licenciement, droit syndical et protection sociale au Cameroun.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_1","TIC263","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_1","TIC263"),
//     id_module: "mod_comp",
//     id_semestre: "sem_1_l2_tic_ebolowa",
//   });
//   await set("ues", "TIC273", {
//     code_ue: "TIC273",
//     nom_ue: "Gestion de l'Entreprise",
//     semestre: "Semestre 1",
//     description:
//       "Fonctions de l'entreprise : production, marketing, finance et RH. " +
//       "Management de projet et introduction au système d'information d'entreprise.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_1","TIC273","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_1","TIC273"),
//     id_module: "mod_fond",
//     id_semestre: "sem_1_l2_tic_ebolowa",
//   });

//   // ═══════════════════════════════════════════════════════════
//   //  TIC LICENCE 2 — SEMESTRE 2
//   // ═══════════════════════════════════════════════════════════
//   await set("ues", "TIC214", {
//     code_ue: "TIC214",
//     nom_ue: "Analyse et Conception des Systèmes d'Information",
//     semestre: "Semestre 2",
//     description:
//       "Méthodes d'analyse et de conception : UML (diagrammes de classes, " +
//       "de séquences, de cas d'utilisation), Merise et modélisation des SI.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_2","TIC214","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_2","TIC214"),
//     id_module: "mod_fond",
//     id_semestre: "sem_2_l2_tic_ebolowa",
//   });
//   await set("ues", "TIC224", {
//     code_ue: "TIC224",
//     nom_ue: "Développement Logiciel",
//     semestre: "Semestre 2",
//     description:
//       "Pratiques de développement logiciel professionnel : gestion de versions (Git), " +
//       "tests unitaires, intégration continue et revue de code.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_2","TIC224","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_2","TIC224"),
//     id_module: "mod_fond",
//     id_semestre: "sem_2_l2_tic_ebolowa",
//   });
//   await set("ues", "TIC234", {
//     code_ue: "TIC234",
//     nom_ue: "Architecture des Logiciels",
//     semestre: "Semestre 2",
//     description:
//       "Architectures logicielles : MVC, microservices, SOA, API REST, " +
//       "patrons architecturaux et principes SOLID.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_2","TIC234","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_2","TIC234"),
//     id_module: "mod_fond",
//     id_semestre: "sem_2_l2_tic_ebolowa",
//   });
//   await set("ues", "TIC244", {
//     code_ue: "TIC244",
//     nom_ue: "Génie Logiciel",
//     semestre: "Semestre 2",
//     description:
//       "Cycle de vie du logiciel : spécification, conception, implémentation, " +
//       "test et maintenance. Méthodes agiles (Scrum, Kanban).",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_2","TIC244","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_2","TIC244"),
//     id_module: "mod_fond",
//     id_semestre: "sem_2_l2_tic_ebolowa",
//   });
//   await set("ues", "TIC264", {
//     code_ue: "TIC264",
//     nom_ue: "Projet Tutoré",
//     semestre: "Semestre 2",
//     description:
//       "Réalisation d'un projet informatique encadré : " +
//       "cahier des charges, conception, développement, tests et soutenance.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_2","TIC264","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_2","TIC264"),
//     id_module: "mod_comp",
//     id_semestre: "sem_2_l2_tic_ebolowa",
//   });
//   await set("ues", "TIC274", {
//     code_ue: "TIC274",
//     nom_ue: "Stage",
//     semestre: "Semestre 2",
//     description:
//       "Stage en entreprise ou en laboratoire d'une durée minimale de 4 semaines. " +
//       "Rapport de stage et soutenance devant jury.",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_2","TIC274","defaultImage.png"),
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_2","TIC274"),
//     id_module: "mod_comp",
//     id_semestre: "sem_2_l2_tic_ebolowa",
//   });

//   // ── 10. USERS ─────────────────────────────────────────────
//   console.log("\n📌 users");
//   await set("users", "user_ens001", {
//     nom: "Amadou", prenom: "Ibrahim",
//     email: "amadou.ibrahim@univ-maroua.cm",
//     password: "hashed_password_here",
//     device_id: "",
//     onlinePhoto: "",
//     role: "ENSEIGNANT",
//   });
//   await set("users", "user_etu001", {
//     nom: "Moussa", prenom: "Hamidou",
//     email: "moussa.hamidou@etudiant.cm",
//     password: "hashed_password_here",
//     device_id: "",
//     onlinePhoto: "",
//     role: "ETUDIANT",
//   });

//   // ── 11. ENSEIGNANTS ───────────────────────────────────────
//   console.log("\n📌 enseignants");
//   await set("enseignants", "ens_001", {
//     matricule: "ENS2025001",
//     numero_tel: "+237600000001",
//     specialiter: "Informatique et Réseaux",
//     status: 1,
//     id_user: "user_ens001",
//   });
//   await set("enseignants", "ens_002", {
//     matricule: "ENS2025002",
//     numero_tel: "+237600000002",
//     specialiter: "Mathématiques et Statistiques",
//     status: 1,
//     id_user: "user_ens001",
//   });

//   // ── 12. ETUDIANTS ─────────────────────────────────────────
//   console.log("\n📌 etudiants");
//   await set("etudiants", "etu_001", {
//     matricule: "ETU2025001",
//     id_user: "user_etu001",
//     parcours: {
//       id_universite:  "uni_ebolowa",
//       id_faculte:     "fac_sciences_ebolowa",
//       id_departement: "dept_info_ebolowa",
//       id_filiere:     "fil_tic_ebolowa",
//       id_cycle:       "cyc_licence_tic_ebolowa",
//       id_niveau:      "niv_l2_tic_ebolowa",
//       code_uni:   "universite_Ebolowa",
//       code_fac:   "FS",
//       code_dept:  "DI",
//       code_fil:   "TIC",
//       code_cycle: "LICENCE",
//       code_niveau:"NIVEAU_2",
//       storageFolderRoot: "universite_Ebolowa/FS/DI/TIC/LICENCE/NIVEAU_2",
//     },
//     annee: "2025",
//   });

//   // ── 13. ENREGISTREMENTS ───────────────────────────────────
//   console.log("\n📌 enregistrements");
//   await set("enregistrements", "enreg_001", {
//     id_etudiant: "etu_001",
//     id_niveau: "niv_l2_tic_ebolowa",
//     annee: "2025",
//   });

//   // ── 14. COURS ─────────────────────────────────────────────
//   console.log("\n📌 cours");

//   const c1 = "2025_INF301_ens_001";
//   await set("cours", c1, {
//     id: c1,
//     description: "Cours de Machine Learning — Master 1 IA, Maroua",
//     onlineImagePath: gs("universite_Maroua","FS","DI","IA","MASTER","NIVEAU_1","SEMESTRE_1","INF301","COURS","2025","cover.jpg"),
//     annee: "2025",
//     status: "non certifier",
//     etat: "en cour",
//     code_ue: "INF301",
//     id_enseignant: "ens_001",
//     folderPath: "universite_Maroua/FS/DI/IA/MASTER/NIVEAU_1/SEMESTRE_1/INF301/COURS/2025",
//     folderPathOnline: gs("universite_Maroua","FS","DI","IA","MASTER","NIVEAU_1","SEMESTRE_1","INF301","COURS","2025"),
//     date: admin.firestore.Timestamp.now(),
//   });

//   const c2 = "2023_TIC213_ens_001";
//   await set("cours", c2, {
//     id: c2,
//     description: "Cours de Programmation Orientée Objet — Licence 2 TIC Ebolowa",
//     onlineImagePath: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_1","TIC213","COURS","2023_2024","cover.jpg"),
//     annee: "2023_2024",
//     status: "non certifier",
//     etat: "en cour",
//     code_ue: "TIC213",
//     id_enseignant: "ens_001",
//     folderPath: "universite_Ebolowa/FS/DI/TIC/LICENCE/NIVEAU_2/SEMESTRE_1/TIC213/COURS/2023_2024",
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_1","TIC213","COURS","2023_2024"),
//     date: admin.firestore.Timestamp.now(),
//   });

//   // ── 15. CHAPITRES ─────────────────────────────────────────
//   console.log("\n📌 chapitres");
//   await setSub(`cours/${c1}`, "chapitres", "chap_001", {
//     titre: "Introduction au Machine Learning",
//     id_cours: c1, ordre: 1,
//   });
//   await setSub(`cours/${c1}`, "chapitres", "chap_002", {
//     titre: "Régression Linéaire et Logistique",
//     id_cours: c1, ordre: 2,
//   });
//   await setSub(`cours/${c2}`, "chapitres", "chap_001", {
//     titre: "Classes et Objets en Java",
//     id_cours: c2, ordre: 1,
//   });
//   await setSub(`cours/${c2}`, "chapitres", "chap_002", {
//     titre: "Héritage et Polymorphisme",
//     id_cours: c2, ordre: 2,
//   });

//   // ── 16. FICHIERS CHAPITRES ────────────────────────────────
//   console.log("\n📌 fichiers chapitres");
//   await setSub(`cours/${c1}/chapitres/chap_001`, "fichiers", "fich_001", {
//     id: "fich_001",
//     titre: "Cours intro ML.pdf",
//     session: "2025/2026",
//     path: "universite_Maroua/FS/DI/IA/MASTER/NIVEAU_1/SEMESTRE_1/INF301/COURS/2025/chap_001/intro_ml.pdf",
//     pathOnline: gs("universite_Maroua","FS","DI","IA","MASTER","NIVEAU_1","SEMESTRE_1","INF301","COURS","2025","chap_001","intro_ml.pdf"),
//     description: "Support de cours chapitre 1",
//     status: 1,
//     id_enseignant: "ens_001",
//   });
//   await setSub(`cours/${c2}/chapitres/chap_001`, "fichiers", "fich_001", {
//     id: "fich_001",
//     titre: "POO_Java_Classes.pdf",
//     session: "2023/2024",
//     path: "universite_Ebolowa/FS/DI/TIC/LICENCE/NIVEAU_2/SEMESTRE_1/TIC213/COURS/2023_2024/chap_001/poo_classes.pdf",
//     pathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_1","TIC213","COURS","2023_2024","chap_001","poo_classes.pdf"),
//     description: "Introduction aux classes et objets en Java",
//     status: 1,
//     id_enseignant: "ens_001",
//   });

//   // ── 17. PRESENCES ─────────────────────────────────────────
//   console.log("\n📌 presences");
//   await set("presences", "pres_001", {
//     id_etudiant: "etu_001",
//     id_cours: c1,
//     date: admin.firestore.Timestamp.now(),
//   });

//   // ── 18. EXAMENS ───────────────────────────────────────────
//   console.log("\n📌 examens");
//   await set("examens", "exam_001", {
//     titre: "Contrôle Continu ML",
//     folderPath: "universite_Maroua/FS/DI/IA/MASTER/NIVEAU_1/SEMESTRE_1/INF301/CC/2025",
//     folderPathOnline: gs("universite_Maroua","FS","DI","IA","MASTER","NIVEAU_1","SEMESTRE_1","INF301","CC","2025"),
//     type_examen: "controle continue",
//     code_ue: "INF301",
//     id_enseignant: "ens_001",
//     annee: "2025",
//     description: "Premier contrôle continu du semestre — Machine Learning",
//   });
//   await setSub("examens/exam_001", "fichiers_examens", "fich_exam_001", {
//     id: "fich_exam_001",
//     titre: "Sujet CC ML 2025",
//     status: 1,
//     type_fichier: "documents",
//     annee: "2025",
//     path: "universite_Maroua/FS/DI/IA/MASTER/NIVEAU_1/SEMESTRE_1/INF301/CC/2025/sujet.pdf",
//     pathOnline: gs("universite_Maroua","FS","DI","IA","MASTER","NIVEAU_1","SEMESTRE_1","INF301","CC","2025","sujet.pdf"),
//   });

//   await set("examens", "exam_002", {
//     titre: "Contrôle Continu POO",
//     folderPath: "universite_Ebolowa/FS/DI/TIC/LICENCE/NIVEAU_2/SEMESTRE_1/TIC213/CC/2023_2024",
//     folderPathOnline: gs("universite_Ebolowa","FS","DI","TIC","LICENCE","NIVEAU_2","SEMESTRE_1","TIC213","CC","2023_2024"),
//     type_examen: "controle continue",
//     code_ue: "TIC213",
//     id_enseignant: "ens_001",
//     annee: "2023_2024",
//     description: "Contrôle continu de Programmation Orientée Objet",
//   });

//   // ── 19. FORUMS ────────────────────────────────────────────
//   console.log("\n📌 forums");
//   await set("forums", "forum_001", {
//     titre: "Questions sur la régression linéaire",
//     description: "Forum dédié au chapitre 2 du cours ML",
//     id_cours: c1,
//     id_user: "user_etu001",
//     created_at: admin.firestore.Timestamp.now(),
//     status: "ouvert",
//   });
//   await setSub("forums/forum_001", "messages", "msg_001", {
//     id: "msg_001",
//     contenu: "Comment choisir le taux d'apprentissage en régression ?",
//     id_user: "user_etu001",
//     id_parent: null,
//     created_at: admin.firestore.Timestamp.now(),
//     likes: 0,
//   });
//   await setSub("forums/forum_001", "messages", "msg_002", {
//     id: "msg_002",
//     contenu: "On utilise généralement une validation croisée pour trouver le meilleur taux.",
//     id_user: "user_ens001",
//     id_parent: "msg_001",
//     created_at: admin.firestore.Timestamp.now(),
//     likes: 2,
//   });

//   console.log("\n✅ Seed v3 complet !\n");
// }

// seed().catch((err) => {
//   console.error("❌ Erreur seed :", err);
//   process.exit(1);
// });
