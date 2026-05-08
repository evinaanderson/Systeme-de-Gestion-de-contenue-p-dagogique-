class Validators {
  static String? validateEmail(String value) {
    if (value.isEmpty) {
      return "Veuillez entrer votre email";
    }

    final emailRegex = RegExp(
      r'^[^@]+@[^@]+\.[^@]+',
    );

    if (!emailRegex.hasMatch(value)) {
      return "Email invalide";
    }

    return null;
  }

  static String? validatePassword(String value) {
    if (value.isEmpty) {
      return "Veuillez entrer un mot de passe";
    }

    if (value.length < 8) {
      return "Le mot de passe doit contenir au moins 8 caractères";
    }

    final regex = RegExp(
      r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[@$!%*#?&]).+$',
    );

    if (!regex.hasMatch(value)) {
      return "Le mot de passe doit contenir lettres, chiffres et symboles";
    }

    return null;
  }

  static String? validateMatricule(String value) {
    if (value.isEmpty) {
      return "Veuillez entrer un matricule";
    }

    return null;
  }

  static String? validateName(String value) {
    if (value.isEmpty) {
      return "Veuillez entrer votre nom";
    }

    return null;
  }
}