import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class UpcomingMovies extends StatefulWidget {
  const UpcomingMovies({Key? key}) : super(key: key);

  @override
  _UpcomingMoviesState createState() => _UpcomingMoviesState();
}

class _UpcomingMoviesState extends State<UpcomingMovies> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Upcoming Movies'),
        backgroundColor: const Color(0xFFfb800e),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('content')
            .doc('Upcoming Movies')
            .collection('shows')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final upcomingMovies = snapshot.data!.docs;

          return ListView.builder(
            itemCount: upcomingMovies.length,
            itemBuilder: (context, index) {
              final movie =
                  upcomingMovies[index].data() as Map<String, dynamic>;

              return ListTile(
                title: Text(movie['movieName']),
                subtitle: Text('Release Date: ${movie['releaseDate']}'),
                trailing: ElevatedButton(
                  onPressed: () => _showGenreDialog(upcomingMovies[index]),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFfb2167),
                  ),
                  child: const Text('Release'),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showGenreDialog(DocumentSnapshot movieDoc) async {
    final movieData = movieDoc.data() as Map<String, dynamic>;

    String? selectedGenre;

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Select Genre'),
          content: DropdownButtonFormField<String>(
            value: selectedGenre,
            onChanged: (String? value) {
              selectedGenre = value;
            },
            items: <String>[
              'Nollywood and African Movies',
              'Music Videos',
              'Talk Shows and Podcasts',
              'Others' // Add more genres as needed
            ].map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () async {
                if (selectedGenre != null) {
                  // Remove the 'releaseDate' field since it's not needed in the main collection
                  movieData.remove('releaseDate');

                  // Update genre in movie data
                  movieData['genre'] = selectedGenre;

                  // Add the movie to the main content collection
                  await FirebaseFirestore.instance
                      .collection('content')
                      .doc(selectedGenre!)
                      .collection('shows')
                      .doc(movieData['id'])
                      .set(movieData);

                  // Remove the movie from the upcoming movies collection
                  await FirebaseFirestore.instance
                      .collection('content')
                      .doc('Upcoming Movies')
                      .collection('shows')
                      .doc(movieDoc.id)
                      .delete();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Movie released successfully')),
                  );

                  Navigator.of(context).pop(); // Close dialog
                }
              },
              child: const Text('Release'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }
}
