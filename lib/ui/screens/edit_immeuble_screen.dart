import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditImmeubleScreen extends StatefulWidget {
  final String id;
  final Map<String, dynamic> data;

  const EditImmeubleScreen({
    super.key,
    required this.id,
    required this.data,
  });

  @override
  State<EditImmeubleScreen> createState() => _EditImmeubleScreenState();
}

class _EditImmeubleScreenState extends State<EditImmeubleScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController nomController;
  late TextEditingController adresseController;
  late TextEditingController nombreEtagesController;
  late TextEditingController imageUrlController;

  bool loading = false;
  final String defaultImage = "https://via.placeholder.com/300";

  @override
  void initState() {
    super.initState();
    nomController = TextEditingController(text: widget.data["nom"]);
    adresseController = TextEditingController(text: widget.data["adresse"]);
    nombreEtagesController = TextEditingController(
      text: widget.data["nombreEtages"].toString(),
    );
    imageUrlController =
        TextEditingController(text: widget.data["imageUrl"] ?? "");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Modifier l’immeuble"),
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
                  labelText: "Adresse",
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
                icon: const Icon(Icons.save),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: loading
                    ? null
                    : () async {
                        if (!_formKey.currentState!.validate()) return;

                        setState(() => loading = true);

                        await FirebaseFirestore.instance
                            .collection("immeubles")
                            .doc(widget.id)
                            .update({
                          "nom": nomController.text.trim(),
                          "adresse": adresseController.text.trim(),
                          "nombreEtages":
                              int.parse(nombreEtagesController.text.trim()),
                          "imageUrl": imageUrlController.text.isNotEmpty
                              ? imageUrlController.text.trim()
                              : defaultImage,
                        });

                        if (!mounted) return;
                        setState(() => loading = false);

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Immeuble modifié ✅"),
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
