import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddPaiementScreen extends StatefulWidget {
  const AddPaiementScreen({super.key});

  @override
  State<AddPaiementScreen> createState() => _AddPaiementScreenState();
}

class _AddPaiementScreenState extends State<AddPaiementScreen> {
  final _formKey = GlobalKey<FormState>();
  bool loading = false;

  String? locataireId;
  String? uniteId;
  String typePaiement = "mensuel";

  double montantTotal = 0;
  double montantPaye = 0;
  double loyer = 0;

  DateTime? datePaiement = DateTime.now();
  final notesController = TextEditingController();

  // 🔹 Liste des locataires
  Stream<QuerySnapshot> getLocataires() {
    return FirebaseFirestore.instance.collection('locataires').snapshots();
  }

  // 🔹 Charger contrat actif du locataire
  Future<void> loadContratActif(String locId) async {
    final query = await FirebaseFirestore.instance
        .collection("contrats")
        .where("locataireId", isEqualTo: locId)
        .where("statut", isEqualTo: "actif")
        .get();

    if (query.docs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Aucun contrat actif trouvé.")),
      );
      return;
    }

    final c = query.docs.first.data();

    uniteId = c["uniteId"];
    loyer = c["loyerMensuel"] * 1.0;
    montantTotal = loyer;

    setState(() {});
  }

  // 🔹 Sauvegarde
  Future<void> savePaiement() async {
    if (!_formKey.currentState!.validate() || locataireId == null || uniteId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs")),
      );
      return;
    }

    loading = true;
    setState(() {});

    bool retard = false;
    DateTime now = DateTime.now();

    // Si après le 5 du mois → retard
    if (datePaiement!.day > 5 && typePaiement == "mensuel") {
      retard = true;
    }

    try {
      await FirebaseFirestore.instance.collection("paiements").add({
        "locataireId": locataireId,
        "uniteId": uniteId,
        "datePaiement": Timestamp.fromDate(datePaiement!),
        "typePaiement": typePaiement,
        "montantTotal": montantTotal,
        "montantPaye": montantPaye,
        "retard": retard,
        "notes": notesController.text.trim(),
        "statut": montantPaye >= montantTotal ? "Payé" : "Partiel",
        "createdAt": FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Paiement enregistré avec succès ✔")),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    loading = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter un paiement"),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // LOCATAIRE
              StreamBuilder(
                stream: getLocataires(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const CircularProgressIndicator();
                  final locs = snapshot.data!.docs;

                  return DropdownButtonFormField<String>(
                    value: locataireId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: "Locataire"),
                    items: locs.map((doc) {
                      final d = doc.data() as Map<String, dynamic>;
                      return DropdownMenuItem(
                        value: doc.id,
                        child: Text(d["nom"]),
                      );
                    }).toList(),
                    onChanged: (v) async {
                      locataireId = v;
                      await loadContratActif(v!);
                    },
                    validator: (v) => v == null ? "Champ requis" : null,
                  );
                },
              ),

              const SizedBox(height: 15),

              // UNITÉ (affiché automatiquement)
              Container(
                padding: const EdgeInsets.all(12),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  uniteId == null ? "Unité : —" : "Unité liée : $uniteId",
                  style: const TextStyle(fontSize: 16),
                ),
              ),

              const SizedBox(height: 15),

              // TYPE DE PAIEMENT
              DropdownButtonFormField<String>(
                value: typePaiement,
                decoration: const InputDecoration(labelText: "Type de paiement"),
                items: const [
                  DropdownMenuItem(value: "mensuel", child: Text("Mensuel")),
                  DropdownMenuItem(value: "annuel", child: Text("Annuel")),
                  DropdownMenuItem(value: "partiel", child: Text("Partiel")),
                ],
                onChanged: (v) {
                  typePaiement = v!;
                  if (v == "annuel") {
                    montantTotal = loyer * 12;
                  } else if (v == "mensuel") {
                    montantTotal = loyer;
                  }
                  setState(() {});
                },
              ),

              const SizedBox(height: 15),

              // MONTANTS
              Text("Montant total : ${montantTotal.toStringAsFixed(0)} FCFA",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

              const SizedBox(height: 10),

              TextFormField(
                decoration: const InputDecoration(labelText: "Montant payé"),
                keyboardType: TextInputType.number,
                onChanged: (v) {
                  montantPaye = double.tryParse(v) ?? 0;
                  setState(() {});
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Notes (optionnel)",
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: Text(loading ? "Enregistrement..." : "Enregistrer"),
                  onPressed: loading ? null : savePaiement,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
