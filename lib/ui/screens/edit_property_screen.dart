import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditPropertyScreen extends StatefulWidget {
  final String id;
  final Map<String, dynamic> data;

  const EditPropertyScreen({
    super.key,
    required this.id,
    required this.data,
  });

  @override
  State<EditPropertyScreen> createState() => _EditPropertyScreenState();
}

class _EditPropertyScreenState extends State<EditPropertyScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController addressController;
  late TextEditingController priceController;
  late TextEditingController imageUrlController;
  late TextEditingController descriptionController; // 🆕 Description

  bool loading = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.data["ownerName"]);
    addressController = TextEditingController(text: widget.data["address"]);
    priceController =
        TextEditingController(text: widget.data["price"]?.toString() ?? "");
    imageUrlController =
        TextEditingController(text: widget.data["imageUrl"] ?? "");
    descriptionController =
        TextEditingController(text: widget.data["description"] ?? ""); // ✅
  }

  @override
  Widget build(BuildContext context) {
    const defaultImage = "https://via.placeholder.com/200";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Modifier le bien"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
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

              // Nom du propriétaire
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Nom du propriétaire",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),

              // Adresse
              TextFormField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: "Adresse du bien",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),

              // Prix
              TextFormField(
                controller: priceController,
                decoration: const InputDecoration(
                  labelText: "Prix du bien (en FCFA)",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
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

              // URL image
              TextFormField(
                controller: imageUrlController,
                decoration: const InputDecoration(
                  labelText: "URL de l'image (optionnelle)",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              // 🧡 Bouton d’enregistrement
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: loading
                    ? null
                    : () async {
                        if (!_formKey.currentState!.validate()) return;

                        setState(() => loading = true);

                        await FirebaseFirestore.instance
                            .collection("properties")
                            .doc(widget.id)
                            .update({
                          "ownerName": nameController.text.trim(),
                          "address": addressController.text.trim(),
                          "price": int.parse(priceController.text.trim()),
                          "description":
                              descriptionController.text.trim(), // ✅ ajouté
                          "imageUrl": imageUrlController.text.isNotEmpty
                              ? imageUrlController.text.trim()
                              : defaultImage,
                        });

                        if (!mounted) return;
                        setState(() => loading = false);

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Bien mis à jour ✅"),
                            backgroundColor: Colors.green,
                          ),
                        );

                        Navigator.pop(context);
                      },
                label: Text(
                  loading ? "Enregistrement..." : "Mettre à jour",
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
