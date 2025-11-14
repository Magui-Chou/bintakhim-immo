import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EditUniteScreen extends StatefulWidget {
  final String id;
  final Map<String, dynamic> data;

  const EditUniteScreen({
    super.key,
    required this.id,
    required this.data,
  });

  @override
  State<EditUniteScreen> createState() => _EditUniteScreenState();
}

class _EditUniteScreenState extends State<EditUniteScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nomController;
  late TextEditingController loyerController;
  late TextEditingController proprietaireController;

  bool occupe = false;
  late String type;
  String? locataireId;
  bool loading = false;

  final List<String> types = ["Studio", "F1", "F2", "F3", "Entrepôt"];

  @override
  void initState() {
    super.initState();
    nomController = TextEditingController(text: widget.data["nom"] ?? "");
    loyerController =
        TextEditingController(text: widget.data["loyerMensuel"].toString());
    proprietaireController =
        TextEditingController(text: widget.data["proprietaireId"] ?? "");
    occupe = widget.data["occupe"] ?? false;
    type = widget.data["type"] ?? "F1";
    locataireId = widget.data["locataireId"]?.isNotEmpty == true
        ? widget.data["locataireId"]
        : null;
  }

  /// 🔹 Récupère tous les locataires libres (sans unité)
  Stream<QuerySnapshot> getLocatairesDisponibles() {
    return FirebaseFirestore.instance
        .collection('locataires')
        .where('uniteId', isEqualTo: "")
        .snapshots();
  }

  Future<void> _updateUnite() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      // 🔹 Si un locataire est sélectionné → unité occupée
      occupe = locataireId != null;

      // 🔁 On récupère l’ancien locataire pour libérer l’unité s’il y en avait un
      final ancienLocataireId = widget.data["locataireId"];

      if (ancienLocataireId != null && ancienLocataireId.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection("locataires")
            .doc(ancienLocataireId)
            .update({"uniteId": ""});
      }

      // 🔁 Si un nouveau locataire est choisi → on lie l’unité
      if (locataireId != null && locataireId!.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection("locataires")
            .doc(locataireId)
            .update({"uniteId": widget.id});
      }

      // ✅ Mise à jour de l’unité
      await FirebaseFirestore.instance.collection("unites").doc(widget.id).update({
        "nom": nomController.text.trim(),
        "type": type,
        "loyerMensuel": double.parse(loyerController.text.trim()),
        "proprietaireId": proprietaireController.text.trim(),
        "occupe": occupe,
        "locataireId": locataireId ?? "",
        "updatedAt": FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Unité mise à jour avec succès"),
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
        title: const Text("Modifier une unité"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 🔹 Nom
              TextFormField(
                controller: nomController,
                decoration: const InputDecoration(
                  labelText: "Nom de l’unité",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v!.isEmpty ? "Le nom de l’unité est requis" : null,
              ),
              const SizedBox(height: 16),

              // 🔹 Type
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
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Attribuer un locataire (optionnel)",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 8),
              StreamBuilder<QuerySnapshot>(
                stream: getLocatairesDisponibles(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final locataires = snapshot.data?.docs ?? [];
                  final allOptions = [
                    DropdownMenuItem<String>(
                      value: "",
                      child: Text(
                        "Aucun locataire (disponible)",
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                    ...locataires.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return DropdownMenuItem<String>(
                        value: doc.id,
                        child: Text("${data['nom']} - ${data['telephone']}"),
                      );
                    })
                  ];

                  return DropdownButtonFormField<String>(
                    value: locataireId ?? "",
                    items: allOptions,
                    onChanged: (v) => setState(() {
                      locataireId = v!.isEmpty ? null : v;
                    }),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // 🟢 Statut (automatique)
              Row(
                children: [
                  Checkbox(value: occupe, onChanged: null),
                  Text(
                    occupe ? "Unité occupée" : "Disponible",
                    style: TextStyle(
                      color: occupe ? Colors.orange : Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 🔘 Bouton
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: Text(
                    loading ? "Mise à jour..." : "Enregistrer les modifications",
                    style: const TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: loading ? null : _updateUnite,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
