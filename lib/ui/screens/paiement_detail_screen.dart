import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class PaiementDetailScreen extends StatelessWidget {
  final String paiementId;
  final Map<String, dynamic> data;

  const PaiementDetailScreen({
    super.key,
    required this.paiementId,
    required this.data,
  });

  // 🔹 Récupérer infos du locataire
  Future<Map<String, dynamic>?> getLocataire(String id) async {
    if (id.isEmpty) return null;
    final doc = await FirebaseFirestore.instance.collection("locataires").doc(id).get();
    return doc.exists ? doc.data() : null;
  }

  // 🔹 Récupérer infos de l’unité
  Future<Map<String, dynamic>?> getUnite(String id) async {
    if (id.isEmpty) return null;
    final doc = await FirebaseFirestore.instance.collection("unites").doc(id).get();
    return doc.exists ? doc.data() : null;
  }

  // 🔹 Badge du statut
  Widget buildStatus(String statut, bool retard) {
    Color color;

    if (retard == true) {
      color = Colors.red;
      statut = "Retard";
    } else if (statut == "Payé") {
      color = Colors.green;
    } else if (statut == "Partiel") {
      color = Colors.orange;
    } else {
      color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        statut,
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14),
      ),
    );
  }

  // 🔹 Carte d'information réutilisable
  Widget infoCard(String title, String value, IconData icon, {Color color = Colors.black}) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String locataireId = data["locataireId"] ?? "";
    final String uniteId = data["uniteId"] ?? "";
    final bool retard = data["retard"] ?? false;

    final datePaiement = (data["datePaiement"] as Timestamp?)?.toDate();
    final createdAt = (data["createdAt"] as Timestamp?)?.toDate();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Détails du paiement"),
        backgroundColor: Colors.teal,
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🎯 Statut du paiement
            Center(
              child: buildStatus(data["statut"] ?? "—", retard),
            ),

            const SizedBox(height: 20),

            // 🎯 Locataire
            FutureBuilder(
              future: getLocataire(locataireId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return infoCard("Locataire", "Chargement...", Icons.person);
                }
                final loc = snapshot.data!;
                return infoCard(
                  "Locataire",
                  "${loc["nom"]} (${loc["telephone"]})",
                  Icons.person,
                  color: Colors.indigo,
                );
              },
            ),

            // 🎯 Unité
            FutureBuilder(
              future: getUnite(uniteId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return infoCard("Unité", "Chargement...", Icons.home);
                }
                final unite = snapshot.data!;
                return infoCard(
                  "Unité louée",
                  "${unite["nom"] ?? unite["type"]} — ${unite["loyerMensuel"]} FCFA",
                  Icons.home,
                  color: Colors.blue,
                );
              },
            ),

            const SizedBox(height: 20),

            // 💰 Montants
            infoCard(
              "Montant payé",
              "${data["montantPaye"]} FCFA",
              Icons.attach_money,
              color: Colors.green,
            ),
            infoCard(
              "Montant total à payer",
              "${data["montantTotal"]} FCFA",
              Icons.currency_exchange,
              color: Colors.orange,
            ),

            // 🗓️ Dates
            infoCard(
              "Date du paiement",
              datePaiement != null
                  ? "${datePaiement.day}/${datePaiement.month}/${datePaiement.year}"
                  : "—",
              Icons.calendar_today,
            ),
            infoCard(
              "Créé le",
              createdAt != null
                  ? "${createdAt.day}/${createdAt.month}/${createdAt.year}"
                  : "—",
              Icons.access_time,
              color: Colors.grey,
            ),

            // 📄 Type
            infoCard(
              "Type de paiement",
              (data["typePaiement"] ?? "—").toString().toUpperCase(),
              Icons.category,
              color: Colors.teal,
            ),

            // 📝 Notes
            if ((data["notes"] ?? "").toString().isNotEmpty)
              infoCard(
                "Notes / Observations",
                data["notes"],
                Icons.note_alt,
                color: Colors.deepPurple,
              ),

            const SizedBox(height: 25),

            // 📄 Générer reçu PDF
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text("Télécharger le reçu"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  // 👉 À générer après si tu veux : je te fais un PDF professionnel
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Génération PDF en cours... (à implémenter)"),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
