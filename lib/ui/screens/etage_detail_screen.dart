import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'unite_list_screen.dart';

class EtageDetailScreen extends StatelessWidget {
  final Map<String, dynamic> etageData;
  final String etageId;

  const EtageDetailScreen({
    super.key,
    required this.etageData,
    required this.etageId,
  });

  /// 🔹 Récupère les statistiques d’unités (totales, occupées, disponibles)
  Stream<Map<String, int>> _getStatsUnites() {
    return FirebaseFirestore.instance
        .collection('unites')
        .where('etageId', isEqualTo: etageId)
        .snapshots()
        .map((snapshot) {
      int total = snapshot.docs.length;
      int occupees = snapshot.docs
          .where((doc) => (doc.data() as Map<String, dynamic>)['occupe'] == true)
          .length;
      int dispo = total - occupees;
      return {"total": total, "occupees": occupees, "disponibles": dispo};
    });
  }

  @override
  Widget build(BuildContext context) {
    final numero = etageData['numero'] ?? 0;
    final createdAt = (etageData['createdAt'] != null)
        ? (etageData['createdAt'] as Timestamp).toDate()
        : DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Détails de l’étage"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🔹 En-tête étage
                Row(
                  children: [
                    const Icon(Icons.layers, color: Colors.indigo, size: 35),
                    const SizedBox(width: 10),
                    Text(
                      numero == 0 ? "Rez-de-chaussée" : "Étage $numero",
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 📅 Date de création
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 20, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text(
                      "Ajouté le : ${createdAt.day}/${createdAt.month}/${createdAt.year}",
                      style: const TextStyle(fontSize: 16, color: Colors.black87),
                    ),
                  ],
                ),
                const SizedBox(height: 25),

                // 📊 Statistiques d’unités
                StreamBuilder<Map<String, int>>(
                  stream: _getStatsUnites(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final stats = snapshot.data ?? {"total": 0, "occupees": 0, "disponibles": 0};
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStatItem(
                          "Nombre total d’unités",
                          stats["total"].toString(),
                          Icons.apartment,
                          Colors.blueAccent,
                        ),
                        const SizedBox(height: 10),
                        _buildStatItem(
                          "Unités occupées",
                          stats["occupees"].toString(),
                          Icons.meeting_room,
                          Colors.orange,
                        ),
                        const SizedBox(height: 10),
                        _buildStatItem(
                          "Unités disponibles",
                          stats["disponibles"].toString(),
                          Icons.home_work_outlined,
                          Colors.green,
                        ),
                      ],
                    );
                  },
                ),

                const Spacer(),

                // 🔘 Bouton voir unités
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.visibility),
                    label: const Text(
                      "Voir la liste des unités",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => UniteListScreen(etageId: etageId),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 🧩 Widget réutilisable pour une statistique
  Widget _buildStatItem(String title, String value, IconData icon, Color color) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
