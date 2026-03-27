import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_intl_phone_field/flutter_intl_phone_field.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../controllers/auth_controller.dart';
import '../../../models/user_model.dart';
import '../../login/signin_page.dart';

/// Ecran de profil utilisateur.
///
/// Il permet :
/// - d'afficher les informations principales
/// - de modifier le nom et le telephone
/// - de se deconnecter
class NavProfilePage extends StatefulWidget {
  const NavProfilePage({super.key, required this.usr});

  final UserModel? usr;

  @override
  State<NavProfilePage> createState() => _NavProfilePageState();
}

class _NavProfilePageState extends State<NavProfilePage> {
  late final GlobalKey<FormState> _formkey;
  late final TextEditingController _nomController;
  late final TextEditingController _phoneController;

  /// Controller GetX utilise ici pour modifier le profil.
  final AuthController controller = Get.put(AuthController());
  late SharedPreferences prefs;

  Future<void> initSharedPref() async {
    prefs = await SharedPreferences.getInstance();
  }

  @override
  void initState() {
    super.initState();
    _formkey = GlobalKey<FormState>();
    _nomController = TextEditingController(text: widget.usr?.nom ?? '');
    _phoneController = TextEditingController(text: widget.usr?.phone ?? '');
    initSharedPref();
  }

  @override
  void dispose() {
    _nomController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
    if (!_formkey.currentState!.validate()) {
      _showMessage('Veuillez corriger les champs du formulaire.');
      return;
    }

    // L'ecran envoie les nouvelles valeurs au controller.
    // Le controller effectue ensuite la requete PUT vers l'API.
    final result = await controller.updateUserByIdController(
      widget.usr!.id!,
      _nomController.text.trim(),
      _phoneController.text.trim(),
    );
    // Tu arrêtes la fonction si le widget n’existe plus
    // sécurité après un await pour éviter d’utiliser un widget détruit
    if (!context.mounted) return;

    _showMessage(result["message"]);
  }

  Future<void> _logout() async {
    await prefs.remove('token');

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      CupertinoPageRoute(builder: (context) => const SigninPage()),
      (route) => false,
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
      width: double.infinity,
      child: SingleChildScrollView(
        child: Form(
          key: _formkey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 50,
                backgroundImage: AssetImage("assets/images/user_image.jpg"),
              ),
              const SizedBox(height: 30),
              TextFormField(
                autovalidateMode: AutovalidateMode.onUserInteraction,
                controller: _nomController,
                maxLines: 1,
                decoration: const InputDecoration(
                  labelText: "Nom",
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator:
                    MultiValidator([
                      RequiredValidator(
                        errorText: "* Veuillez saisir votre nom",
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
                validator: (phone) {
                  if (phone == null || phone.number.trim().isEmpty) {
                    return "* Veuillez saisir votre numero telephone";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: _updateProfile,
                child: const Text("Modifier mon profil"),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: _logout,
                child: const Text("Deconnecter"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
