import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/property_model.dart';
import 'edit_property_screen.dart';

class PropertyDetailsScreen extends StatelessWidget {
  final PropertyModel property;

  const PropertyDetailsScreen({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Détails du bien"),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditPropertyScreen(
                    id: property.id,
                    data: {
                      "ownerName": property.ownerName,
                      "address": property.address,
                      "price": property.price,
                      "imageUrl": property.imageUrl,
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 🖼️ Image du bien
            property.imageUrl.isNotEmpty
                ? Image.network(
                    property.imageUrl,
                    width: double.infinity,
                    height: 250,
                    fit: BoxFit.cover,
                    errorBuilder: (context, _, __) => const Icon(Icons.home, size: 100, color: Colors.grey),
                  )
                : const Icon(Icons.home, size: 100, color: Colors.grey),

            const SizedBox(height: 20),

            // 📋 Détails
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.ownerName,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.redAccent),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          property.address,
                          style: const TextStyle(fontSize: 16, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "${property.price} FCFA",
                    style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),

                  // 🕵️ Description
                  const Text(
                    "Description",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    property.description.isNotEmpty
                        ? property.description
                        : "Aucune description disponible.",
                    style: const TextStyle(fontSize: 15, color: Colors.black87),
                  ),
                  const SizedBox(height: 40),

                  // 📞 Bouton pour contacter
                  Center(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.phone),
                      label: const Text("Contacter le propriétaire"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        _showContactDialog(context, property.ownerName);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🗨️ Fenêtre de contact
  void _showContactDialog(BuildContext context, String ownerName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Contacter $ownerName"),
        content: const Text("Souhaitez-vous contacter le propriétaire par :"),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.phone),
            label: const Text("Appel"),
            onPressed: () {
              Navigator.pop(context);
              // ⚡ ici tu pourras intégrer url_launcher pour ouvrir un appel direct
            },
          ),
          TextButton.icon(
            icon: const Icon(Icons.chat),
            label: const Text("WhatsApp"),
            onPressed: () {
              Navigator.pop(context);
              // ⚡ ici tu pourras ouvrir un lien WhatsApp : https://wa.me/221XXXXXXXXX
            },
          ),
        ],
      ),
    );
  }
}
