import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'add_locataire_screen.dart';

class LocataireListScreen extends StatelessWidget {
  const LocataireListScreen({super.key});

  Future<void> _supprimerLocataire(
      BuildContext context, String id, String uniteId) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Supprimer le locataire"),
        content: const Text(
          "Souhaitez-vous vraiment supprimer ce locataire ?\n"
          "⚠️ L’unité liée sera automatiquement libérée si elle existe.",
        ),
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
      try {
        final firestore = FirebaseFirestore.instance;

        // 🔹 Vérifie si le locataire est lié à une unité
        if (uniteId.isNotEmpty) {
          final uniteRef = firestore.collection("unites").doc(uniteId);
          final uniteDoc = await uniteRef.get();

          // 🔹 Si l’unité existe → la libérer
          if (uniteDoc.exists) {
            await uniteRef.update({
              "occupe": false,
              "locataireId": "",
            });
          }
        }

        // 🔹 Supprime le locataire
        await firestore.collection("locataires").doc(id).delete();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Locataire supprimé avec succès"),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur : $e"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Future<Map<String, dynamic>?> _getUniteDetails(String uniteId) async {
    if (uniteId.isEmpty) return null;
    final doc =
        await FirebaseFirestore.instance.collection("unites").doc(uniteId).get();
    return doc.exists ? doc.data() : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("👥 Liste des locataires"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
      ),
      backgroundColor: const Color(0xfff4f5f7),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('locataires')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Erreur : ${snapshot.error}"));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "Aucun locataire enregistré 👤",
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            );
          }

          final locataires = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: locataires.length,
            itemBuilder: (context, index) {
              final locataire = locataires[index];
              final uniteId = locataire['uniteId'] ?? '';

              return FutureBuilder<Map<String, dynamic>?>(
                future: _getUniteDetails(uniteId),
                builder: (context, uniteSnapshot) {
                  final unite = uniteSnapshot.data;
                  final uniteNom = unite?['nom'] ?? "Non attribuée";
                  final loyer = unite?['loyerMensuel']?.toString() ?? "—";
                  final occupe = unite != null;

                  return Card(
                    color: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            occupe ? Colors.indigo : Colors.grey.shade400,
                        child: Icon(
                          occupe ? Icons.person_pin : Icons.person_outline,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        locataire['nom'] ?? "Sans nom",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("📞 ${locataire['telephone'] ?? '—'}"),
                            Text(
                              occupe
                                  ? "🏠 Unité : $uniteNom (${loyer} FCFA)"
                                  : "🚫 Aucune unité attribuée",
                              style: TextStyle(
                                color: occupe ? Colors.black87 : Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'delete') {
                            _supprimerLocataire(context, locataire.id, uniteId);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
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
          );
        },
      ),

      // ➕ Ajouter un locataire
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.indigo,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddLocataireScreen()),
          );
        },
        label: const Text("Ajouter un locataire"),
        icon: const Icon(Icons.person_add),
      ),
    );
  }
}
