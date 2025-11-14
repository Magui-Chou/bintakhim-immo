import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'immeuble_list_screen.dart';
import 'locataire_list_screen.dart';
import 'contrat_list_screen.dart';
import 'paiement_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// 🔥 Vérification automatique des contrats expirés
  Future<void> _autoExpireContrats() async {
    final today = DateTime.now();

    final contrats = await FirebaseFirestore.instance.collection("contrats").get();
    final firestore = FirebaseFirestore.instance;

    for (var doc in contrats.docs) {
      final data = doc.data();
      final dateFin = (data["dateFin"] as Timestamp).toDate();

      if (dateFin.isBefore(today) && data["statut"] == "actif") {
        await firestore.collection("contrats").doc(doc.id).update({"statut": "expiré"});

        /// 🔥 Libérer automatiquement l’unité
        await firestore.collection("unites").doc(data["uniteId"]).update({
          "occupe": false,
          "locataireId": "",
          "contratId": "",
        });
      }
    }
  }

  /// 🔹 Statistiques en temps réel
  Map<String, int> computeStats(QuerySnapshot snap) {
    final docs = snap.docs;

    final total = docs.length;
    final occupees = docs.where((d) => d["occupe"] == true).length;
    final libres = total - occupees;

    return {"total": total, "occupees": occupees, "libres": libres};
  }

  @override
  Widget build(BuildContext context) {
    _autoExpireContrats(); // auto-diagnostic

    return Scaffold(
      appBar: AppBar(
        title: const Text("🏠 Tableau de bord"),
        backgroundColor: Colors.indigo,
        centerTitle: true,
        foregroundColor: Colors.white,
      ),

      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.indigo),
              child: Center(
                child: Text(
                  "Menu principal",
                  style: TextStyle(color: Colors.white, fontSize: 20),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.apartment, color: Colors.indigo),
              title: const Text("Immeubles"),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ImmeubleListScreen())),
            ),
            ListTile(
              leading: const Icon(Icons.people, color: Colors.indigo),
              title: const Text("Locataires"),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const LocataireListScreen())),
            ),
            ListTile(
              leading: const Icon(Icons.description, color: Colors.indigo),
              title: const Text("Contrats"),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ContratListScreen())),
            ),
            ListTile(
              leading: const Icon(Icons.payments, color: Colors.indigo),
              title: const Text("Paiements"),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const PaiementListScreen())),
            ),
          ],
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("unites").snapshots(),
        builder: (_, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final stats = computeStats(snap.data!);

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "📊 Statistiques des unités",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _statCard("Totales", stats["total"]!, Colors.blue),
                    _statCard("Occupées", stats["occupees"]!, Colors.orange),
                    _statCard("Libres", stats["libres"]!, Colors.green),
                  ],
                ),

                const SizedBox(height: 30),
                const Divider(),
                const SizedBox(height: 20),

                const Text(
                  "📁 Navigation rapide",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.indigo,
                  ),
                ),
                const SizedBox(height: 20),

                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    childAspectRatio: 1.1,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    children: [
                      _navCard(context, "Immeubles", Icons.apartment, Colors.blue,
                          const ImmeubleListScreen()),
                      _navCard(context, "Locataires", Icons.people,
                          Colors.indigo, const LocataireListScreen()),
                      _navCard(context, "Contrats", Icons.description, Colors.teal,
                          const ContratListScreen()),
                      _navCard(context, "Paiements", Icons.payments,
                          Colors.green, const PaiementListScreen()),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statCard(String title, int value, Color color) {
    return Container(
      width: 110,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Column(
        children: [
          Text("$value",
              style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 5),
          Text(title, style: TextStyle(fontSize: 15, color: color)),
        ],
      ),
    );
  }

  Widget _navCard(
      BuildContext context, String title, IconData icon, Color color, Widget page) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 10),
              Text(
                title,
                style:
                    TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
