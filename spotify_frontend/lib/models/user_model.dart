import 'dart:convert';

/// Convertit une chaine JSON en liste d'utilisateurs.
List<UserModel> userModelFromJson(String str) =>
    List<UserModel>.from(json.decode(str).map((x) => UserModel.fromJson(x)));

/// Convertit une liste d'utilisateurs en chaine JSON.
String userModelToJson(List<UserModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

/// Modele representant un utilisateur de l'application.
class UserModel {
  String? id;
  String? nom;
  String? phone;
  String? email;
  String? password;

  UserModel({this.id, this.nom, this.phone, this.email, this.password});

  /// Transforme l'objet utilisateur en map JSON.
  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "nom": nom,
      "phone": phone,
      "email": email,
      "password": password,
    };
  }

  /// Cree un utilisateur a partir du JSON recu du backend.
  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json["_id"],
    nom: json["nom"],
    phone: json["phone"],
    email: json["email"],
    password: json["password"],
  );
}
