import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddContratScreen extends StatefulWidget {
  const AddContratScreen({super.key});

  @override
  State<AddContratScreen> createState() => _AddContratScreenState();
}

class _AddContratScreenState extends State<AddContratScreen> {
  final _formKey = GlobalKey<FormState>();
  bool loading = false;

  String? locataireId;
  String? uniteId;
  double loyerMensuel = 0;

  DateTime? dateDebut;
  DateTime? dateFin;

  final cautionController = TextEditingController();
  final descriptionController = TextEditingController();

  List<Map<String, dynamic>> articles = [];

  /// 🔥 Liste des locataires
  Stream<QuerySnapshot> getLocataires() {
    return FirebaseFirestore.instance
        .collection('locataires')
        .orderBy('nom')
        .snapshots();
  }

  /// 🔥 Retourne l’unité actuelle du locataire (si existe)
  Future<String?> getUniteDuLocataire(String locId) async {
    final q = await FirebaseFirestore.instance
        .collection("unites")
        .where("locataireId", isEqualTo: locId)
        .limit(1)
        .get();

    if (q.docs.isEmpty) return null;
    return q.docs.first.id;
  }

  /// 🔥 Récupère TOUTES les unités, puis filtre localement
  Stream<List<QueryDocumentSnapshot>> getUnitesPourLocataire() async* {
    await for (final snapshot
        in FirebaseFirestore.instance.collection('unites').snapshots()) {
      final docs = snapshot.docs;

      if (locataireId == null) {
        // Locataire pas encore choisi → afficher unités libres uniquement
        yield docs.where((d) => d["occupe"] == false).toList();
      } else {
        // Filtrer :
        // - unités libres (occupe = false)
        // - unité déjà attribuée à ce locataire (occupe = true AND locataireId = locataireId)
        yield docs.where((d) {
          final occupe = d["occupe"] == true;
          final locId = d["locataireId"];

          return (!occupe) || (locId == locataireId);
        }).toList();
      }
    }
  }

  /// 🔹 Sélection de date
  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          dateDebut = picked;
        } else {
          dateFin = picked;
        }
      });
    }
  }

  /// 🔹 Ajouter un article
  void _addArticle() {
    final titre = TextEditingController();
    final contenu = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Ajouter un article"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titre, decoration: const InputDecoration(labelText: "Titre")),
              TextField(
                controller: contenu,
                decoration: const InputDecoration(labelText: "Contenu"),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text("Annuler"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text("Ajouter"),
              onPressed: () {
                setState(() {
                  articles.add({"titre": titre.text.trim(), "contenu": contenu.text.trim()});
                });
                Navigator.pop(context);
              },
            )
          ],
        );
      },
    );
  }

  /// 🔥 Enregistrer le contrat (contrat unique professionnel)
  Future<void> _saveContrat() async {
    if (!_formKey.currentState!.validate() ||
        locataireId == null ||
        uniteId == null ||
        dateDebut == null ||
        dateFin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs obligatoires")),
      );
      return;
    }

    if (dateFin!.isBefore(dateDebut!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("La date de fin doit être après la date de début")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      // 🔥 Création du contrat
      final contratRef =
          await FirebaseFirestore.instance.collection("contrats").add({
        "locataireId": locataireId,
        "uniteId": uniteId,
        "dateDebut": Timestamp.fromDate(dateDebut!),
        "dateFin": Timestamp.fromDate(dateFin!),
        "loyerMensuel": loyerMensuel,
        "caution": double.tryParse(cautionController.text) ?? 0,
        "description": descriptionController.text.trim(),
        "articles": articles,
        "statut": "actif",
        "createdAt": FieldValue.serverTimestamp(),
      });

      // 🔥 Marquer l’unité OCCUPÉE (contrat unique)
      await FirebaseFirestore.instance.collection("unites").doc(uniteId).update({
        "occupe": true,
        "locataireId": locataireId,
        "contratId": contratRef.id,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Contrat ajouté avec succès ✔")),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e")),
      );
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Créer un contrat"),
        backgroundColor: Colors.indigo,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ------------ Locataire ------------
              const Text("Locataire"),
              const SizedBox(height: 5),
              StreamBuilder<QuerySnapshot>(
                stream: getLocataires(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  final locataires = snapshot.data!.docs;

                  return DropdownButtonFormField<String>(
                    value: locataireId,
                    isExpanded: true,
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                    items: locataires.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return DropdownMenuItem(
                        value: doc.id,
                        child: Text(data["nom"]),
                      );
                    }).toList(),
                    onChanged: (v) {
                      setState(() {
                        locataireId = v;
                        uniteId = null; // réinitialiser
                      });
                    },
                    validator: (v) => v == null ? "Choisir un locataire" : null,
                  );
                },
              ),

              const SizedBox(height: 20),

              // ------------ Unité (filtrage dynamique) ------------
              const Text("Unité"),
              const SizedBox(height: 5),

              StreamBuilder<List<QueryDocumentSnapshot>>(
                stream: getUnitesPourLocataire(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  final unites = snapshot.data!;

                  if (unites.isEmpty) {
                    return const Text(
                      "Aucune unité disponible",
                      style: TextStyle(color: Colors.red),
                    );
                  }

                  return DropdownButtonFormField<String>(
                    value: uniteId,
                    isExpanded: true,
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                    items: unites.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return DropdownMenuItem(
                        value: doc.id,
                        child: Text("${data['nom']} - ${data['loyerMensuel']} FCFA"),
                      );
                    }).toList(),
                    onChanged: (v) async {
                      uniteId = v;

                      final doc = await FirebaseFirestore.instance
                          .collection("unites")
                          .doc(v)
                          .get();

                      loyerMensuel = (doc['loyerMensuel'] ?? 0).toDouble();

                      setState(() {});
                    },
                    validator: (v) => v == null ? "Choisir une unité" : null,
                  );
                },
              ),

              const SizedBox(height: 20),

              Text(
                "Loyer : ${loyerMensuel.toStringAsFixed(0)} FCFA",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              // ------------ Dates ------------
              Row(
                children: [
                Expanded(
                  child: ListTile(
                    title: Text(dateDebut == null
                        ? "Date début"
                        : "${dateDebut!.day}/${dateDebut!.month}/${dateDebut!.year}"),
                    onTap: () => _selectDate(context, true),
                  ),
                ),
                Expanded(
                  child: ListTile(
                    title: Text(dateFin == null
                        ? "Date fin"
                        : "${dateFin!.day}/${dateFin!.month}/${dateFin!.year}"),
                    onTap: () => _selectDate(context, false),
                  ),
                ),
              ]),

              const SizedBox(height: 20),

              // ------------ Caution ------------
              TextFormField(
                controller: cautionController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Caution",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              // ------------ Description ------------
              TextFormField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Description / Observations",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              // ------------ Articles ------------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Articles du contrat"),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: _addArticle,
                  ),
                ],
              ),

              ...articles.map(
                (a) => ListTile(
                  title: Text(a["titre"]),
                  subtitle: Text(a["contenu"]),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      setState(() => articles.remove(a));
                    },
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ------------ BTN ENREGISTRER ------------
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: Text(loading ? "Enregistrement..." : "Enregistrer"),
                  onPressed: loading ? null : _saveContrat,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
