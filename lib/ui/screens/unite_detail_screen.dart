import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UniteDetailScreen extends StatelessWidget {
  final Map<String, dynamic> uniteData;
  final String uniteId;

  const UniteDetailScreen({
    super.key,
    required this.uniteId,
    required this.uniteData,
  });

  /// 🔹 Récupère le contrat actif du locataire (s’il existe)
  Future<DocumentSnapshot?> _getContratActif(String locataireId) async {
    if (locataireId.isEmpty) return null;

    final snapshot = await FirebaseFirestore.instance
        .collection('contrats')
        .where('locataireId', isEqualTo: locataireId)
        .where('actif', isEqualTo: true)
        .limit(1)
        .get();

    return snapshot.docs.isNotEmpty ? snapshot.docs.first : null;
  }

  @override
  Widget build(BuildContext context) {
    final nom = uniteData['nom'] ?? "—";
    final type = uniteData['type'] ?? "—";
    final loyer = uniteData['loyerMensuel']?.toString() ?? "—";
    final occupe = uniteData['occupe'] == true;
    final locataireId = uniteData['locataireId'] ?? "";

    return Scaffold(
      appBar: AppBar(
        title: Text("Détails de l’unité $nom"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.apartment, size: 40, color: Colors.indigo),
                  const SizedBox(height: 10),
                  Text(
                    nom,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text("Type : $type", style: const TextStyle(fontSize: 16)),
                  Text("Loyer mensuel : $loyer FCFA",
                      style: const TextStyle(fontSize: 16)),
                  Text(
                    "Statut : ${occupe ? "Occupée" : "Disponible"}",
                    style: TextStyle(
                      fontSize: 16,
                      color: occupe ? Colors.orange : Colors.green,
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (occupe)
                    FutureBuilder<DocumentSnapshot>(
                      future: FirebaseFirestore.instance
                          .collection('locataires')
                          .doc(locataireId)
                          .get(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        final locataire =
                            snapshot.data!.data() as Map<String, dynamic>?;

                        if (locataire == null) {
                          return const Text(
                            "Locataire introuvable ❌",
                            style: TextStyle(color: Colors.red),
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(),
                            const Text(
                              "👤 Locataire actuel",
                              style: TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text("Nom : ${locataire['nom']}"),
                            Text("Téléphone : ${locataire['telephone']}"),
                            Text("Email : ${locataire['email'] ?? '—'}"),
                            const SizedBox(height: 15),

                            // 🔹 Vérification du contrat actif
                            FutureBuilder<DocumentSnapshot?>(
                              future: _getContratActif(locataireId),
                              builder: (context, contratSnapshot) {
                                if (contratSnapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Center(
                                      child: CircularProgressIndicator());
                                }

                                final contrat = contratSnapshot.data;

                                if (contrat == null || !contrat.exists) {
                                  return const Text(
                                    "Aucun contrat actif pour ce locataire.",
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 15),
                                  );
                                }

                                final data =
                                    contrat.data() as Map<String, dynamic>;

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Divider(),
                                    const Text(
                                      "📄 Contrat actif",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 17),
                                    ),
                                    Text(
                                        "Date de début : ${data['dateDebut'] ?? '—'}"),
                                    Text(
                                        "Date de fin : ${data['dateFin'] ?? '—'}"),
                                    Text(
                                        "Montant : ${data['montant'] ?? '—'} FCFA"),
                                    const SizedBox(height: 12),

                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        icon: const Icon(Icons.description),
                                        label: const Text("Voir le contrat"),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.indigo,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        onPressed: () {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(const SnackBar(
                                            content: Text(
                                                "👉 Fonctionnalité ‘Détail contrat’ à venir"),
                                          ));
                                        },
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
