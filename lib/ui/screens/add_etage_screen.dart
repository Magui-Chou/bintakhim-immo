import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddEtageScreen extends StatefulWidget {
  final String immeubleId;

  const AddEtageScreen({super.key, required this.immeubleId});

  @override
  State<AddEtageScreen> createState() => _AddEtageScreenState();
}

class _AddEtageScreenState extends State<AddEtageScreen> {
  final _formKey = GlobalKey<FormState>();
  bool loading = false;
  int? selectedNumero;

  final List<Map<String, dynamic>> etages = List.generate(
    10,
    (i) => {
      "label": i == 0 ? "Rez-de-chaussée (RDC)" : "$iᵉ étage",
      "numero": i,
    },
  );

  Future<void> _ajouterEtage() async {
    if (selectedNumero == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez sélectionner un étage."),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      // 🔹 Récupérer l’immeuble pour connaître le nombre max d’étages autorisé
      final immeubleDoc = await FirebaseFirestore.instance
          .collection('immeubles')
          .doc(widget.immeubleId)
          .get();

      if (!immeubleDoc.exists) {
        throw Exception("Immeuble introuvable !");
      }

      final data = immeubleDoc.data()!;
      final maxEtages = data['nombreEtages'] ?? 0;

      // 🔹 Vérifier combien d’étages existent déjà
      final etagesExistants = await FirebaseFirestore.instance
          .collection("etages")
          .where("immeubleId", isEqualTo: widget.immeubleId)
          .get();

      if (etagesExistants.docs.length >= maxEtages) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "⚠️ Vous avez déjà atteint le nombre maximum d’étages ($maxEtages) pour cet immeuble.",
            ),
            backgroundColor: Colors.orange,
          ),
        );
        setState(() => loading = false);
        return;
      }

      // 🔹 Vérifier doublon (même numéro d’étage)
      final doublon = await FirebaseFirestore.instance
          .collection("etages")
          .where("immeubleId", isEqualTo: widget.immeubleId)
          .where("numero", isEqualTo: selectedNumero)
          .get();

      if (doublon.docs.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("⚠️ Cet étage existe déjà dans cet immeuble."),
            backgroundColor: Colors.redAccent,
          ),
        );
        setState(() => loading = false);
        return;
      }

      // ✅ Ajouter l’étage
      await FirebaseFirestore.instance.collection("etages").add({
        "immeubleId": widget.immeubleId,
        "numero": selectedNumero,
        "createdAt": FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Étage ajouté avec succès ✅"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur : $e"),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter un étage"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Text(
                "Sélectionnez le numéro de l’étage",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<int>(
                value: selectedNumero,
                hint: const Text("Choisir un étage"),
                items: etages
                    .map(
                      (e) => DropdownMenuItem<int>(
                        value: e["numero"],
                        child: Text(e["label"]),
                      ),
                    )
                    .toList(),
                onChanged: (val) => setState(() => selectedNumero = val),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: loading ? null : _ajouterEtage,
                  label: Text(
                    loading ? "Ajout en cours..." : "Ajouter l’étage",
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
