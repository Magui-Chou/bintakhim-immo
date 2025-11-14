import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditEtageScreen extends StatefulWidget {
  final String id;
  final int numero;
  final String immeubleId;

  const EditEtageScreen({
    super.key,
    required this.id,
    required this.numero,
    required this.immeubleId,
  });

  @override
  State<EditEtageScreen> createState() => _EditEtageScreenState();
}

class _EditEtageScreenState extends State<EditEtageScreen> {
  final _formKey = GlobalKey<FormState>();
  bool loading = false;
  late int selectedNumero;
  final List<int> numerosPossibles = List.generate(10, (i) => i);

  @override
  void initState() {
    super.initState();
    selectedNumero = widget.numero;
  }

  Future<void> _updateEtage() async {
    setState(() => loading = true);

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection("etages")
          .where("immeubleId", isEqualTo: widget.immeubleId)
          .where("numero", isEqualTo: selectedNumero)
          .get();

      if (snapshot.docs.isNotEmpty && snapshot.docs.first.id != widget.id) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("⚠️ Un étage avec ce numéro existe déjà."),
            backgroundColor: Colors.orange,
          ),
        );
        setState(() => loading = false);
        return;
      }

      await FirebaseFirestore.instance
          .collection("etages")
          .doc(widget.id)
          .update({"numero": selectedNumero});

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Étage mis à jour ✅"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Modifier l’étage"),
        backgroundColor: Colors.indigo,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(
                  labelText: "Numéro de l’étage (0 = RDC)",
                  border: OutlineInputBorder(),
                ),
                value: selectedNumero,
                items: numerosPossibles
                    .map(
                      (num) => DropdownMenuItem(
                        value: num,
                        child: Text(num == 0
                            ? "Rez-de-chaussée"
                            : "Étage $num"),
                      ),
                    )
                    .toList(),
                onChanged: (val) => setState(() => selectedNumero = val!),
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: loading ? null : _updateEtage,
                  label: Text(
                    loading ? "Mise à jour..." : "Mettre à jour",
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
