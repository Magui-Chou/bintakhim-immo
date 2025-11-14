import 'package:cloud_firestore/cloud_firestore.dart';

class Locataire {
  final String id;
  final String nom;
  final String telephone;
  final String email;
  final String adresse;
  final String uniteId;     // 🔗 L’unité louée
  final String contratId;   // 🔗 Le contrat de location
  final DateTime createdAt;

  Locataire({
    required this.id,
    required this.nom,
    required this.telephone,
    required this.email,
    required this.adresse,
    required this.uniteId,
    required this.contratId,
    required this.createdAt,
  });

  factory Locataire.fromMap(String id, Map<String, dynamic> data) {
    return Locataire(
      id: id,
      nom: data['nom'] ?? '',
      telephone: data['telephone'] ?? '',
      email: data['email'] ?? '',
      adresse: data['adresse'] ?? '',
      uniteId: data['uniteId'] ?? '',
      contratId: data['contratId'] ?? '',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'telephone': telephone,
      'email': email,
      'adresse': adresse,
      'uniteId': uniteId,
      'contratId': contratId,
      'createdAt': createdAt,
    };
  }
}
