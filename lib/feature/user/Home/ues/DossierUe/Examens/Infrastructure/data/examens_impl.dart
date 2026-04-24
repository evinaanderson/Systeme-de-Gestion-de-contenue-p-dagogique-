import 'package:sgcp/feature/user/Home/ues/DossierUe/Examens/Domainr/Entite/examens_Entiter.dart';
import 'package:sgcp/feature/user/Home/ues/DossierUe/Examens/Domainr/Entite/type_evaluation_enum.dart';
import 'package:sgcp/feature/user/Home/ues/DossierUe/Examens/Domainr/Repositories/examen_repositories.dart';

class ExamensGetAllImpl implements ExamensGetAllRepositories {
  @override
  Future<List<ExamensEntiter>> getAllExamensCC() async {
    return [
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.CC
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.CC
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.CC
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.CC
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.CC
      ),
      ExamensEntiter(
        libelle: '1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.CC
      ),
    ];
  }

  @override
  Future<List<ExamensEntiter>> getAllExamensSN() async {
    return [
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.SN
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.SN
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.SN
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.SN
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.SN
      ),
      ExamensEntiter(
        libelle: '1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.SN
      ),
    ];
  }

  @override
  Future<List<ExamensEntiter>> getAllExamensSR() async {
    return [
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.SR,
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.SR,
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.SR,
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.SR,
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.SR,
      ),
      ExamensEntiter(
        libelle: '1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.SR,
      ),
    ];
  }

  @override
  Future<List<ExamensEntiter>> getAllExamensTP() async {
    return [
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.TP,
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.TP,
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.TP,
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.TP,
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.TP,
      ),
      ExamensEntiter(
        libelle: '1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.TP,
      ),
    ];
  }

  @override
  Future<List<ExamensEntiter>> getAllExamensR() async {
    return [
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.R,
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.R,
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.R,
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.R,
      ),
      ExamensEntiter(
        libelle: 'Chapitre 1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.R,
      ),
      ExamensEntiter(
        libelle: '1',
        date: DateTime(2006,1,16),
        description: "Une description sur le ExamensEntiter",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folder: "nom",
        idUe: 4,
        type: TypeEvaluationEnum.R,
      ),
    ];
  }
}

class ExamensAddImpl implements ExamensAddRepositories {
  @override
  Future<bool> examensAddExamens(List<String> chamts) async {
    return true;
  }
}

class ExamensDeleteImpl implements ExamensDeleteRepositories {
  @override
  Future<bool> examensDeleteExamens(ExamensEntiter Examens)async {
    return true;
  }
}

class ExamensUpdateImpl implements ExamensUpdateRepositories {
  @override
  Future<bool> examensUpdateExamens(ExamensEntiter Examens) async{
    return true;
  }
}

class ExamensOpenImpl implements ExamensOpenRepositories {
  @override
  Future<bool> examensOpenExamens(ExamensEntiter Examens) async{
    return true;
  }
}

class ExamensExportImpl implements ExamensExportRepositories {
  @override
  Future<bool> examensExportExamens(ExamensEntiter Examens) async {
    return true;
  }
}
