// lib/ui/screens/contrat_detail_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ContratDetailScreen extends StatelessWidget {
  final String contratId;
  final Map<String, dynamic> contratData;

  const ContratDetailScreen({super.key, required this.contratId, required this.contratData});

  Future<Map<String, dynamic>?> _getLocataire(String id) async {
    final doc = await FirebaseFirestore.instance.collection('locataires').doc(id).get();
    return doc.exists ? doc.data() : null;
  }

  Future<Map<String, dynamic>?> _getUnite(String id) async {
    final doc = await FirebaseFirestore.instance.collection('unites').doc(id).get();
    return doc.exists ? doc.data() : null;
  }

  Color _statutColor(String s) {
    switch (s.toLowerCase()) {
      case 'actif':
        return Colors.green;
      case 'expiré':
        return Colors.orange;
      case 'résilié':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateDebut = (contratData['dateDebut'] as Timestamp).toDate();
    final dateFin = (contratData['dateFin'] as Timestamp).toDate();
    final loyer = (contratData['loyerMensuel'] ?? 0).toDouble();
    final caution = (contratData['caution'] ?? 0).toDouble();
    final statut = (contratData['statut'] ?? "inconnu").toString();
    final description = (contratData['description'] ?? "").toString();
    final articles = List<Map<String, dynamic>>.from(contratData['articles'] ?? []);

    return Scaffold(
      appBar: AppBar(title: const Text("Détails du contrat"), backgroundColor: Colors.indigo),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.description, size: 34, color: Colors.indigo),
                const SizedBox(width: 12),
                Expanded(child: Text("Contrat n°$contratId", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
              ]),
              const SizedBox(height: 12),

              FutureBuilder<Map<String, dynamic>?>(future: _getLocataire(contratData['locataireId'] ?? ''), builder: (c, s) {
                if (!s.hasData) return const SizedBox();
                final loc = s.data;
                return ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(loc?['nom'] ?? "—"),
                  subtitle: Text("Téléphone: ${loc?['telephone'] ?? '—'}"),
                );
              }),

              FutureBuilder<Map<String, dynamic>?>(future: _getUnite(contratData['uniteId'] ?? ''), builder: (c, s) {
                if (!s.hasData) return const SizedBox();
                final u = s.data;
                return ListTile(
                  leading: const Icon(Icons.apartment),
                  title: Text(u?['nom'] ?? u?['type'] ?? "—"),
                  subtitle: Text("Loyer: ${u?['loyerMensuel'] ?? '—'} FCFA"),
                );
              }),

              const SizedBox(height: 8),
              ListTile(leading: const Icon(Icons.attach_money), title: Text("Loyer mensuel"), subtitle: Text("${loyer.toStringAsFixed(0)} FCFA")),
              ListTile(leading: const Icon(Icons.savings), title: Text("Caution"), subtitle: Text("${caution.toStringAsFixed(0)} FCFA")),
              ListTile(leading: const Icon(Icons.calendar_month), title: const Text("Période"), subtitle: Text("${dateDebut.day}/${dateDebut.month}/${dateDebut.year} → ${dateFin.day}/${dateFin.month}/${dateFin.year}")),

              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.flag),
                const SizedBox(width: 8),
                Text("Statut : ", style: const TextStyle(fontWeight: FontWeight.w600)),
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: _statutColor(statut).withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                  child: Text(statut.toUpperCase(), style: TextStyle(color: _statutColor(statut), fontWeight: FontWeight.bold)),
                )
              ]),

              const SizedBox(height: 12),
              const Text("Description / Observations", style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)), child: Text(description.isNotEmpty ? description : "—")),

              const SizedBox(height: 12),
              const Text("Articles du contrat", style: TextStyle(fontWeight: FontWeight.w600)),
              ...articles.map((a) => ListTile(title: Text(a['titre'] ?? ''), subtitle: Text(a['contenu'] ?? ''))).toList(),

              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text("Générer PDF (placeholder)"),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Fonction PDF à implémenter")));
                  },
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
