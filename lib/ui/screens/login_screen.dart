import 'package:flutter/material.dart';
import '../../../controllers/auth_controller.dart';
import 'home_screen.dart';
import 'register_screen.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthController _controller = AuthController();
  final email = TextEditingController();
  final password = TextEditingController();
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff003049),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Se connecter",
              style: TextStyle(
                color: Colors.white, 
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 40),

            CustomTextField(
              controller: email,
              hint: "Email",
            ),
            const SizedBox(height: 20),

            CustomTextField(
              controller: password,
              hint: "Mot de passe",
              obscure: true,
            ),
            const SizedBox(height: 30),

            CustomButton(
              title: loading ? "Chargement..." : "Se connecter",
              onPressed: () async {
                setState(() => loading = true);

                final result = await _controller.login(
                  email.text.trim(),
                  password.text.trim(),
                );

                if (!mounted) return;
                setState(() => loading = false);

                if (result == null) {
                  // ✅ Connexion réussie
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  );
                } else {
                  // ❌ Affichage du message d'erreur
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(result)),
                  );
                }
              },
            ),
            const SizedBox(height: 20),

            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                );
              },
              child: const Text(
                "Créer un compte",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
