import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:oloflix_ap/screens/movies_screen.dart';

class GenresListPage extends StatelessWidget {
  const GenresListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Genres'),
        backgroundColor: const Color(0xFFfb800e),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('content').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final genres = snapshot.data!.docs;

          return ListView.builder(
            itemCount: genres.length,
            itemBuilder: (context, index) {
              final genre = genres[index];

              return ListTile(
                title: Text(genre.id),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MoviesPage(genre: genre.id),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
