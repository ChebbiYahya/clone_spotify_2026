import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../controllers/music_controller.dart';
import '../../../models/user_model.dart';

/// Ecran permettant d'ajouter une nouvelle musique.
///
/// Le formulaire envoie :
/// - une image
/// - un fichier audio
/// - les informations textuelles de la musique
class NavAddPage extends StatefulWidget {
  const NavAddPage({super.key, required this.usr});

  final UserModel? usr;

  @override
  State<NavAddPage> createState() => _NavAddPageState();
}

class _NavAddPageState extends State<NavAddPage> {
  /// Controller GetX utilise pour envoyer une nouvelle musique.
  final MusicController controller = Get.put(MusicController());

  late final TextEditingController _titleController;
  late final TextEditingController _artistController;
  late final TextEditingController _descriptionController;
  late final GlobalKey<FormState> _formkey;
  late final ImagePicker _imagePicker;

  String? _selectedImagePath;
  String? _selectedAudioPath;
  String? _selectedAudioName;

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _artistController = TextEditingController();
    _descriptionController = TextEditingController();
    _formkey = GlobalKey<FormState>();
    _imagePicker = ImagePicker();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _artistController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  /// Ouvre la galerie pour choisir une image de couverture.
  Future<void> _pickImage() async {
    final file = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (file == null || !mounted) return;

    setState(() {
      _selectedImagePath = file.path;
    });
  }

  /// Ouvre l'explorateur pour choisir un fichier audio.
  Future<void> _pickAudio() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);

    if (result == null || result.files.isEmpty || !mounted) return;

    final file = result.files.single;

    setState(() {
      _selectedAudioPath = file.path;
      _selectedAudioName = file.name;
    });
  }

  /// Valide le formulaire puis envoie la musique au backend.
  Future<void> _submit() async {
    if (!_formkey.currentState!.validate()) {
      _showMessage("Veuillez remplir tous les champs obligatoires.");
      return;
    }

    if (_selectedImagePath == null) {
      _showMessage("Veuillez choisir une image.");
      return;
    }

    if (_selectedAudioPath == null) {
      _showMessage("Veuillez choisir une musique.");
      return;
    }

    setState(() => _submitting = true);

    // Ici, l'ecran collecte les champs du formulaire
    // et appelle le controller.
    // Le controller se charge ensuite de construire
    // la requete multipart et de parler au backend.
    final result = await controller.createMusic(
      userId: widget.usr!.id!,
      title: _titleController.text.trim(),
      desc: _descriptionController.text.trim(),
      artist: _artistController.text.trim(),
      imageFile: File(_selectedImagePath!),
      musicFile: File(_selectedAudioPath!),
    );

    if (!mounted) return;

    setState(() => _submitting = false);

    if (result['status'] == true) {
      _showMessage("Musique ajoutee avec succes.");
      return;
    }

    _showMessage(result['error'].toString());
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add music',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),
              InkWell(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.withOpacity(0.5)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child:
                      _selectedImagePath != null
                          ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(
                              File(_selectedImagePath!),
                              fit: BoxFit.cover,
                            ),
                          )
                          : const Center(
                            child: Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 30,
                            ),
                          ),
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickAudio,
                child: Container(
                  height: 70,
                  padding: const EdgeInsets.all(7),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.withOpacity(0.5)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child:
                      _selectedAudioName != null
                          ? Text(
                            'Audio selected: $_selectedAudioName',
                            style: Theme.of(context).textTheme.bodyMedium,
                          )
                          : const Center(
                            child: Icon(Icons.library_music, size: 30),
                          ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: RequiredValidator(errorText: "* Required").call,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _artistController,
                decoration: const InputDecoration(labelText: 'Artist'),
                validator: RequiredValidator(errorText: "* Required").call,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 4,
                validator: RequiredValidator(errorText: "* Required").call,
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: _submitting ? null : _submit,
                icon:
                    _submitting
                        ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : const Icon(Icons.add),
                label: Text(_submitting ? 'Envoi...' : 'Add music'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
