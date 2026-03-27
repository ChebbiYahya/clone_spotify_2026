/// Modele principal d'une musique venant du backend.
///
/// Cette classe sert a transporter les donnees entre :
/// - le backend
/// - le controller
/// - les ecrans
class MusicModel {
  String? id;
  String? userId;
  String? title;
  String? artist;
  String? desc;
  String? imageURL;
  String? musicURL;

  MusicModel({
    this.id,
    this.userId,
    this.title,
    this.desc,
    this.artist,
    this.imageURL,
    this.musicURL,
  });

  /// Cree une musique a partir du JSON renvoye par l'API.
  factory MusicModel.fromJson(Map<String, dynamic> json) => MusicModel(
    id: json["_id"],
    userId: json["userId"],
    title: json["title"],
    desc: json["desc"],
    artist: json["artist"],
    imageURL: json["imageURL"],
    musicURL: json["musicURL"],
  );

  /// Convertit l'objet en JSON.
  ///
  /// Remarque :
  /// lors de la creation avec image et audio, on n'utilise pas ce `toJson`
  /// car l'envoi se fait avec une requete multipart.
  Map<String, dynamic> toJson() => {
    "id": id,
    "userId": userId,
    "title": title,
    "desc": desc,
    "artist": artist,
    "image": imageURL,
    "musicURL": musicURL,
  };
}
