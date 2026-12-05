import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../services/api_service.dart';
import '../../l10n/app_localizations.dart';
import 'register_screen.dart';
import '../home/home_screen.dart';

class LoginScreen extends StatefulWidget {
const LoginScreen({super.key});

@override
State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
final TextEditingController emailController = TextEditingController();
final TextEditingController passwordController = TextEditingController();

bool obscurePassword = true;
bool isLoading = false;

@override
void dispose() {
emailController.dispose();
passwordController.dispose();
super.dispose();
}

Future<void> login() async {
final email = emailController.text.trim();
final password = passwordController.text;

if (email.isEmpty || password.isEmpty) {
if (!mounted) return;

final l10n = AppLocalizations.of(context)!;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(l10n.fillAllFields),
),
);
return;
}

setState(() {
isLoading = true;
});

try {
final result = await ApiService.login(
identifier: email,
password: password,
);

debugPrint('Connexion réussie : $result');

if (!mounted) return;

final l10n = AppLocalizations.of(context)!;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(l10n.loginSuccess),
),
);

Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (_) => const HomeScreen(),
),
);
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
final l10n = AppLocalizations.of(context)!;

return Scaffold(
backgroundColor: const Color(0xFFF9F7FF),
body: SafeArea(
child: SingleChildScrollView(
padding: const EdgeInsets.symmetric(horizontal: 28),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const SizedBox(height: 70),

Text(
l10n.welcome,
style: const TextStyle(
fontSize: 28,
fontWeight: FontWeight.w700,
color: AppColors.textPrimary,
),
),

const SizedBox(height: 8),

Text(
l10n.loginSubtitle,
style: const TextStyle(
fontSize: 14,
color: AppColors.textSecondary,
),
),

const SizedBox(height: 32),

TextField(
controller: emailController,
keyboardType: TextInputType.emailAddress,
textInputAction: TextInputAction.next,
decoration: InputDecoration(
hintText: l10n.email,
prefixIcon: const Icon(
Icons.email_outlined,
size: 20,
),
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
),
),

const SizedBox(height: 16),

TextField(
controller: passwordController,
obscureText: obscurePassword,
textInputAction: TextInputAction.done,
onSubmitted: (_) {
if (!isLoading) {
login();
}
},
decoration: InputDecoration(
hintText: l10n.password,
prefixIcon: const Icon(
Icons.lock_outline,
size: 20,
),
suffixIcon: IconButton(
icon: Icon(
obscurePassword
? Icons.visibility_outlined
    : Icons.visibility_off_outlined,
size: 20,
),
onPressed: () {
setState(() {
obscurePassword = !obscurePassword;
});
},
),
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
),
),

const SizedBox(height: 10),

Align(
alignment: Alignment.centerRight,
child: TextButton(
onPressed: isLoading
? null
    : () {
// À faire plus tard
},
child: Text(
l10n.forgotPassword,
style: const TextStyle(
fontSize: 12,
color: AppColors.primary,
),
),
),
),

const SizedBox(height: 12),

SizedBox(
width: double.infinity,
height: 52,
child: ElevatedButton(
onPressed: isLoading ? null : login,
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
    : Text(
l10n.login,
style: const TextStyle(
fontSize: 15,
fontWeight: FontWeight.w600,
),
),
),
),

const SizedBox(height: 22),

Row(
children: [
const Expanded(
child: Divider(
color: Color(0xFFE0DEE8),
),
),
Padding(
padding: const EdgeInsets.symmetric(horizontal: 12),
child: Text(
l10n.orContinueWith,
style: const TextStyle(
fontSize: 12,
color: AppColors.textSecondary,
),
),
),
const Expanded(
child: Divider(
color: Color(0xFFE0DEE8),
),
),
],
),

const SizedBox(height: 20),

Row(
mainAxisAlignment: MainAxisAlignment.center,
children: [
_SocialButton(
icon: Icons.g_mobiledata,
onPressed: () {},
),
const SizedBox(width: 18),
_SocialButton(
icon: Icons.facebook,
onPressed: () {},
),
],
),

const SizedBox(height: 55),

Center(
child: RichText(
text: TextSpan(
style: const TextStyle(
fontSize: 12,
color: AppColors.textSecondary,
),
children: [
TextSpan(
text: '${l10n.noAccount} ',
),
WidgetSpan(
child: GestureDetector(
onTap: isLoading
? null
    : () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) =>
const RegisterScreen(),
),
);
},
child: Text(
l10n.register,
style: const TextStyle(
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

const SizedBox(height: 30),
],
),
),
),
);
}
}

class _SocialButton extends StatelessWidget {
final IconData icon;
final VoidCallback onPressed;

const _SocialButton({
required this.icon,
required this.onPressed,
});

@override
Widget build(BuildContext context) {
return Container(
width: 52,
height: 52,
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(12),
border: Border.all(
color: const Color(0xFFE2E0E8),
),
),
child: IconButton(
onPressed: onPressed,
icon: Icon(
icon,
size: 28,
color: AppColors.primary,
),
),
);
}
}