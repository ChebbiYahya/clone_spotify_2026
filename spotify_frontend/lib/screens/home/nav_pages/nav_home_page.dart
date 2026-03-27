import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/music_controller.dart';
import '../../../models/music_model.dart';
import '../../../models/music_model_static.dart';
import '../../../models/user_model.dart';
import '../components/music_component.dart';
import '../components/music_trending_component.dart';

/// Ecran principal de l'accueil.
///
/// On y affiche :
/// - les musiques chargees depuis l'API
/// - des listes statiques pour enrichir la demonstration
class NavHomePage extends StatefulWidget {
  const NavHomePage({super.key, required this.usr});

  final UserModel? usr;

  @override
  State<NavHomePage> createState() => _NavHomePageState();
}

class _NavHomePageState extends State<NavHomePage> {
  /// On recupere le controller de musique via GetX.
  /// L'ecran reste ainsi concentre sur l'affichage,
  /// pendant que le controller gere la logique API.
  final MusicController controller = Get.put(MusicController());

  late final String userId;
  late Future<List<MusicModel>> _musicFuture;

  @override
  void initState() {
    super.initState();
    userId = widget.usr!.id!;

    // Appel du controller pour preparer le chargement
    // des musiques de cet utilisateur.
    _musicFuture = controller.getMusicList(userId);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
      width: double.infinity,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  "Made for you",
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.replay_rounded),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.settings_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 150,
              child: FutureBuilder<List<MusicModel>>(
                // Le FutureBuilder attend le resultat du controller.
                // Pendant ce temps, l'ecran peut afficher un loader.
                future: _musicFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text(
                        "Aucune musique disponible.\nAjoutez une nouvelle musique.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }

                  final musics = snapshot.data!;

                  return ListView.builder(
                    itemCount: musics.length,
                    scrollDirection: Axis.horizontal,
                    itemBuilder:
                        (context, index) =>
                            MusicComponent(musicModel: musics[index]),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 150,
              child: ListView.builder(
                itemCount: musicList2.length,
                scrollDirection: Axis.horizontal,
                itemBuilder:
                    (context, index) =>
                        MusicTrendingComponent(musicModel: musicList2[index]),
              ),
            ),
            Text(
              "Trending now",
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            ListView.builder(
              itemCount: trendingList.length,
              scrollDirection: Axis.vertical,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder:
                  (context, index) =>
                      MusicTrendingComponent(musicModel: trendingList[index]),
            ),
          ],
        ),
      ),
    );
  }
}
