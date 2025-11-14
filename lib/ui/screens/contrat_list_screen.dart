// lib/ui/screens/contrat_list_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'add_contrat_screen.dart';
import 'edit_contrat_screen.dart';
import 'contrat_detail_screen.dart';

class ContratListScreen extends StatelessWidget {
  const ContratListScreen({super.key});

  Future<void> _supprimerContrat(
      BuildContext context, String contratId, String uniteId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Supprimer le contrat"),
        content: const Text(
          "Souhaitez-vous vraiment supprimer ce contrat ?\n"
          "⚠️ L’unité liée sera automatiquement libérée.",
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Annuler")),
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
      final firestore = FirebaseFirestore.instance;

      // Supprimer le contrat
      await firestore.collection("contrats").doc(contratId).delete();

      // Libérer l’unité correspondante (si existe)
      if (uniteId.isNotEmpty) {
        final uniteRef = firestore.collection("unites").doc(uniteId);
        final uniteDoc = await uniteRef.get();
        if (uniteDoc.exists) {
          await uniteRef.update({
            "occupe": false,
            "locataireId": "",
            "contratId": "",
            "contratActif": false,
          });
        }
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Contrat supprimé ✅")),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur : $e")),
        );
      }
    }
  }

  /// Retourne le nom du locataire et de l'unité pour affichage
  Future<Map<String, String>> _getAffichageDetails(Map<String, dynamic> contrat) async {
    final firestore = FirebaseFirestore.instance;
    String locataire = "—";
    String unite = "—";

    try {
      final locRef = await firestore.collection('locataires').doc(contrat['locataireId']).get();
      if (locRef.exists) locataire = locRef.data()?['nom'] ?? "—";

      final uRef = await firestore.collection('unites').doc(contrat['uniteId']).get();
      if (uRef.exists) unite = uRef.data()?['nom'] ?? (uRef.data()?['type'] ?? "—");
    } catch (_) {}

    return {"locataire": locataire, "unite": unite};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff7f8fa),
      appBar: AppBar(
        title: const Text("📜 Liste des Contrats"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('contrats').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text("Erreur : ${snap.error}"));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());

          final contrats = snap.data!.docs;
          if (contrats.isEmpty) {
            return const Center(child: Text("Aucun contrat enregistré 📄", style: TextStyle(color: Colors.black54)));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: contrats.length,
            itemBuilder: (context, index) {
              final doc = contrats[index];
              final contrat = doc.data() as Map<String, dynamic>;
              final String contratId = doc.id;
              final String uniteId = contrat['uniteId'] ?? "";

              return FutureBuilder<Map<String, String>>(
                future: _getAffichageDetails(contrat),
                builder: (context, infoSnap) {
                  final locataireNom = infoSnap.data?['locataire'] ?? "...";
                  final uniteNom = infoSnap.data?['unite'] ?? "...";

                  final dateDebut = (contrat['dateDebut'] as Timestamp).toDate();
                  final dateFin = (contrat['dateFin'] as Timestamp).toDate();
                  final statut = (contrat['statut'] ?? "inconnu").toString();

                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: statut == 'actif' ? Colors.green : Colors.grey,
                        child: Icon(statut == 'actif' ? Icons.check : Icons.history, color: Colors.white),
                      ),
                      title: Text("Locataire : $locataireNom", style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        "Unité : $uniteNom\nLoyer : ${contrat['loyerMensuel']} FCFA\n${dateDebut.day}/${dateDebut.month}/${dateDebut.year} → ${dateFin.day}/${dateFin.month}/${dateFin.year}\nStatut : $statut",
                        style: const TextStyle(color: Colors.black54),
                      ),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'details') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => ContratDetailScreen(contratId: contratId, contratData: contrat)),
                            );
                          } else if (value == 'edit') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => EditContratScreen(contratId: contratId, contratData: contrat)),
                            );
                          } else if (value == 'delete') {
                            _supprimerContrat(context, contratId, uniteId);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(value: 'details', child: Row(children: [Icon(Icons.info, color: Colors.blue), SizedBox(width: 8), Text("Détails")])),
                          PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, color: Colors.orange), SizedBox(width: 8), Text("Modifier")])),
                          PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, color: Colors.red), SizedBox(width: 8), Text("Supprimer")])),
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

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.indigo,
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddContratScreen())),
        icon: const Icon(Icons.add_circle_outline),
        label: const Text("Ajouter un contrat"),
      ),
    );
  }
}
