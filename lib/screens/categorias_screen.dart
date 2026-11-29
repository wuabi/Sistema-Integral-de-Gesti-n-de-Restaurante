import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class CategoriasPage extends StatelessWidget {
  const CategoriasPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categorías')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('categorias').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error al cargar categorías: ${snapshot.error}'),
            );
          }

          final documentos = snapshot.data?.docs;

          if (documentos == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (documentos.isEmpty) {
            return const Center(child: Text('No hay categorías guardadas.'));
          }

          return ListView.builder(
            itemCount: documentos.length,
            itemBuilder: (context, index) {
              final categoria = documentos[index].data();
              return ListTile(
                title: Text(categoria['nombre']?.toString() ?? 'Sin nombre'),
                subtitle: Text(categoria['descripcion']?.toString() ?? ''),
              );
            },
          );
        },
      ),
    );
  }
}
