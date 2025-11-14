import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddUniteScreen extends StatefulWidget {
  final String etageId; // 🔗 L'étage auquel appartient l’unité

  const AddUniteScreen({super.key, required this.etageId});

  @override
  State<AddUniteScreen> createState() => _AddUniteScreenState();
}

class _AddUniteScreenState extends State<AddUniteScreen> {
  final _formKey = GlobalKey<FormState>();
  final nomController = TextEditingController();
  final loyerController = TextEditingController();
  final proprietaireController = TextEditingController();

  String type = "F1";
  bool occupe = false;
  String? locataireId;
  bool loading = false;

  final List<String> types = ["Studio", "F1", "F2", "F3", "Entrepôt"];

  /// 🔹 Récupère la liste des locataires existants (sans unité attribuée)
  Stream<QuerySnapshot> getLocatairesDisponibles() {
    return FirebaseFirestore.instance
        .collection('locataires')
        .where('uniteId', isEqualTo: "")
        .snapshots();
  }

  Future<void> _ajouterUnite() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      // Si un locataire est sélectionné, on coche automatiquement "occupé"
      occupe = locataireId != null;

      final docRef = await FirebaseFirestore.instance.collection('unites').add({
        'etageId': widget.etageId,
        'nom': nomController.text.trim(),
        'type': type,
        'loyerMensuel': double.parse(loyerController.text.trim()),
        'occupe': occupe,
        'proprietaireId': proprietaireController.text.trim(),
        'locataireId': locataireId ?? "",
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 🔁 Si un locataire est choisi, mise à jour automatique du locataire
      if (locataireId != null) {
        await FirebaseFirestore.instance
            .collection('locataires')
            .doc(locataireId)
            .update({
          'uniteId': docRef.id,
        });
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Unité ajoutée avec succès"),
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
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter une unité"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🏷 Nom
              TextFormField(
                controller: nomController,
                decoration: const InputDecoration(
                  labelText: "Nom de l’unité (ex : A1, Studio RDC...)",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? "Veuillez entrer un nom" : null,
              ),
              const SizedBox(height: 16),

              // 🏢 Type
              DropdownButtonFormField<String>(
                value: type,
                items: types
                    .map((t) =>
                        DropdownMenuItem(value: t, child: Text(t.toUpperCase())))
                    .toList(),
                onChanged: (v) => setState(() => type = v!),
                decoration: const InputDecoration(
                  labelText: "Type d’unité",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // 💰 Loyer
              TextFormField(
                controller: loyerController,
                decoration: const InputDecoration(
                  labelText: "Loyer mensuel (FCFA)",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return "Champ requis";
                  if (double.tryParse(v) == null) return "Entrez un nombre valide";
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 👑 Propriétaire
              TextFormField(
                controller: proprietaireController,
                decoration: const InputDecoration(
                  labelText: "Nom du propriétaire",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),

              // 👤 Locataire
              const Text("Attribuer un locataire (optionnel)"),
              const SizedBox(height: 8),
              StreamBuilder<QuerySnapshot>(
                stream: getLocatairesDisponibles(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final locataires = snapshot.data?.docs ?? [];
                  if (locataires.isEmpty) {
                    return const Text(
                      "Aucun locataire disponible.",
                      style: TextStyle(color: Colors.grey),
                    );
                  }

                  return DropdownButtonFormField<String>(
                    value: locataireId,
                    hint: const Text("Choisir un locataire"),
                    items: locataires.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return DropdownMenuItem(
                        value: doc.id,
                        child: Text("${data['nom']} - ${data['telephone']}"),
                      );
                    }).toList(),
                    onChanged: (v) => setState(() => locataireId = v),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // 🔘 Statut (désactivé, automatique)
              Row(
                children: [
                  Checkbox(
                    value: occupe,
                    onChanged: null, // Désactivé car automatique
                  ),
                  Text(
                    locataireId != null
                        ? "L’unité sera marquée comme occupée"
                        : "Disponible (aucun locataire)",
                    style: TextStyle(
                      color: locataireId != null ? Colors.orange : Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ✅ Bouton d’enregistrement
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add_home),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: loading ? null : _ajouterUnite,
                  label: Text(
                    loading ? "Enregistrement..." : "Ajouter l’unité",
                    style: const TextStyle(fontSize: 16, color: Colors.white),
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
