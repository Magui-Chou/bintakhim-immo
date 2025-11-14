import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'add_paiement_screen.dart';
import 'paiement_detail_screen.dart';

class PaiementListScreen extends StatefulWidget {
  const PaiementListScreen({super.key});

  @override
  State<PaiementListScreen> createState() => _PaiementListScreenState();
}

class _PaiementListScreenState extends State<PaiementListScreen> {
  String searchQuery = "";
  String filterType = "Tous";

  // 🔹 Liste des types de paiements
  final List<String> types = [
    "Tous",
    "mensuel",
    "annuel",
    "partiel",
    "caution",
  ];

  // 🔹 Stream des paiements filtrés
  Stream<QuerySnapshot> getPaiements() {
    return FirebaseFirestore.instance
        .collection("paiements")
        .orderBy("createdAt", descending: true)
        .snapshots();
  }

  // 🔹 Supprimer un paiement
  Future<void> deletePaiement(String id) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Supprimer le paiement"),
        content: const Text("Voulez-vous vraiment supprimer ce paiement ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Supprimer"),
          )
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance.collection("paiements").doc(id).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Paiement supprimé ✔")),
      );
    }
  }

  // 🔹 Affichage du badge de statut
  Widget buildStatus(String statut, bool retard) {
    Color color;

    if (retard == true) {
      color = Colors.redAccent;
      statut = "Retard";
    } else {
      if (statut == "Payé") color = Colors.green;
      else if (statut == "Partiel") color = Colors.orange;
      else color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        statut,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  // 🔹 Affichage de chaque paiement
  Widget paiementItem(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    String type = data["typePaiement"];
    String locataire = data["locataireId"] ?? "";
    String mois = data["moisConcerne"] ?? "";
    bool retard = data["retard"] ?? false;

    String titre = type == "mensuel" ? "Paiement du mois de $mois" : "Paiement $type";

    // 🔍 Filtrage par recherche
    if (searchQuery.isNotEmpty && !titre.toLowerCase().contains(searchQuery.toLowerCase())) {
      return Container();
    }

    // 🔍 Filtre par type
    if (filterType != "Tous" && filterType != type) {
      return Container();
    }

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.teal,
          child: const Icon(Icons.payments, color: Colors.white),
        ),
        title: Text(
          titre,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          "${data["montantPaye"]} / ${data["montantTotal"]} FCFA",
          style: const TextStyle(color: Colors.black54),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            buildStatus(data["statut"], retard),
            const SizedBox(height: 4),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == "details") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaiementDetailScreen(
                        paiementId: doc.id,
                        data: data,
                      ),
                    ),
                  );
                } else if (value == "delete") {
                  deletePaiement(doc.id);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: "details",
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue),
                      SizedBox(width: 8),
                      Text("Détails"),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: "delete",
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text("Supprimer"),
                    ],
                  ),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Paiements"),
        backgroundColor: Colors.teal,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 🔍 BARRE DE RECHERCHE
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Rechercher un paiement...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
              ),
              onChanged: (value) {
                setState(() => searchQuery = value);
              },
            ),
          ),

          // 🔽 FILTRE TYPE
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButtonFormField<String>(
              value: filterType,
              items: types
                  .map((t) => DropdownMenuItem(value: t, child: Text(t.toUpperCase())))
                  .toList(),
              onChanged: (v) => setState(() => filterType = v!),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Filtrer par type",
              ),
            ),
          ),
          const SizedBox(height: 10),

          // 📄 LISTE DES PAIEMENTS
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: getPaiements(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final paiements = snapshot.data!.docs;

                if (paiements.isEmpty) {
                  return const Center(
                    child: Text(
                      "Aucun paiement enregistré.",
                      style: TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                  );
                }

                return ListView(
                  children: paiements.map((doc) => paiementItem(doc)).toList(),
                );
              },
            ),
          ),
        ],
      ),

      // ➕ BOUTON AJOUT
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.teal,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Ajouter", style: TextStyle(color: Colors.white)),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddPaiementScreen()),
          );
        },
      ),
    );
  }
}
