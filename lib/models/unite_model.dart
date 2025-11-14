import 'package:cloud_firestore/cloud_firestore.dart';

class Unite {
  final String id;
  final String nom;
  final String type;
  final double loyerMensuel;
  final bool occupe;
  final String proprietaireId;
  final String locataireId;
  final DateTime? createdAt; // ⚙️ nullable pour éviter crash si absent
  final DateTime? updatedAt; // ✅ pour suivre les modifications

  Unite({
    required this.id,
    required this.nom,
    required this.type,
    required this.loyerMensuel,
    required this.occupe,
    required this.proprietaireId,
    required this.locataireId,
    this.createdAt,
    this.updatedAt,
  });

  /// 🔹 Conversion Firestore → Objet
  factory Unite.fromMap(String id, Map<String, dynamic> data) {
    return Unite(
      id: id,
      nom: data['nom'] ?? '',
      type: data['type'] ?? '',
      loyerMensuel:
          (data['loyerMensuel'] is int)
              ? (data['loyerMensuel'] as int).toDouble()
              : (data['loyerMensuel'] ?? 0.0).toDouble(),
      occupe: data['occupe'] ?? false,
      proprietaireId: data['proprietaireId'] ?? '',
      locataireId: data['locataireId'] ?? '',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  /// 🔹 Conversion Objet → Firestore
  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'type': type,
      'loyerMensuel': loyerMensuel,
      'occupe': occupe,
      'proprietaireId': proprietaireId,
      'locataireId': locataireId,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }
}
