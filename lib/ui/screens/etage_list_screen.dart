import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_etage_screen.dart';
import 'edit_etage_screen.dart';
import 'etage_detail_screen.dart';

class EtageListScreen extends StatelessWidget {
  final String? immeubleId; // 🔹 devenu facultatif

  const EtageListScreen({super.key, this.immeubleId});

  /// 🔹 Vérifie si un étage contient encore des unités
  Future<bool> _etageContientUnites(String etageId) async {
    final unites = await FirebaseFirestore.instance
        .collection("unites")
        .where("etageId", isEqualTo: etageId)
        .get();
    return unites.docs.isNotEmpty;
  }

  /// 🔹 Supprimer un étage seulement s’il n’a aucune unité
  Future<void> _supprimerEtage(BuildContext context, String id) async {
    final contientUnites = await _etageContientUnites(id);

    if (contientUnites) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⚠️ Vous devez supprimer les unités de cet étage avant."),
          backgroundColor: Colors.orangeAccent,
        ),
      );
      return;
    }

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Supprimer l’étage"),
        content: const Text("Voulez-vous vraiment supprimer cet étage ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance.collection("etages").doc(id).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Étage supprimé ✅")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = immeubleId != null
        ? FirebaseFirestore.instance
            .collection("etages")
            .where("immeubleId", isEqualTo: immeubleId)
            .orderBy("numero")
        : FirebaseFirestore.instance
            .collection("etages")
            .orderBy("numero");

    return Scaffold(
      appBar: AppBar(
        title: Text(
          immeubleId != null ? "Étages de l’immeuble" : "Tous les étages",
        ),
        backgroundColor: Colors.indigo,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: query.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          if (snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Aucun étage trouvé 🏢"));
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final etage = docs[index];
              final numero = etage["numero"];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo,
                    child: Text(
                      numero == 0 ? "R" : "$numero",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(
                    numero == 0 ? "Rez-de-chaussée" : "Étage $numero",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    immeubleId != null
                        ? "Appuyez pour voir les unités"
                        : "Immeuble ID : ${etage['immeubleId']}",
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EtageDetailScreen(
                          etageId: etage.id,
                          etageData: {
                            "numero": etage["numero"],
                            "createdAt": etage["createdAt"],
                          },
                        ),
                      ),
                    );
                  },
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'delete') {
                        _supprimerEtage(context, etage.id);
                      } else if (value == 'edit') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditEtageScreen(
                              id: etage.id,
                              numero: etage["numero"],
                              immeubleId: etage["immeubleId"],
                            ),
                          ),
                        );
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, color: Colors.blue),
                            SizedBox(width: 8),
                            Text("Modifier"),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text("Supprimer"),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: immeubleId != null
          ? FloatingActionButton.extended(
              backgroundColor: Colors.indigo,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddEtageScreen(immeubleId: immeubleId!),
                  ),
                );
              },
              label: const Text("Ajouter un étage"),
              icon: const Icon(Icons.add),
            )
          : null,
    );
  }
}
