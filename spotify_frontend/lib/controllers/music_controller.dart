import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../models/music_model.dart';
import '../utils/constants/api_constant.dart';

/// Comme `AuthController`, cette classe herite de `GetxController`.
/// Son role est de regrouper toute la logique metier liee aux musiques.
///
/// Avantage :
/// les ecrans `Home` et `Add` restent plus simples a lire,
/// car ils deleguent les appels API a ce controller.
class MusicController extends GetxController {
  /// `Get.find()` permet de recuperer l'instance deja enregistree
  /// du controller quand on en a besoin ailleurs.
  static MusicController get instance => Get.find();

  /// Cree une nouvelle musique sur le backend.
  ///
  /// On envoie dans une requete multipart :
  /// - les champs texte (titre, description, artiste, utilisateur)
  /// - l'image de couverture
  /// - le fichier audio
  Future<Map<String, dynamic>> createMusic({
    required String userId,
    required String title,
    required String desc,
    required String artist,
    required File imageFile,
    required File musicFile,
  }) async {
    try {
      // Cette methode est appelee depuis `NavAddPage`.
      // L'ecran prepare les informations saisies,
      // puis le controller construit la requete HTTP.
      final request = http.MultipartRequest('POST', Uri.parse(storeMusic));

      // 1. Ajout des champs texte.
      request.fields['userId'] = userId;
      request.fields['title'] = title;
      request.fields['desc'] = desc;
      request.fields['artist'] = artist;

      // 2. Ajout de l'image.
      final imageMimeType = lookupMimeType(imageFile.path) ?? 'image/jpeg';
      final imageMimeParts = imageMimeType.split('/');

      final imageMultipart = await http.MultipartFile.fromPath(
        'image',
        imageFile.path,
        contentType: MediaType(imageMimeParts[0], imageMimeParts[1]),
      );

      request.files.add(imageMultipart);

      // 3. Ajout du fichier audio.
      final musicMimeType = lookupMimeType(musicFile.path) ?? 'audio/mpeg';
      final musicMimeParts = musicMimeType.split('/');

      final musicMultipart = await http.MultipartFile.fromPath(
        'musicURL',
        musicFile.path,
        contentType: MediaType(musicMimeParts[0], musicMimeParts[1]),
      );

      request.files.add(musicMultipart);

      // 4. Envoi et lecture de la reponse.
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse['status'] == true) {
        return {
          "status": true,
          "message": jsonResponse['message'] ?? "Musique ajoutee avec succes",
          "data":
              jsonResponse['success'] != null
                  ? MusicModel.fromJson(jsonResponse['success'])
                  : null,
        };
      }

      return {
        "status": false,
        "error": jsonResponse['message'] ?? "Echec de creation de la musique",
      };
    } catch (e) {
      return {
        "status": false,
        "error": e.toString(),
      };
    }
  }

  /// Recupere toutes les musiques appartenant a un utilisateur.
  Future<List<MusicModel>> getMusicList(String userId) async {
    try {
      // Cette methode est appelee dans `NavHomePage`
      // pour remplir la liste des musiques de l'utilisateur.
      final response = await http.get(
        Uri.parse('$getMusic/$userId'),
        headers: {"Content-Type": "application/json"},
      );

      final jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse['status'] == true) {
        final List data = jsonResponse['success'] ?? [];
        return data.map((music) => MusicModel.fromJson(music)).toList();
      }

      return [];
    } catch (e) {
      print("EXCEPTION getMusicList = $e");
      return [];
    }
  }

  /// Supprime une musique a partir de son identifiant.
  Future<bool> deleteMusic(String id) async {
    try {
      // Cette methode pourra etre appelee depuis un ecran
      // quand on voudra supprimer une musique.
      final response = await http.delete(
        Uri.parse('$deleteMusicItem/$id'),
        headers: {"Content-Type": "application/json"},
      );

      final jsonResponse = jsonDecode(response.body);
      return jsonResponse['status'] == true;
    } catch (e) {
      print("EXCEPTION deleteMusic = $e");
      return false;
    }
  }
}
