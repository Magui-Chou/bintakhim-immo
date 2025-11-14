// lib/ui/screens/edit_contrat_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EditContratScreen extends StatefulWidget {
  final String contratId;
  final Map<String, dynamic> contratData;

  const EditContratScreen({
    super.key,
    required this.contratId,
    required this.contratData,
  });

  @override
  State<EditContratScreen> createState() => _EditContratScreenState();
}

class _EditContratScreenState extends State<EditContratScreen> {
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
  String statut = "actif";

  @override
  void initState() {
    super.initState();
    final data = widget.contratData;
    locataireId = data['locataireId'];
    uniteId = data['uniteId'];
    loyerMensuel = (data['loyerMensuel'] ?? 0).toDouble();
    dateDebut = (data['dateDebut'] as Timestamp).toDate();
    dateFin = (data['dateFin'] as Timestamp).toDate();
    cautionController.text = (data['caution'] ?? "").toString();
    descriptionController.text = (data['description'] ?? "").toString();
    articles = List<Map<String, dynamic>>.from(data['articles'] ?? []);
    statut = (data['statut'] ?? "actif").toString();
  }

  Stream<QuerySnapshot> getLocataires() => FirebaseFirestore.instance.collection('locataires').orderBy('nom').snapshots();

  /// Unités : libres + éventuellement l’unité actuelle du contrat
  Stream<List<QueryDocumentSnapshot>> getUnitesPourEdition() async* {
    await for (final s in FirebaseFirestore.instance.collection('unites').snapshots()) {
      final docs = s.docs;
      yield docs.where((d) {
        final occ = d['occupe'] == true;
        final id = d.id;
        return (!occ) || id == uniteId;
      }).toList();
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2022), lastDate: DateTime(2100));
    if (picked != null) {
      setState(() {
        if (isStart) dateDebut = picked;
        else dateFin = picked;
      });
    }
  }

  void _addArticle() {
    final titre = TextEditingController();
    final contenu = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Ajouter un article"),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: titre, decoration: const InputDecoration(labelText: "Titre")),
          TextField(controller: contenu, decoration: const InputDecoration(labelText: "Contenu"), maxLines: 3),
        ]),
        actions: [
          TextButton(child: const Text("Annuler"), onPressed: () => Navigator.pop(context)),
          ElevatedButton(
            child: const Text("Ajouter"),
            onPressed: () {
              setState(() => articles.add({"titre": titre.text.trim(), "contenu": contenu.text.trim()}));
              Navigator.pop(context);
            },
          )
        ],
      ),
    );
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate() || locataireId == null || uniteId == null || dateDebut == null || dateFin == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Veuillez remplir tous les champs obligatoires")));
      return;
    }
    if (dateFin!.isBefore(dateDebut!)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Date de fin doit être après la date de début")));
      return;
    }

    setState(() => loading = true);
    final firestore = FirebaseFirestore.instance;

    try {
      // Récupérer contrat original pour connaître l'ancienne unité
      final contratRef = firestore.collection("contrats").doc(widget.contratId);
      final contratDoc = await contratRef.get();
      final ancien = contratDoc.exists ? contratDoc.data() as Map<String, dynamic> : null;
      final ancienUniteId = ancien?['uniteId'] ?? "";

      // 1. Si l'unité a changé -> libérer l'ancienne unité (si existante) et marquer la nouvelle comme occupée
      if (ancienUniteId != uniteId) {
        if (ancienUniteId != null && ancienUniteId.toString().isNotEmpty) {
          final ancienUniteRef = firestore.collection("unites").doc(ancienUniteId);
          final aDoc = await ancienUniteRef.get();
          if (aDoc.exists) {
            await ancienUniteRef.update({
              "occupe": false,
              "locataireId": "",
              "contratId": "",
              "contratActif": false,
            });
          }
        }

        // Marquer nouvelle unité
        final nouvelleRef = firestore.collection("unites").doc(uniteId);
        final nDoc = await nouvelleRef.get();
        if (nDoc.exists) {
          await nouvelleRef.update({
            "occupe": true,
            "locataireId": locataireId,
            "contratId": widget.contratId,
            "contratActif": statut == "actif",
          });
        }
      } else {
        // unité inchangée -> mettre à jour l’état du contrat associé à l’unité
        if (uniteId != null && uniteId!.isNotEmpty) {
          final uRef = firestore.collection("unites").doc(uniteId);
          final uDoc = await uRef.get();
          if (uDoc.exists) {
            await uRef.update({
              "locataireId": locataireId,
              "contratId": widget.contratId,
              "contratActif": statut == "actif",
            });
          }
        }
      }

      // 2. Mettre à jour le document contrat
      await contratRef.update({
        "locataireId": locataireId,
        "uniteId": uniteId,
        "dateDebut": Timestamp.fromDate(dateDebut!),
        "dateFin": Timestamp.fromDate(dateFin!),
        "loyerMensuel": loyerMensuel,
        "caution": double.tryParse(cautionController.text.trim()) ?? 0,
        "description": descriptionController.text.trim(),
        "articles": articles,
        "statut": statut,
        "updatedAt": FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Contrat mis à jour ✅")));
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur : $e")));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Modifier le contrat"),
        backgroundColor: Colors.indigo,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text("Locataire"),
            const SizedBox(height: 6),
            StreamBuilder<QuerySnapshot>(stream: getLocataires(), builder: (c, s) {
              if (!s.hasData) return const CircularProgressIndicator();
              final docs = s.data!.docs;
              return DropdownButtonFormField<String>(
                value: locataireId,
                isExpanded: true,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: docs.map((d) {
                  final data = d.data() as Map<String, dynamic>;
                  return DropdownMenuItem(value: d.id, child: Text(data['nom'] ?? '—'));
                }).toList(),
                onChanged: (v) => setState(() => locataireId = v),
                validator: (v) => v == null ? "Sélectionner un locataire" : null,
              );
            }),
            const SizedBox(height: 16),

            const Text("Unité"),
            const SizedBox(height: 6),
            StreamBuilder<List<QueryDocumentSnapshot>>(stream: getUnitesPourEdition(), builder: (c, s) {
              if (!s.hasData) return const CircularProgressIndicator();
              final docs = s.data!;
              if (docs.isEmpty) return const Text("Aucune unité disponible");
              return DropdownButtonFormField<String>(
                value: uniteId,
                isExpanded: true,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: docs.map((d) {
                  final data = d.data() as Map<String, dynamic>;
                  return DropdownMenuItem(value: d.id, child: Text("${data['nom']} - ${data['loyerMensuel']} FCFA"));
                }).toList(),
                onChanged: (v) async {
                  setState(() => uniteId = v);
                  if (v != null) {
                    final doc = await FirebaseFirestore.instance.collection('unites').doc(v).get();
                    setState(() => loyerMensuel = (doc['loyerMensuel'] ?? 0).toDouble());
                  }
                },
                validator: (v) => v == null ? "Choisir une unité" : null,
              );
            }),
            const SizedBox(height: 16),

            Text("Loyer : ${loyerMensuel.toStringAsFixed(0)} FCFA", style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            Row(children: [
              Expanded(
                child: ListTile(
                  title: Text(dateDebut == null ? "Date début" : "${dateDebut!.day}/${dateDebut!.month}/${dateDebut!.year}"),
                  onTap: () => _selectDate(context, true),
                ),
              ),
              Expanded(
                child: ListTile(
                  title: Text(dateFin == null ? "Date fin" : "${dateFin!.day}/${dateFin!.month}/${dateFin!.year}"),
                  onTap: () => _selectDate(context, false),
                ),
              ),
            ]),

            const SizedBox(height: 12),
            TextFormField(controller: cautionController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Caution", border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextFormField(controller: descriptionController, maxLines: 3, decoration: const InputDecoration(labelText: "Description", border: OutlineInputBorder())),
            const SizedBox(height: 12),

            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text("Articles"),
              IconButton(onPressed: _addArticle, icon: const Icon(Icons.add)),
            ]),
            ...articles.map((a) => ListTile(title: Text(a['titre'] ?? ''), subtitle: Text(a['contenu'] ?? ''), trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => articles.remove(a))))),
            const SizedBox(height: 12),

            const Text("Statut"),
            DropdownButtonFormField<String>(
              value: statut,
              items: ["actif", "expiré", "résilié"].map((s) => DropdownMenuItem(value: s, child: Text(s.toUpperCase()))).toList(),
              onChanged: (v) => setState(() => statut = v ?? "actif"),
            ),

            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: Text(loading ? "Enregistrement..." : "Enregistrer"),
                onPressed: loading ? null : _saveChanges,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
