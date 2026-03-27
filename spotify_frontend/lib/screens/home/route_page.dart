import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:jwt_decoder/jwt_decoder.dart';


import '../../controllers/auth_controller.dart';
import '../../models/user_model.dart';
import '../../utils/constants/colors.dart';
import 'nav_pages/nav_add_page.dart';
import 'nav_pages/nav_home_page.dart';
import 'nav_pages/nav_library_page.dart';
import 'nav_pages/nav_profile_page.dart';

/// Ecran racine apres connexion.
///
/// Cet ecran :
/// - decode le token
/// - recupere l'utilisateur
/// - construit les pages de navigation
class RoutePages extends StatefulWidget {
  const RoutePages({super.key, required this.token});

  final String token;

  @override
  State<RoutePages> createState() => _RoutePagesState();
}

class _RoutePagesState extends State<RoutePages> {
  /// `Get.put` enregistre `AuthController` dans GetX.
  /// Ici on en a besoin pour recuperer les informations utilisateur
  /// apres avoir decode le token.
  final AuthController controller = Get.put(AuthController());

  UserModel? usr;
  String? userId;

  int _selectedIndex = 0;
  List<Widget> _pages = [];
  bool _isLoadingUser = true;

  /// Charge les informations utilisateur a partir du token JWT.
  Future<void> initializeUser() async {
    try {
      // Le token contient l'identifiant utilisateur.
      // On le decode d'abord...
      final jwtDecodedToken = JwtDecoder.decode(widget.token);
      userId = jwtDecodedToken['_id'];

      // ...puis on appelle le controller pour recuperer
      // les vraies informations utilisateur depuis l'API.
      final user = await controller.getUserByIdController(userId!);

      if (!mounted) return;

      if (user != null) {
        setState(() {
          // Une fois l'utilisateur charge,
          // on peut construire les pages qui ont besoin de `usr`.
          usr = user;
          _pages = [
            NavHomePage(usr: usr),
            NavAddPage(usr: usr),
            NavLibraryPage(usr: usr),
            NavProfilePage(usr: usr),
          ];
          _isLoadingUser = false;
        });
      } else {
        setState(() {
          _isLoadingUser = false;
        });
      }
    } catch (e) {
      print("Error initializing user: $e");
      if (!mounted) return;
      setState(() {
        _isLoadingUser = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    initializeUser();
  }

  @override
  void dispose() {
    _pages.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: SvgPicture.asset("assets/images/logo-spotify.svg", height: 30),
        ),
        bottomNavigationBar:
            _isLoadingUser || _pages.isEmpty
                ? null
                : Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 5,
                  ),
                  child: GNav(
                    gap: 10,
                    padding: const EdgeInsets.all(12),
                    activeColor: TColors.primary,
                    duration: const Duration(milliseconds: 600),
                    onTabChange: (value) {
                      setState(() {
                        _selectedIndex = value;
                      });
                    },
                    tabs: const [
                      GButton(icon: Icons.home_rounded, text: "Home"),
                      GButton(icon: Icons.add, text: "Add"),
                      GButton(
                        icon: Icons.library_music_outlined,
                        text: "Library",
                      ),
                      GButton(
                        icon: Icons.person_outline_rounded,
                        text: "Profile",
                      ),
                    ],
                  ),
                ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoadingUser) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_pages.isEmpty) {
      return const Center(
        child: Text("Impossible de charger les informations utilisateur."),
      );
    }

    return _pages[_selectedIndex];
  }
}
