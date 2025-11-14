import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddImmeubleScreen extends StatefulWidget {
  const AddImmeubleScreen({super.key});

  @override
  State<AddImmeubleScreen> createState() => _AddImmeubleScreenState();
}

class _AddImmeubleScreenState extends State<AddImmeubleScreen> {
  final _formKey = GlobalKey<FormState>();
  final nomController = TextEditingController();
  final adresseController = TextEditingController();
  final nombreEtagesController = TextEditingController();
  final imageUrlController = TextEditingController();

  bool loading = false;
  final String defaultImage = "https://via.placeholder.com/300";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter un immeuble"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  imageUrlController.text.isNotEmpty
                      ? imageUrlController.text
                      : defaultImage,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Image.network(
                    defaultImage,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: nomController,
                decoration: const InputDecoration(
                  labelText: "Nom de l’immeuble",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: adresseController,
                decoration: const InputDecoration(
                  labelText: "Adresse de l’immeuble",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: nombreEtagesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Nombre d’étages",
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return "Champ requis";
                  if (int.tryParse(v) == null) return "Entrez un nombre valide";
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: imageUrlController,
                decoration: const InputDecoration(
                  labelText: "URL de l’image (optionnelle)",
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),

              ElevatedButton.icon(
                icon: const Icon(Icons.add_business),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: loading
                    ? null
                    : () async {
                        if (!_formKey.currentState!.validate()) return;

                        setState(() => loading = true);

                        try {
                          await FirebaseFirestore.instance
                              .collection("immeubles")
                              .add({
                            "nom": nomController.text.trim(),
                            "adresse": adresseController.text.trim(),
                            "nombreEtages":
                                int.parse(nombreEtagesController.text.trim()),
                            "imageUrl": imageUrlController.text.isNotEmpty
                                ? imageUrlController.text.trim()
                                : defaultImage,
                            "createdAt": FieldValue.serverTimestamp(),
                          });

                          setState(() => loading = false);
                          if (!mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Immeuble ajouté ✅"),
                              backgroundColor: Colors.green,
                            ),
                          );
                          Navigator.pop(context);
                        } catch (e) {
                          setState(() => loading = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Erreur ❌ : $e"),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                label: Text(
                  loading ? "Ajout en cours..." : "Ajouter l’immeuble",
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
