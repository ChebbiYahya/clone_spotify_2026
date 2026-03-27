import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../models/music_model_static.dart';
import '../detail_static_page.dart';

/// Carte d'affichage pour une musique statique.
class MusicTrendingComponent extends StatelessWidget {
  const MusicTrendingComponent({super.key, required this.musicModel});

  final MusicModelStatic musicModel;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (context) => DetailStaticPage(musicModel: musicModel),
          ),
        );
      },
      child: Container(
        height: 500,
        margin: const EdgeInsets.all(5),
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Column(
          children: [
            Expanded(
              child: Hero(
                tag: musicModel.id,
                child: Image.asset(musicModel.photo, fit: BoxFit.cover),
              ),
            ),
            Text(
              musicModel.artist,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              musicModel.title,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ],
        ),
      ),
    );
  }
}
