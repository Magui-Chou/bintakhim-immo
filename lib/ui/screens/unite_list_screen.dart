import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'unite_detail_screen.dart';
import 'add_unite_screen.dart';

class UniteListScreen extends StatelessWidget {
  final String? etageId; // 🔹 devenu optionnel

  const UniteListScreen({super.key, this.etageId});

  Future<void> _supprimerUnite(BuildContext context, String id) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Supprimer l’unité"),
        content: const Text("Voulez-vous vraiment supprimer cette unité ?"),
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
      await FirebaseFirestore.instance.collection("unites").doc(id).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unité supprimée ✅")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = etageId != null
        ? FirebaseFirestore.instance
            .collection("unites")
            .where("etageId", isEqualTo: etageId)
        : FirebaseFirestore.instance.collection("unites");

    return Scaffold(
      appBar: AppBar(
        title: Text(etageId != null ? "Unités de l’étage" : "Toutes les unités"),
        backgroundColor: Colors.indigo,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: query.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final unites = snapshot.data!.docs;

          if (unites.isEmpty) {
            return const Center(child: Text("Aucune unité trouvée 🏠"));
          }

          return ListView.builder(
            itemCount: unites.length,
            itemBuilder: (context, index) {
              final unite = unites[index];
              final data = unite.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                elevation: 3,
                child: ListTile(
                  leading: Icon(
                    data["occupe"] == true ? Icons.meeting_room : Icons.home_outlined,
                    color: data["occupe"] == true ? Colors.orange : Colors.green,
                  ),
                  title: Text("${data['nom']} - ${data['type']}"),
                  subtitle: Text("Loyer : ${data['loyerMensuel']} FCFA"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => UniteDetailScreen(
                          uniteId: unite.id,
                          uniteData: data,
                        ),
                      ),
                    );
                  },
                  trailing: PopupMenuButton(
                    onSelected: (value) {
                      if (value == 'delete') {
                        _supprimerUnite(context, unite.id);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 6),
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

      floatingActionButton: etageId != null
          ? FloatingActionButton.extended(
              backgroundColor: Colors.indigo,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddUniteScreen(etageId: etageId!),
                  ),
                );
              },
              label: const Text("Ajouter une unité"),
              icon: const Icon(Icons.add),
            )
          : null,
    );
  }
}
