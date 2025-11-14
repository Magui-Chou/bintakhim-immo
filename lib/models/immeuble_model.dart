class Immeuble {
  final String id;
  final String nom;
  final String adresse;
  final int nombreEtages;
  final String imageUrl;
  final DateTime? createdAt;

  Immeuble({
    required this.id,
    required this.nom,
    required this.adresse,
    required this.nombreEtages,
    required this.imageUrl,
    this.createdAt,
  });

  // 🔹 Convertir Firestore → Objet
  factory Immeuble.fromMap(String id, Map<String, dynamic> data) {
    return Immeuble(
      id: id,
      nom: data['nom'] ?? '',
      adresse: data['adresse'] ?? '',
      nombreEtages: data['nombreEtages'] ?? 0,
      imageUrl: data['imageUrl'] ?? '',
      
    );
  }

  // 🔹 Convertir Objet → Firestore
  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'adresse': adresse,
      'nombreEtages': nombreEtages,
      'imageUrl': imageUrl,
      'createdAt': createdAt,
    };
  }
}
