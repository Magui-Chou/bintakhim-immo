import 'package:flutter/material.dart';
import '../../../controllers/auth_controller.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import 'login_screen.dart'; // 👈 Import de la page de connexion

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthController _controller = AuthController();

  final fullName = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final address = TextEditingController();
  final idNumber = TextEditingController();
  final idExpirationDate = TextEditingController();

  String idType = "CNI";
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff003049),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              "Créer un compte",
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 32),

            CustomTextField(controller: fullName, hint: "Nom complet"),
            const SizedBox(height: 16),

            CustomTextField(controller: email, hint: "Email professionnel"),
            const SizedBox(height: 16),

            CustomTextField(controller: password, hint: "Mot de passe", obscure: true),
            const SizedBox(height: 16),

            CustomTextField(controller: address, hint: "Adresse complète"),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButton<String>(
                value: idType,
                isExpanded: true,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: "CNI", child: Text("CNI")),
                  DropdownMenuItem(value: "Passeport", child: Text("Passeport")),
                  DropdownMenuItem(value: "Permis de conduire", child: Text("Permis de conduire")),
                  DropdownMenuItem(value: "Carte Consulaire", child: Text("Carte Consulaire")),
                ],
                onChanged: (value) {
                  setState(() => idType = value!);
                },
              ),
            ),
            const SizedBox(height: 16),

            CustomTextField(controller: idNumber, hint: "Numéro de pièce"),
            const SizedBox(height: 16),

            CustomTextField(controller: idExpirationDate, hint: "Date d'expiration (JJ/MM/AAAA)"),
            const SizedBox(height: 24),

            CustomButton(
              title: loading ? "Création..." : "Créer le compte",
              onPressed: () async {
                setState(() => loading = true);

                // 👇 renvoie un message d’erreur ou null si tout va bien
                final String? message = await _controller.register(
                  fullName.text,
                  email.text,
                  password.text,
                  address.text,
                  idType,
                  idNumber.text,
                  idExpirationDate.text,
                );

                if (!mounted) return;
                setState(() => loading = false);

                if (message == null) {
                  // ✅ Succès
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Compte créé avec succès ✅"),
                      duration: Duration(seconds: 2),
                    ),
                  );

                  await Future.delayed(const Duration(seconds: 2));

                  if (!mounted) return;
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                } else {
                  // ❌ Message d’erreur détaillé
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(message)),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
