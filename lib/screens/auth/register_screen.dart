import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../services/api_service.dart';

class RegisterScreen extends StatefulWidget {
const RegisterScreen({super.key});

@override
State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
final TextEditingController nameController = TextEditingController();
final TextEditingController phoneController = TextEditingController();
final TextEditingController emailController = TextEditingController();
final TextEditingController passwordController = TextEditingController();
final TextEditingController confirmPasswordController =
TextEditingController();

bool obscurePassword = true;
bool obscureConfirmPassword = true;
bool isLoading = false;

@override
void dispose() {
nameController.dispose();
phoneController.dispose();
emailController.dispose();
passwordController.dispose();
confirmPasswordController.dispose();
super.dispose();
}

InputDecoration inputDecoration({
required String hint,
required IconData icon,
Widget? suffixIcon,
}) {
return InputDecoration(
hintText: hint,
prefixIcon: Icon(
icon,
size: 20,
),
suffixIcon: suffixIcon,
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(10),
),
enabledBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(10),
borderSide: const BorderSide(
color: Color(0xFFE2E0E8),
),
),
focusedBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(10),
borderSide: const BorderSide(
color: AppColors.primary,
width: 1.5,
),
),
);
}

Future<void> register() async {
// Vérification des champs
  if (nameController.text.trim().isEmpty ||
      phoneController.text.trim().isEmpty ||
      emailController.text.trim().isEmpty ||
      passwordController.text.isEmpty ||
      confirmPasswordController.text.isEmpty) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text('Veuillez remplir tous les champs'),
),
);
return;
}

// Vérification des mots de passe
if (passwordController.text != confirmPasswordController.text) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text('Les mots de passe ne correspondent pas'),
),
);
return;
}

setState(() {
isLoading = true;
});

try {
  final result = await ApiService.register(
    username: nameController.text.trim(),
    phone: phoneController.text.trim(),
    email: emailController.text.trim(),
    password: passwordController.text,
  );

debugPrint('Inscription réussie : $result');

if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text('Compte créé avec succès !'),
),
);

  Navigator.pop(context);
} catch (e) {
if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(
e.toString().replaceFirst('Exception: ', ''),
),
),
);
} finally {
if (mounted) {
setState(() {
isLoading = false;
});
}
}
}

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: const Color(0xFFF9F7FF),
body: SafeArea(
child: SingleChildScrollView(
padding: const EdgeInsets.symmetric(horizontal: 28),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const SizedBox(height: 55),

// Retour
IconButton(
onPressed: isLoading
? null
    : () {
Navigator.pop(context);
},
icon: const Icon(Icons.arrow_back),
),

const SizedBox(height: 15),

const Text(
'Créer un compte',
style: TextStyle(
fontSize: 28,
fontWeight: FontWeight.w700,
color: AppColors.textPrimary,
),
),

const SizedBox(height: 8),

const Text(
'Remplissez les informations',
style: TextStyle(
fontSize: 14,
color: AppColors.textSecondary,
),
),

const SizedBox(height: 30),

// Nom complet
TextField(
controller: nameController,
textInputAction: TextInputAction.next,
decoration: inputDecoration(
hint: 'Nom complet',
icon: Icons.person_outline,
),
),


const SizedBox(height: 14),

// Téléphone
  TextField(
    controller: phoneController,
    keyboardType: TextInputType.number,
    textInputAction: TextInputAction.next,
    decoration: inputDecoration(
      hint: 'Téléphone',
      icon: Icons.phone_outlined,
    ),
  ),

  const SizedBox(height: 14),

// Email
TextField(
controller: emailController,
keyboardType: TextInputType.emailAddress,
textInputAction: TextInputAction.next,
decoration: inputDecoration(
hint: 'Email',
icon: Icons.email_outlined,
),
),

const SizedBox(height: 14),

// Mot de passe
TextField(
controller: passwordController,
obscureText: obscurePassword,
textInputAction: TextInputAction.next,
decoration: inputDecoration(
hint: 'Mot de passe',
icon: Icons.lock_outline,
suffixIcon: IconButton(
onPressed: () {
setState(() {
obscurePassword = !obscurePassword;
});
},
icon: Icon(
obscurePassword
? Icons.visibility_outlined
    : Icons.visibility_off_outlined,
size: 20,
),
),
),
),

const SizedBox(height: 14),

// Confirmation du mot de passe
TextField(
controller: confirmPasswordController,
obscureText: obscureConfirmPassword,
textInputAction: TextInputAction.done,
decoration: inputDecoration(
hint: 'Confirmer le mot de passe',
icon: Icons.lock_outline,
suffixIcon: IconButton(
onPressed: () {
setState(() {
obscureConfirmPassword = !obscureConfirmPassword;
});
},
icon: Icon(
obscureConfirmPassword
? Icons.visibility_outlined
    : Icons.visibility_off_outlined,
size: 20,
),
),
),
onSubmitted: (_) {
if (!isLoading) {
register();
}
},
),

const SizedBox(height: 25),

// Bouton inscription
SizedBox(
width: double.infinity,
height: 52,
child: ElevatedButton(
onPressed: isLoading ? null : register,
style: ElevatedButton.styleFrom(
backgroundColor: AppColors.primary,
foregroundColor: Colors.white,
disabledBackgroundColor:
AppColors.primary.withValues(alpha: 0.6),
elevation: 0,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(10),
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
"S'inscrire",
style: TextStyle(
fontSize: 15,
fontWeight: FontWeight.w600,
),
),
),
),

const SizedBox(height: 28),

// Retour connexion
Center(
child: RichText(
text: TextSpan(
style: const TextStyle(
fontSize: 12,
color: AppColors.textSecondary,
),
children: [
const TextSpan(
text: 'Vous avez déjà un compte ? ',
),
WidgetSpan(
child: GestureDetector(
onTap: isLoading
? null
    : () {
Navigator.pop(context);
},
child: const Text(
'Se connecter',
style: TextStyle(
color: AppColors.primary,
fontWeight: FontWeight.w600,
),
),
),
),
],
),
),
),

const SizedBox(height: 35),
],
),
),
),
);
}
}

