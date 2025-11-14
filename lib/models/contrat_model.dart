import 'package:cloud_firestore/cloud_firestore.dart';

class Contrat {
  final String id;
  final String locataireId;
  final String uniteId;
  final DateTime dateDebut;
  final DateTime dateFin;
  final double loyerMensuel;
  final double caution;
  final String statut; // actif | expiré | résilié
  final String description;
  final List<Map<String, dynamic>> articles;
  final DateTime createdAt;

  Contrat({
    required this.id,
    required this.locataireId,
    required this.uniteId,
    required this.dateDebut,
    required this.dateFin,
    required this.loyerMensuel,
    required this.caution,
    required this.statut,
    required this.description,
    required this.articles,
    required this.createdAt,
  });

  /// 🔹 Création d’un objet Contrat depuis Firestore
  factory Contrat.fromMap(String id, Map<String, dynamic> data) {
    return Contrat(
      id: id,
      locataireId: data['locataireId'] ?? '',
      uniteId: data['uniteId'] ?? '',
      dateDebut: (data['dateDebut'] as Timestamp).toDate(),
      dateFin: (data['dateFin'] as Timestamp).toDate(),
      loyerMensuel: (data['loyerMensuel'] ?? 0).toDouble(),
      caution: (data['caution'] ?? 0).toDouble(),
      statut: data['statut'] ?? 'actif',
      description: data['description'] ?? '',
      articles: List<Map<String, dynamic>>.from(data['articles'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// 🔹 Conversion en Map pour Firestore
  Map<String, dynamic> toMap() {
    return {
      'locataireId': locataireId,
      'uniteId': uniteId,
      'dateDebut': Timestamp.fromDate(dateDebut),
      'dateFin': Timestamp.fromDate(dateFin),
      'loyerMensuel': loyerMensuel,
      'caution': caution,
      'statut': statut,
      'description': description,
      'articles': articles,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
