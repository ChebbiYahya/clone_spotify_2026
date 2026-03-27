import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:just_audio/just_audio.dart';
import 'package:readmore/readmore.dart';

import '../../models/music_model.dart';
import '../../utils/constants/api_constant.dart';
import '../../utils/constants/colors.dart';

/// Ecran de detail d'une musique venant du backend.
///
/// Cet ecran affiche :
/// - l'image
/// - les informations textuelles
/// - les commandes de lecture audio
class Detailpage extends StatefulWidget {
  const Detailpage({super.key, required this.musicModel});

  final MusicModel musicModel;

  @override
  State<Detailpage> createState() => _DetailpageState();
}

class _DetailpageState extends State<Detailpage> {
  late final AudioPlayer _audioPlayer;

  StreamSubscription<bool>? _playingSubscription;
  bool _isPlaying = false;
  bool _isLoadingAudio = true;

  @override
  void initState() {
    super.initState();
    // Initialisation de l’audio player
    _audioPlayer = AudioPlayer();

    // Lancement du chargement de l’audio de manière asynchrone
    // sans bloquer le thread principal (UI reste fluide)
    // "unawaited" permet d’ignorer le Future sans warning
    unawaited(_loadTrack());
  }

  /// Charge la piste distante depuis l'URL du backend.
  Future<void> _loadTrack() async {
    try {
      //  Construction de l’URL complète du média audio
      final media = url + widget.musicModel.musicURL!;

      //  Chargement de l’audio dans le player
      await _audioPlayer.setUrl(media);

      //  Écoute en temps réel de l’état lecture (play / pause)
      _playingSubscription = _audioPlayer.playingStream.listen((isPlaying) {
        //  Vérifie que le widget est toujours actif avant setState
        if (!mounted) return;

        //  Mise à jour de l’état local (_isPlaying)
        setState(() => _isPlaying = isPlaying);
      });
    } catch (e) {
      // Gestion des erreurs lors du chargement audio
      debugPrint('Erreur chargement audio: $e');
    } finally {
      // Désactivation du loader une fois le processus terminé
      // (succès ou erreur)
      if (mounted) {
        setState(() => _isLoadingAudio = false);
      }
    }
  }

  /// Bascule entre lecture et pause.
  Future<void> _togglePlayPause() async {
    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        await _audioPlayer.play();
      }
    } catch (e) {
      debugPrint('Erreur lecture audio: $e');
    }
  }

  @override
  void dispose() {
    _playingSubscription?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: SvgPicture.asset("assets/images/logo-spotify.svg", height: 30),
        ),
        body: Padding(
          padding: const EdgeInsets.all(10),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: widget.musicModel.id!,
                  child: Image.network(
                    '$url/${widget.musicModel.imageURL}',
                    width: double.infinity,
                    fit: BoxFit.fill,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const SizedBox(
                        height: 250,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox(
                        height: 250,
                        child: Center(
                          child: Icon(Icons.broken_image, size: 50),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.musicModel.title!,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  widget.musicModel.artist!,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(CupertinoIcons.heart),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(CupertinoIcons.download_circle),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(CupertinoIcons.ellipsis_vertical),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        CupertinoIcons.add_circled,
                        color: TColors.primary,
                      ),
                    ),
                    IconButton(
                      onPressed: _isLoadingAudio ? null : _togglePlayPause,
                      icon:
                          _isLoadingAudio
                              ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                              : Icon(
                                _isPlaying
                                    ? CupertinoIcons.pause_rectangle
                                    : CupertinoIcons.play_rectangle,
                                color: TColors.primary,
                              ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ReadMoreText(
                  widget.musicModel.desc!,
                  trimMode: TrimMode.Line,
                  trimLines: 4,
                  style: Theme.of(context).textTheme.bodyMedium,
                  colorClickableText: TColors.primary,
                  trimCollapsedText: 'Show more',
                  trimExpandedText: 'Show less',
                  moreStyle: Theme.of(
                    context,
                  ).textTheme.bodyMedium!.copyWith(color: TColors.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
