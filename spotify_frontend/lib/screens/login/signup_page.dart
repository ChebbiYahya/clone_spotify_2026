import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_intl_phone_field/flutter_intl_phone_field.dart';
import 'package:flutter_svg/svg.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../controllers/auth_controller.dart';
import '../../models/user_model.dart';
import '../../utils/constants/colors.dart';
import '../home/route_page.dart';
import 'signin_page.dart';

/// Ecran d'inscription.
///
/// Cet ecran collecte les informations de l'utilisateur,
/// cree le compte via le controller puis connecte automatiquement
/// l'utilisateur si l'inscription se passe bien.
class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _phoneController;
  late final GlobalKey<FormState> _formkey;

  bool _passwordInvisible = true;

  /// Meme principe que dans `SigninPage`.
  /// On enregistre le controller dans GetX pour reutiliser
  /// la logique d'authentification sans la dupliquer.
  final AuthController controller = Get.put(AuthController());
  late SharedPreferences prefs;

  Future<void> initSharedPref() async {
    prefs = await SharedPreferences.getInstance();
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _phoneController = TextEditingController();
    _formkey = GlobalKey<FormState>();
    initSharedPref();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    controller.dispose();
    super.dispose();
  }

  /// Execute le parcours complet d'inscription.
  Future<void> _submitSignup() async {
    if (!_formkey.currentState!.validate()) {
      _showMessage('Veuillez remplir correctement tous les champs.');
      return;
    }

    final user = UserModel(
      nom: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    // 1. Appel du controller pour l'inscription.
    final resultSignUp = await controller.signupController(user);

    if (resultSignUp['status'] != true) {
      _showMessage(resultSignUp['error'] ?? 'Registration failed');
      return;
    }

    // 2. Si l'inscription reussit, on reutilise le meme controller
    // pour connecter automatiquement l'utilisateur.
    final resultSignIn = await controller.signinController(user);

    if (resultSignIn['status'] == true) {
      final mytoken = resultSignIn['token'];
      await prefs.setString('token', mytoken);

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        CupertinoPageRoute(builder: (context) => RoutePages(token: mytoken)),
        (route) => false,
      );
    }

    _showMessage(resultSignUp['success'] ?? 'Registration successful');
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
                    "Hello! Register to get started",
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nameController,
                    maxLines: 1,
                    decoration: const InputDecoration(
                      labelText: "Enter your name",
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator:
                        MultiValidator([
                          RequiredValidator(errorText: "* Required"),
                        ]).call,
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
                  const SizedBox(height: 10),
                  IntlPhoneField(
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Numero telephone',
                    ),
                    initialCountryCode: 'TN',
                    onChanged: (phone) {},
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _submitSignup,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text("Sign up"),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SigninPage(),
                          ),
                        );
                      },
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: Theme.of(context).textTheme.bodyMedium,
                          children: const [
                            TextSpan(text: "Already have an account? "),
                            TextSpan(
                              text: "Login! ",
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
