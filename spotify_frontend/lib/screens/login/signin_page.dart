import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../controllers/auth_controller.dart';
import '../../models/user_model.dart';
import '../../utils/constants/colors.dart';
import '../home/route_page.dart';
import 'signup_page.dart';

/// Ecran de connexion.
///
/// Son role est de :
/// - recuperer les informations saisies
/// - les valider
/// - appeler le `AuthController`
/// - rediriger l'utilisateur si la connexion reussit
class SigninPage extends StatefulWidget {
  const SigninPage({super.key});

  @override
  State<SigninPage> createState() => _SigninPageState();
}

class _SigninPageState extends State<SigninPage> {
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final GlobalKey<FormState> _formkey;

  bool _passwordInvisible = true;

  /// `Get.put(AuthController())` dit a GetX :
  /// "cree cette instance si elle n'existe pas encore
  /// et enregistre-la pour pouvoir la reutiliser ailleurs".
  ///
  /// Ensuite, on peut appeler les methodes du controller
  /// sans recréer sa logique dans l'ecran.
  final AuthController controller = Get.put(AuthController());

  late SharedPreferences prefs;

  /// Initialise l'acces au stockage local.
  Future<void> initSharedPref() async {
    prefs = await SharedPreferences.getInstance();
  }

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _formkey = GlobalKey<FormState>();
    initSharedPref();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    controller.dispose();
    super.dispose();
  }

  /// Lance le processus de connexion apres validation du formulaire.
  Future<void> _submitSignin() async {
    if (!_formkey.currentState!.validate()) {
      _showMessage('Veuillez remplir correctement tous les champs.');
      return;
    }

    final user = UserModel(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    // Appel direct du controller :
    // l'ecran envoie les donnees du formulaire,
    // le controller fait la requete API,
    // puis il renvoie un resultat simple a exploiter.
    final result = await controller.signinController(user);

    if (result['status'] == true) {
      final mytoken = result['token'];
      await prefs.setString('token', mytoken);
      
      // Tu arrêtes la fonction si le widget n’existe plus
      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => RoutePages(token: mytoken)),
        (Route<dynamic> route) => false,
      );
      return;
    }

    _showMessage(result['error'] ?? 'Echec de connexion');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: SvgPicture.asset("assets/images/logo-spotify.svg", height: 30),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Form(
              key: _formkey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset("assets/images/logo-spotify.svg"),
                  const SizedBox(height: 10),
                  Text(
                    "Welcome back ! Glad to see you, Again!",
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _emailController,
                    maxLines: 1,
                    decoration: const InputDecoration(
                      labelText: "Enter your email",
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator:
                        MultiValidator([
                          RequiredValidator(errorText: "* Required"),
                          EmailValidator(
                            errorText: "Please enter a valid email address",
                          ),
                        ]).call,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _passwordController,
                    maxLines: 1,
                    obscureText: _passwordInvisible,
                    decoration: InputDecoration(
                      labelText: "Enter your password",
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _passwordInvisible = !_passwordInvisible;
                          });
                        },
                        icon: Icon(
                          _passwordInvisible
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),
                    validator:
                        MultiValidator([
                          RequiredValidator(errorText: "* Required"),
                          MinLengthValidator(
                            6,
                            errorText:
                                "Password must be at least 6 characters.",
                          ),
                          MaxLengthValidator(
                            15,
                            errorText:
                                "Password must not exceed 15 characters.",
                          ),
                        ]).call,
                  ),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: TextButton(
                      onPressed: () {},
                      child: const Text("Forget password"),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _submitSignin,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text("Sign in"),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignupPage(),
                          ),
                        );
                      },
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: Theme.of(context).textTheme.bodyMedium,
                          children: const [
                            TextSpan(text: "Don't have an account? "),
                            TextSpan(
                              text: "Register! ",
                              style: TextStyle(color: TColors.primary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
