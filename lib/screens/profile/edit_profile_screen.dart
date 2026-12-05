import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../services/api_service.dart';

class EditProfileScreen extends StatefulWidget {
  final String username;
  final String email;
  final String phone;

  const EditProfileScreen({
    super.key,
    required this.username,
    required this.email,
    required this.phone,
  });

@override
State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
late TextEditingController usernameController;
late TextEditingController emailController;
late TextEditingController phoneController;

bool isLoading = false;

@override
void initState() {
super.initState();

usernameController = TextEditingController(
text: widget.username,
);

emailController = TextEditingController(
text: widget.email,
);

phoneController = TextEditingController(
  text: widget.phone,
);
}

@override
void dispose() {
usernameController.dispose();
emailController.dispose();
phoneController.dispose();
super.dispose();
}

Future<void> saveProfile() async {
if (usernameController.text.trim().isEmpty) {
showMessage('Le nom ne peut pas être vide');
return;
}

if (emailController.text.trim().isEmpty) {
showMessage('L’adresse e-mail ne peut pas être vide');
return;
}

setState(() {
isLoading = true;
});

try {
await ApiService.updateProfile(
username: usernameController.text.trim(),
email: emailController.text.trim(),
phone: phoneController.text.trim(),
);

if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text('Profil mis à jour avec succès'),
),
);

Navigator.pop(context, true);
} catch (e) {
if (!mounted) return;

showMessage(
'Erreur : $e',
);
} finally {
if (mounted) {
setState(() {
isLoading = false;
});
}
}
}

void showMessage(String message) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(message),
),
);
}

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: const Color(0xFFF9F7FF),
appBar: AppBar(
backgroundColor: AppColors.primary,
foregroundColor: Colors.white,
elevation: 0,
title: const Text(
'Modifier le profil',
style: TextStyle(
fontWeight: FontWeight.w700,
),
),
),
body: SingleChildScrollView(
padding: const EdgeInsets.all(20),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text(
'Informations personnelles',
style: TextStyle(
fontSize: 18,
fontWeight: FontWeight.w700,
color: AppColors.textPrimary,
),
),

const SizedBox(height: 25),

TextField(
controller: usernameController,
decoration: InputDecoration(
labelText: 'Nom d’utilisateur',
prefixIcon: const Icon(Icons.person_outline),
filled: true,
fillColor: Colors.white,
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
borderSide: BorderSide.none,
),
),
),

const SizedBox(height: 15),

TextField(
controller: phoneController,
keyboardType: TextInputType.phone,
decoration: InputDecoration(
labelText: 'Numéro de téléphone',
prefixIcon: const Icon(Icons.phone_outlined),
filled: true,
fillColor: Colors.white,
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
borderSide: BorderSide.none,
),
),
),

const SizedBox(height: 15),

TextField(
controller: emailController,
keyboardType: TextInputType.emailAddress,
decoration: InputDecoration(
labelText: 'Adresse e-mail',
prefixIcon: const Icon(Icons.email_outlined),
filled: true,
fillColor: Colors.white,
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
borderSide: BorderSide.none,
),
),
),

const SizedBox(height: 30),

SizedBox(
width: double.infinity,
height: 52,
child: ElevatedButton(
onPressed: isLoading ? null : saveProfile,
style: ElevatedButton.styleFrom(
backgroundColor: AppColors.primary,
foregroundColor: Colors.white,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(12),
),
),
child: isLoading
? const SizedBox(
width: 22,
height: 22,
child: CircularProgressIndicator(
strokeWidth: 2,
color: Colors.white,
),
)
    : const Text(
'Enregistrer les modifications',
style: TextStyle(
fontSize: 15,
fontWeight: FontWeight.w600,
),
),
),
),
],
),
),
);
}
}
