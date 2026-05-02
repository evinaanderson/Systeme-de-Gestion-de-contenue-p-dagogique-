enum TypeEvaluationEnum {
  CC,
  SN,
  SR,
  TP,
  R;

  String getLibelle() {
    switch (this) {
      case TypeEvaluationEnum.CC:
        return "Controle Continue";
      case TypeEvaluationEnum.SN:
        return "Session Normale";
      case TypeEvaluationEnum.SR:
        return "Session Rattrapage";
      case TypeEvaluationEnum.TP:
        return "Travaux Pratique";
      case TypeEvaluationEnum.R:
        return "Rapport de Stage";
    }
  }
}
