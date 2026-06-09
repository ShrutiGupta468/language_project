import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  File? _image;
  final picker = ImagePicker();

  final _formKey = GlobalKey<FormState>();
  String username = '';
  String email = '';
  String contact = '';
  String language = 'English';
  String password = '';
  String? photoUrl;

  final List<String> languages = ['English', 'Hindi', 'Spanish', 'French'];
  final supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> _loadUserProfile() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    final response =
        await supabase.from('profiles').select().eq('id', userId).maybeSingle();

    if (response != null) {
      setState(() {
        username = response['username'] ?? '';
        email = response['email'] ?? '';
        contact = response['contact'] ?? '';
        language = response['language'] ?? 'English';
        photoUrl = response['photo_url'];
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final userId = supabase.auth.currentUser!.id;
    String? uploadedUrl = photoUrl;

    if (_image != null) {
      final fileExt = _image!.path.split('.').last;
      final filePath = 'avatars/$userId.$fileExt';
      final fileBytes = await _image!.readAsBytes();

      await supabase.storage.from('avatars').uploadBinary(filePath, fileBytes,
          fileOptions: const FileOptions(upsert: true));

      uploadedUrl = supabase.storage.from('avatars').getPublicUrl(filePath);
    }

    await supabase.from('profiles').upsert({
      'id': userId,
      'username': username,
      'email': email,
      'contact': contact,
      'language': language,
      'photo_url': uploadedUrl,
    });

    setState(() => photoUrl = uploadedUrl);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile Updated!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF3E2),
      appBar: AppBar(
        title: const Text("Edit Profile"),
        backgroundColor: const Color(0xFFFFA07A),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Animate(
          effects: [const FadeEffect(), SlideEffect(duration: 600.ms)],
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.orange[100],
                    backgroundImage: _image != null
                        ? FileImage(_image!)
                        : (photoUrl != null
                            ? NetworkImage(photoUrl!) as ImageProvider
                            : null),
                    child: _image == null && photoUrl == null
                        ? const Icon(Icons.camera_alt,
                            size: 40, color: Colors.grey)
                        : null,
                  ),
                ).animate().scale(duration: 400.ms).fadeIn(),
                const SizedBox(height: 20),
                _buildTextField(
                    "Username", Icons.person, (val) => username = val,
                    initialValue: username),
                _buildTextField("Email", Icons.email, (val) => email = val,
                    initialValue: email),
                _buildTextField(
                    "Contact Number", Icons.phone, (val) => contact = val,
                    initialValue: contact),
                _buildDropdown(),
                _buildTextField("Password", Icons.lock, (val) => password = val,
                    obscureText: true),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _saveProfile,
                  icon: const Icon(Icons.save),
                  label: const Text("Save Changes"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFCB653),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 14),
                    textStyle: GoogleFonts.poppins(fontSize: 18),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    elevation: 8,
                    shadowColor: Colors.orangeAccent,
                  ),
                ).animate().shakeX(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, IconData icon, Function(String) onSaved,
      {bool obscureText = false, String? initialValue}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        initialValue: initialValue,
        onChanged: onSaved,
        obscureText: obscureText,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
        validator: (value) =>
            value == null || value.isEmpty ? "Required" : null,
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<String>(
        value: language,
        onChanged: (newLang) {
          if (newLang != null) setState(() => language = newLang);
        },
        items: languages
            .map((lang) => DropdownMenuItem(
                  value: lang,
                  child: Text(lang),
                ))
            .toList(),
        decoration: InputDecoration(
          labelText: "Preferred Language",
          prefixIcon: const Icon(Icons.language),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms);
  }
}
