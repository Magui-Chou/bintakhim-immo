import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/immeuble_model.dart';
import 'add_immeuble_screen.dart';
import 'edit_immeuble_screen.dart';
import 'immeuble_detail_screen.dart';

class ImmeubleListScreen extends StatelessWidget {
  const ImmeubleListScreen({super.key});

  /// 🔹 Vérifie si l’immeuble contient encore des étages
  Future<bool> _immeubleContientEtages(String immeubleId) async {
    final etages = await FirebaseFirestore.instance
        .collection("etages")
        .where("immeubleId", isEqualTo: immeubleId)
        .get();
    return etages.docs.isNotEmpty;
  }

  /// 🔹 Supprime un immeuble uniquement si aucun étage n’y est lié
  Future<void> _supprimerImmeuble(BuildContext context, String immeubleId) async {
    final contientEtages = await _immeubleContientEtages(immeubleId);

    if (contientEtages) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "⚠️ Vous devez d’abord supprimer tous les étages liés à cet immeuble avant de le supprimer.",
          ),
          backgroundColor: Colors.orangeAccent,
        ),
      );
      return;
    }

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Supprimer l’immeuble"),
        content: const Text("Souhaitez-vous vraiment supprimer cet immeuble ?"),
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

    if (confirm != true) return;

    try {
      await FirebaseFirestore.instance.collection("immeubles").doc(immeubleId).delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Immeuble supprimé avec succès."),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff7f8fa),
      appBar: AppBar(
        title: const Text("🏢 Liste des Immeubles"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('immeubles')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "Aucun immeuble enregistré 🏙️",
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            );
          }

          final immeubles = snapshot.data!.docs.map((doc) {
            return Immeuble.fromMap(doc.id, doc.data() as Map<String, dynamic>);
          }).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: immeubles.length,
            itemBuilder: (context, index) {
              final immeuble = immeubles[index];

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      immeuble.imageUrl.isNotEmpty
                          ? immeuble.imageUrl
                          : "https://via.placeholder.com/100",
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.apartment, size: 40, color: Colors.grey),
                    ),
                  ),
                  title: Text(
                    immeuble.nom,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    "${immeuble.adresse}\nÉtages : ${immeuble.nombreEtages}",
                    style: const TextStyle(color: Colors.black54),
                  ),
                  isThreeLine: true,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ImmeubleDetailScreen(
                          immeubleId: immeuble.id,
                          immeubleData: {
                            "nom": immeuble.nom,
                            "adresse": immeuble.adresse,
                            "nombreEtages": immeuble.nombreEtages,
                            "imageUrl": immeuble.imageUrl,
                            "createdAt": immeuble.createdAt,
                          },
                        ),
                      ),
                    );
                  },
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'details') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ImmeubleDetailScreen(
                              immeubleId: immeuble.id,
                              immeubleData: {
                                "nom": immeuble.nom,
                                "adresse": immeuble.adresse,
                                "nombreEtages": immeuble.nombreEtages,
                                "imageUrl": immeuble.imageUrl,
                                "createdAt": immeuble.createdAt,
                              },
                            ),
                          ),
                        );
                      } else if (value == 'edit') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditImmeubleScreen(
                              id: immeuble.id,
                              data: {
                                "nom": immeuble.nom,
                                "adresse": immeuble.adresse,
                                "nombreEtages": immeuble.nombreEtages,
                                "imageUrl": immeuble.imageUrl,
                              },
                            ),
                          ),
                        );
                      } else if (value == 'delete') {
                        _supprimerImmeuble(context, immeuble.id);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'details',
                        child: Row(
                          children: [
                            Icon(Icons.info, color: Colors.blue),
                            SizedBox(width: 8),
                            Text("Détails"),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, color: Colors.orange),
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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.blueAccent,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddImmeubleScreen()),
          );
        },
        label: const Text(
          "Ajouter un immeuble",
          style: TextStyle(color: Colors.white),
        ),
        icon: const Icon(Icons.add_business, color: Colors.white),
      ),
    );
  }
}
