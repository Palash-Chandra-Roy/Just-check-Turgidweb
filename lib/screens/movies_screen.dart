import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MoviesPage extends StatelessWidget {
  final String genre;

  const MoviesPage({super.key, required this.genre});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$genre Movies'),
        backgroundColor: const Color(0xFFfb800e),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('content')
            .doc(genre)
            .collection('shows')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final movies = snapshot.data!.docs;

          return ListView.builder(
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movie = movies[index];
              final movieId = movie['id'];

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('carousel-items')
                    .doc(movieId)
                    .get(),
                builder: (context, carouselSnapshot) {
                  if (!carouselSnapshot.hasData) {
                    return const ListTile(
                      title: Text('Loading...'),
                    );
                  }

                  bool isInCarousel = carouselSnapshot.data!.exists;

                  return ListTile(
                    title: Text(movie['movieName']),
                    subtitle: Text(movie['description']),
                    trailing: Switch(
                      value: isInCarousel,
                      onChanged: (value) async {
                        if (value) {
                          await FirebaseFirestore.instance
                              .collection('carousel-items')
                              .doc(movieId)
                              .set(movie.data() as Map<String, dynamic>);
                        } else {
                          await FirebaseFirestore.instance
                              .collection('carousel-items')
                              .doc(movieId)
                              .delete();
                        }
                      },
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
