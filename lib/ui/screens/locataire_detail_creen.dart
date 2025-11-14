import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class LocataireDetailScreen extends StatelessWidget {
  final String locataireId;

  const LocataireDetailScreen({super.key, required this.locataireId});

  Future<Map<String, dynamic>?> _getLocataire() async {
    final doc = await FirebaseFirestore.instance
        .collection('locataires')
        .doc(locataireId)
        .get();
    return doc.exists ? doc.data() : null;
  }

  Future<Map<String, dynamic>?> _getUnite(String uniteId) async {
    if (uniteId.isEmpty) return null;
    final doc =
        await FirebaseFirestore.instance.collection('unites').doc(uniteId).get();
    return doc.exists ? doc.data() : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Détails du locataire"),
        backgroundColor: Colors.indigo,
        centerTitle: true,
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _getLocataire(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text(
                "Locataire introuvable ❌",
                style: TextStyle(color: Colors.red, fontSize: 16),
              ),
            );
          }

          final locataire = snapshot.data!;
          final uniteId = locataire["uniteId"] ?? "";

          return FutureBuilder<Map<String, dynamic>?>(
            future: _getUnite(uniteId),
            builder: (context, uniteSnapshot) {
              final unite = uniteSnapshot.data;
              final uniteNom = unite?["nom"] ?? unite?["type"] ?? "Non attribuée";
              final loyer = unite?["loyerMensuel"]?.toString() ?? "—";
              final occupe = unite?["occupe"] ?? false;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: CircleAvatar(
                        radius: 45,
                        backgroundColor: Colors.indigo.shade200,
                        child: const Icon(Icons.person, size: 50, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 🧾 Informations générales
                    _buildSectionTitle("Informations personnelles"),
                    _buildInfoTile("Nom complet", locataire["nom"] ?? "—"),
                    _buildInfoTile("Téléphone", locataire["telephone"] ?? "—"),
                    _buildInfoTile("Email", locataire["email"] ?? "—"),

                    const SizedBox(height: 20),

                    // 🏢 Unité associée
                    _buildSectionTitle("Unité attribuée"),
                    _buildInfoTile("Nom / Type d’unité", uniteNom),
                    _buildInfoTile("Loyer mensuel", "$loyer FCFA"),
                    _buildInfoTile("Occupation", occupe ? "Occupée" : "Disponible"),

                    const SizedBox(height: 20),

                    // 📄 Contrat
                    _buildSectionTitle("Contrat de location"),
                    _buildInfoTile("ID du contrat", locataire["contratId"] ?? "Aucun"),
                    _buildInfoTile("Date d’entrée", locataire["dateEntree"] ?? "—"),
                    _buildInfoTile("Durée du bail", locataire["dureeBail"] ?? "—"),

                    const SizedBox(height: 30),
                    Center(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 30, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.arrow_back),
                        label: const Text(
                          "Retour à la liste",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.indigo,
        ),
      ),
    );
  }

  Widget _buildInfoTile(String label, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.indigo.shade100),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.05),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(
            value,
            style: const TextStyle(color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
