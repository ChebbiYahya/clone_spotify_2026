import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../models/music_model.dart';
import '../../../utils/constants/api_constant.dart';
import '../detail_page.dart';

/// Carte d'affichage d'une musique venant du backend.
///
/// Ce composant est reutilisable dans les listes horizontales.
class MusicComponent extends StatelessWidget {
  const MusicComponent({super.key, required this.musicModel});

  final MusicModel musicModel;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (context) => Detailpage(musicModel: musicModel),
          ),
        );
      },
      child: Container(
        width: 100,
        margin: const EdgeInsets.all(5),
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Column(
          children: [
            Expanded(
              child: Hero(
                tag: musicModel.id!,
                child: Image.network(
                  '$url/${musicModel.imageURL!}',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Text(
              musicModel.title!,
              maxLines: 1,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              musicModel.artist!,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ],
        ),
      ),
    );
  }
}
