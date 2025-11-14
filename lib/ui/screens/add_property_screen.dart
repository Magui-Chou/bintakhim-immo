import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  final _formKey = GlobalKey<FormState>();

  final ownerNameController = TextEditingController();
  final addressController = TextEditingController();
  final priceController = TextEditingController();
  final imageUrlController = TextEditingController();
  final descriptionController = TextEditingController(); // 🆕 description

  bool loading = false;

  @override
  Widget build(BuildContext context) {
    const defaultImage = "https://via.placeholder.com/200";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter un bien"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 🖼️ Aperçu image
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

              // 🏠 Nom du propriétaire
              TextFormField(
                controller: ownerNameController,
                decoration: const InputDecoration(
                  labelText: "Nom du propriétaire",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),

              // 📍 Adresse
              TextFormField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: "Adresse du bien",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),

              // 💰 Prix
              TextFormField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Prix du bien (en FCFA)",
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return "Champ requis";
                  if (int.tryParse(v) == null) return "Entrez un nombre valide";
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 📝 Description
              TextFormField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Description du bien",
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // 🌄 Image URL
              TextFormField(
                controller: imageUrlController,
                decoration: const InputDecoration(
                  labelText: "URL de l'image (optionnelle)",
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),

              // 🔘 Bouton Ajouter
              ElevatedButton.icon(
                icon: const Icon(Icons.add_home_outlined),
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
                              .collection("properties")
                              .add({
                            "ownerName": ownerNameController.text.trim(),
                            "address": addressController.text.trim(),
                            "price": int.parse(priceController.text.trim()),
                            "description": descriptionController.text.trim(), // ✅ ajouté
                            "imageUrl": imageUrlController.text.isNotEmpty
                                ? imageUrlController.text.trim()
                                : defaultImage,
                            "createdAt": FieldValue.serverTimestamp(),
                          });

                          if (!mounted) return;
                          setState(() => loading = false);

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Bien ajouté avec succès ✅"),
                              backgroundColor: Colors.green,
                            ),
                          );

                          Navigator.pop(context);
                        } catch (e) {
                          setState(() => loading = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text("Erreur lors de l’ajout du bien ❌\n$e"),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        }
                      },
                label: Text(
                  loading ? "Ajout en cours..." : "Ajouter le bien",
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
