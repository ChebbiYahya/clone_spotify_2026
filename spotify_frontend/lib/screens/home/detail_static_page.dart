import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:just_audio/just_audio.dart';
import 'package:readmore/readmore.dart';
import '../../models/music_model_static.dart';
import '../../utils/constants/colors.dart';

/// Ecran de detail pour une musique statique.
///
/// Ce fichier suit la meme logique que `detail_page.dart`
/// mais avec une source audio locale dans les assets.
class DetailStaticPage extends StatefulWidget {
  const DetailStaticPage({super.key, required this.musicModel});

  final MusicModelStatic musicModel;

  @override
  State<DetailStaticPage> createState() => _DetailStaticPageState();
}

class _DetailStaticPageState extends State<DetailStaticPage> {
  late final AudioPlayer _audioPlayer;

  StreamSubscription<bool>? _playingSubscription;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    unawaited(_loadTrack());
  }

  /// Charge le fichier audio local depuis les assets.
  Future<void> _loadTrack() async {
    await _audioPlayer.setAsset(widget.musicModel.music);

    _playingSubscription = _audioPlayer.playingStream.listen((isPlaying) {
      if (!mounted) return;
      setState(() => _isPlaying = isPlaying);
    });
  }

  /// Change l'etat de lecture de la musique.
  Future<void> _togglePlayPause() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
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
                  tag: widget.musicModel.id,
                  child: Image.asset(
                    widget.musicModel.photo,
                    width: double.infinity,
                    fit: BoxFit.fill,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.musicModel.title,
                  style: Theme.of(context).textTheme.titleSmall,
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
                      onPressed: _togglePlayPause,
                      icon: Icon(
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
                  widget.musicModel.description,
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
