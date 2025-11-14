import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddLocataireScreen extends StatefulWidget {
  const AddLocataireScreen({super.key});

  @override
  State<AddLocataireScreen> createState() => _AddLocataireScreenState();
}

class _AddLocataireScreenState extends State<AddLocataireScreen> {
  final _formKey = GlobalKey<FormState>();

  final nomController = TextEditingController();
  final telephoneController = TextEditingController();
  final emailController = TextEditingController();
  final adresseController = TextEditingController();

  String? uniteId; // 🔗 unité choisie
  bool loading = false;

  /// 🔹 Récupère toutes les unités non occupées
  Stream<QuerySnapshot> getUnitesDisponibles() {
    return FirebaseFirestore.instance
        .collection('unites')
        .where('occupe', isEqualTo: false)
        .snapshots();
  }

  Future<void> _enregistrerLocataire() async {
    if (!_formKey.currentState!.validate() || uniteId == null) return;

    setState(() => loading = true);

    try {
      // 🔹 Création du locataire
      final docRef = await FirebaseFirestore.instance.collection('locataires').add({
        'nom': nomController.text.trim(),
        'telephone': telephoneController.text.trim(),
        'email': emailController.text.trim(),
        'adresse': adresseController.text.trim(),
        'uniteId': uniteId,
        'contratId': '', // on ajoutera plus tard la gestion des contrats
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 🔹 Mise à jour de l’unité choisie
      await FirebaseFirestore.instance.collection('unites').doc(uniteId).update({
        'occupe': true,
        'locataireId': docRef.id,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Locataire enregistré avec succès"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red),
      );
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter un locataire"),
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
              // 🏠 Sélection de l’unité
              const Text("Sélectionner une unité disponible"),
              const SizedBox(height: 8),
              StreamBuilder<QuerySnapshot>(
                stream: getUnitesDisponibles(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final unites = snapshot.data!.docs;

                  if (unites.isEmpty) {
                    return const Text(
                      "Aucune unité disponible pour le moment.",
                      style: TextStyle(color: Colors.redAccent),
                    );
                  }

                  return DropdownButtonFormField<String>(
                    value: uniteId,
                    isExpanded: true,
                    hint: const Text("Choisissez une unité"),
                    items: unites.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return DropdownMenuItem(
                        value: doc.id,
                        child: Text(
                          "${data['nom'] ?? data['type']} - ${data['loyerMensuel']} FCFA",
                        ),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => uniteId = val),
                    validator: (v) =>
                        v == null ? "Veuillez sélectionner une unité" : null,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // 👤 Nom complet
              TextFormField(
                controller: nomController,
                decoration: const InputDecoration(
                  labelText: "Nom complet",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? "Nom requis" : null,
              ),
              const SizedBox(height: 16),

              // 📞 Téléphone
              TextFormField(
                controller: telephoneController,
                decoration: const InputDecoration(
                  labelText: "Téléphone",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (v) => v!.isEmpty ? "Téléphone requis" : null,
              ),
              const SizedBox(height: 16),

              // 📧 Email
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: "Email (facultatif)",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // 📍 Adresse
              TextFormField(
                controller: adresseController,
                decoration: const InputDecoration(
                  labelText: "Adresse (facultatif)",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              // 🔘 Bouton d’enregistrement
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.person_add),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: loading ? null : _enregistrerLocataire,
                  label: Text(
                    loading ? "Enregistrement..." : "Ajouter le locataire",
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
