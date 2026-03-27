import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../models/user_model.dart';
import '../utils/constants/api_constant.dart';

/// `GetxController` est une classe de base fournie par GetX.
/// Ici, elle nous permet de centraliser la logique metier
/// liee a l'authentification dans une seule classe.
///
/// Idee importante :
/// l'ecran ne doit pas contenir la logique API.
/// L'ecran recupere les valeurs saisies, puis il appelle ce controller.
/// Ce controller parle ensuite avec le backend.
///
/// Dans ce projet, `AuthController` sert donc d'intermediaire entre :
/// - les ecrans de connexion / profil
/// - le modele `UserModel`
/// - l'API distante
class AuthController extends GetxController {
  /// `Get.find()` demande a GetX :
  /// "donne-moi l'instance deja enregistree de AuthController".
  ///
  /// Cela evite de recréer manuellement un controller partout.
  static AuthController get instance => Get.find();

  /// Connecte un utilisateur avec son email et son mot de passe.
  ///
  /// La methode retourne une map pour simplifier le traitement
  /// dans l'interface :
  /// - `status` indique si la connexion a reussi
  /// - `token` contient le JWT si besoin
  /// - `error` contient un message lisible en cas d'echec
  Future<Map<String, dynamic>> signinController(UserModel user) async {
    // Ici, l'ecran envoie un objet `UserModel` au controller.
    // Le controller extrait seulement les champs utiles pour l'API login.
    final requestBody = {
      "email": user.email,
      "password": user.password,
    };

    final response = await http.post(
      Uri.parse(login),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(requestBody),
    );

    final jsonResponse = jsonDecode(response.body);

    if (jsonResponse['status'] == true) {
      return {
        "status": true,
        "success": "Connexion reussie",
        "token": jsonResponse['token'],
      };
    }

    return {
      "status": false,
      "error": jsonResponse['message'] ?? "Echec de connexion",
    };
  }

  /// Inscrit un nouvel utilisateur.
  Future<Map<String, dynamic>> signupController(UserModel user) async {
    // Ici, on envoie l'utilisateur complet car l'API d'inscription
    // attend plus d'informations que la connexion.
    final response = await http.post(
      Uri.parse(register),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(user.toJson()),
    );

    final jsonResponse = jsonDecode(response.body);

    if (jsonResponse['status'] == true) {
      return {
        "status": true,
        "success": "Utilisateur cree avec succes",
      };
    }

    return {
      "status": false,
      "error": jsonResponse['message'] ?? "Echec de l'inscription",
    };
  }

  /// Recupere les informations d'un utilisateur a partir de son identifiant.
  Future<UserModel?> getUserByIdController(String idUser) async {
    // Cette methode est appelee par `RoutePages`
    // apres le decodage du token.
    final getUserByIdUrl = "$getUserById/$idUser";

    final response = await http.get(
      Uri.parse(getUserByIdUrl),
      headers: {
        "Content-Type": "application/json",
        // Ajouter ici le token si le backend le demande.
      },
    );

    if (response.statusCode != 200) {
      return null;
    }

    final jsonResponse = jsonDecode(response.body);

    if (jsonResponse['status'] == true && jsonResponse['success'] != null) {
      return UserModel.fromJson(jsonResponse['success']);
    }

    return null;
  }

  /// Met a jour le profil utilisateur.
  ///
  /// Ici, on modifie seulement le nom et le numero de telephone.
  Future<Map<String, dynamic>> updateUserByIdController(
    String userId,
    String newName,
    String newPhoneNum,
  ) async {
    // Cette methode est appelee par l'ecran de profil.
    // L'ecran envoie les nouvelles valeurs et le controller
    // se charge de la requete HTTP.
    final updateUserByIdUrl = "$updateUserById/$userId";
    final requestBody = {
      "nom": newName,
      "phone": newPhoneNum,
    };

    final response = await http.put(
      Uri.parse(updateUserByIdUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(requestBody),
    );

    final jsonResponse = jsonDecode(response.body);

    if (jsonResponse['status'] == true) {
      return {
        "status": true,
        "message": "Votre profil a ete mis a jour.",
      };
    }

    return {
      "status": false,
      "message": jsonResponse['message'] ?? "Echec de mise a jour",
    };
  }
}
