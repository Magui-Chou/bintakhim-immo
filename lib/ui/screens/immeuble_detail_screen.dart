import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'etage_list_screen.dart';
import 'edit_immeuble_screen.dart';

class ImmeubleDetailScreen extends StatelessWidget {
  final String immeubleId;
  final Map<String, dynamic> immeubleData;

  const ImmeubleDetailScreen({
    super.key,
    required this.immeubleId,
    required this.immeubleData,
  });

  /// 🔹 Récupère le nombre total d’étages pour cet immeuble
  Future<int> _getTotalEtages() async {
    final snapshot = await FirebaseFirestore.instance
        .collection("etages")
        .where("immeubleId", isEqualTo: immeubleId)
        .get();
    return snapshot.size;
  }

  /// 🔹 Récupère le nombre total d’unités pour tous les étages de cet immeuble
  Future<int> _getTotalUnites() async {
    final etages = await FirebaseFirestore.instance
        .collection("etages")
        .where("immeubleId", isEqualTo: immeubleId)
        .get();

    int totalUnites = 0;

    for (var etage in etages.docs) {
      final unites = await FirebaseFirestore.instance
          .collection("unites")
          .where("etageId", isEqualTo: etage.id)
          .get();
      totalUnites += unites.size;
    }

    return totalUnites;
  }

  @override
  Widget build(BuildContext context) {
    final nom = immeubleData["nom"] ?? "Sans nom";
    final adresse = immeubleData["adresse"] ?? "Adresse inconnue";
    final imageUrl = immeubleData["imageUrl"] ?? "";
    final createdAt = immeubleData["createdAt"];

    return Scaffold(
      appBar: AppBar(
        title: Text(nom),
        backgroundColor: Colors.indigo,
        centerTitle: true,
      ),
      body: FutureBuilder(
        future: Future.wait([
          _getTotalEtages(),
          _getTotalUnites(),
        ]),
        builder: (context, AsyncSnapshot<List<int>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Erreur : ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          final totalEtages = snapshot.data?[0] ?? 0;
          final totalUnites = snapshot.data?[1] ?? 0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🏙️ Image de l’immeuble
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.grey[300],
                            height: 200,
                            child: const Icon(Icons.apartment, size: 80),
                          ),
                        )
                      : Container(
                          color: Colors.grey[300],
                          height: 200,
                          child: const Icon(Icons.apartment, size: 80),
                        ),
                ),
                const SizedBox(height: 20),

                // 🏠 Nom & adresse
                Text(
                  nom,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.indigo),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        adresse,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // 🗓️ Date de création
                Row(
                  children: [
                    const Icon(Icons.date_range, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text(
                      createdAt != null
                          ? (createdAt as Timestamp)
                              .toDate()
                              .toString()
                              .substring(0, 16)
                          : "Date inconnue",
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
                const SizedBox(height: 25),

                // 📊 Statistiques
                Card(
                  color: Colors.indigo.shade50,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            const Icon(Icons.layers, color: Colors.indigo),
                            const SizedBox(height: 6),
                            Text(
                              "$totalEtages",
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text("Étages"),
                          ],
                        ),
                        Column(
                          children: [
                            const Icon(Icons.home_work, color: Colors.indigo),
                            const SizedBox(height: 6),
                            Text(
                              "$totalUnites",
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text("Unités"),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // 🔘 Boutons d’action
                ElevatedButton.icon(
                  icon: const Icon(Icons.layers, color: Colors.white),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  label: const Text("Voir les étages",
                   style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white, // ✅ meilleure visibilité
                        )
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            EtageListScreen(immeubleId: immeubleId),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 15),

                ElevatedButton.icon(
                  icon: const Icon(Icons.edit, color: Colors.white),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  label: const Text("Modifier l’immeuble",
                  style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white, // ✅ meilleure visibilité
                        ),
                  ),
                  
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditImmeubleScreen(
                          id: immeubleId,
                          data: immeubleData,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
