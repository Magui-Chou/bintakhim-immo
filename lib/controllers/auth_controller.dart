import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class AuthController {
  final AuthService _authService = AuthService();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 🔹 Connexion utilisateur
  Future<String?> login(String email, String password) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        return "Veuillez remplir tous les champs";
      }

      final user = await _authService.login(email, password);
      if (user == null) {
        return "Identifiants incorrects";
      }

      return null; // ✅ succès
    } catch (e) {
      return "Erreur de connexion : $e";
    }
  }

  // 🔹 Inscription utilisateur
  Future<String?> register(
    String fullName,
    String email,
    String password,
    String address,
    String idType,
    String idNumber,
    String idExpirationDate,
  ) async {
    try {
      if (fullName.isEmpty ||
          email.isEmpty ||
          password.isEmpty ||
          address.isEmpty ||
          idNumber.isEmpty ||
          idExpirationDate.isEmpty) {
        return "Veuillez remplir tous les champs";
      }

      final user = await _authService.register(email, password);
      if (user == null) {
        return "Erreur lors de la création du compte";
      }

      final newUser = UserModel(
        id: user.uid,
        fullName: fullName,
        email: email,
        address: address,
        idType: idType,
        idNumber: idNumber,
        idExpirationDate: idExpirationDate,
      );

      await _db.collection("users").doc(user.uid).set(newUser.toMap());
      return null; // ✅ succès
    } catch (e) {
      return "Erreur d'inscription : $e";
    }
  }
}
