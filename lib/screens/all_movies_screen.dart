import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:oloflix_ap/screens/main_screen.dart';

class AllMoviesScreen extends StatefulWidget {
  const AllMoviesScreen({super.key});

  @override
  State<AllMoviesScreen> createState() => _AllMoviesScreenState();
}

class _AllMoviesScreenState extends State<AllMoviesScreen> {
  String selectedGenre = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Movies'),
        actions: [
          GenreDropdown(
            onChanged: (String? newGenre) {
              setState(() {
                selectedGenre = newGenre!;
              });
            },
          ),
        ],
      ),
      body: StreamBuilder(
        stream: selectedGenre == 'All'
            ? FirebaseFirestore.instance.collectionGroup('shows').snapshots()
            : FirebaseFirestore.instance
                .collection('content')
                .doc(selectedGenre)
                .collection('shows')
                .snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final movies = snapshot.data!.docs;

          return LayoutBuilder(
            builder: (context, constraints) {
              int crossAxisCount;
              if (constraints.maxWidth > 1200) {
                crossAxisCount = 5;
              } else if (constraints.maxWidth > 800) {
                crossAxisCount = 4;
              } else if (constraints.maxWidth > 600) {
                crossAxisCount = 3;
              } else {
                crossAxisCount = 2;
              }

              return GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 16.0,
                  mainAxisSpacing: 16.0,
                ),
                itemCount: movies.length,
                padding: const EdgeInsets.all(16.0),
                itemBuilder: (context, index) {
                  final movie = movies[index];
                  final movieData = movie.data() as Map<String, dynamic>;
                  movieData['genre'] = selectedGenre == 'All'
                      ? movieData['genre']
                      : selectedGenre;
                  return MovieCard(
                    movie: movieData,
                    genre: selectedGenre,
                    onEdit: () {
                      // Implement edit functionality here
                      print('clicked');
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) {
                            return AddMovie(
                              editingMovie: true,
                              genre: movieData['genre'],
                              movieData: movieData,
                              movieId: movieData['id'],
                            );
                          },
                        ),
                      );
                    },
                    onDelete: () async {
                      // Delete movie
                      await FirebaseFirestore.instance
                          .collection('content')
                          .doc(movieData['genre'])
                          .collection('shows')
                          .doc(movie.id)
                          .delete();
                    },
                    onPause: (bool value) async {
                      if (value) {
                        // Move to paused collection
                        await FirebaseFirestore.instance
                            .collection('paused')
                            .doc(movie.id)
                            .set(movieData);
                        await FirebaseFirestore.instance
                            .collection('content')
                            .doc(movieData['genre'])
                            .collection('shows')
                            .doc(movie.id)
                            .delete();
                      } else {
                        // Move back to original collection
                        await FirebaseFirestore.instance
                            .collection('content')
                            .doc(movieData['genre'])
                            .collection('shows')
                            .doc(movie.id)
                            .set(movieData);
                        await FirebaseFirestore.instance
                            .collection('paused')
                            .doc(movie.id)
                            .delete();
                      }
                    },
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => const PausedMoviesScreen()));
        },
        child: const Icon(Icons.pause),
      ),
    );
  }
}

class PausedMoviesScreen extends StatelessWidget {
  const PausedMoviesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paused Movies'),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('paused').snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final movies = snapshot.data!.docs;

          return GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 16.0,
              mainAxisSpacing: 16.0,
            ),
            itemCount: movies.length,
            padding: const EdgeInsets.all(16.0),
            itemBuilder: (context, index) {
              final movie = movies[index];
              final movieData = movie.data() as Map<String, dynamic>;
              return MovieCard(
                movie: movieData,
                genre: movieData['genre'],
                onEdit: () {
                  // Implement edit functionality here
                },
                onDelete: () async {
                  // Delete movie
                  await FirebaseFirestore.instance
                      .collection('paused')
                      .doc(movie.id)
                      .delete();
                },
                onPause: (bool value) async {
                  print('clicked');
                  print("1${movieData}1");
                  await FirebaseFirestore.instance
                      .collection('content')
                      .doc(movieData['genre'])
                      .collection('shows')
                      .doc(movie.id)
                      .set(movieData);
                  await FirebaseFirestore.instance
                      .collection('paused')
                      .doc(movie.id)
                      .delete();
                  if (!value) {
                    // Move back to original collection
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}

class GenreDropdown extends StatelessWidget {
  final ValueChanged<String?> onChanged;

  const GenreDropdown({required this.onChanged, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance.collection('content').snapshots(),
      builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final genres = snapshot.data!.docs.map((doc) => doc.id).toList();
        genres.insert(0, 'All');
        var value = genres.first;
        return Row(
          children: [
            ElevatedButton(
              style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(Colors.green)),
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) {
                    return const AddMovie();
                  },
                ));
              },
              child: const Text("+ Add Movie"),
            ),
            const SizedBox(
              width: 20,
            ),
            DropdownButton<String>(
              value: value,
              onChanged: onChanged,
              items: genres.map((genre) {
                return DropdownMenuItem<String>(
                  value: genre,
                  child: Text(genre),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }
}

class MovieCard extends StatelessWidget {
  final Map<String, dynamic> movie;
  final String genre;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onPause;

  const MovieCard({
    required this.movie,
    required this.genre,
    required this.onEdit,
    required this.onDelete,
    required this.onPause,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      elevation: 5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10.0),
                topRight: Radius.circular(10.0),
              ),
              child: SizedBox(
                height: 100,
                child: Image.network(
                  movie['mainMovieThumbnail'],
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              movie['movieName'],
              style: const TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              movie['description'],
              style: const TextStyle(
                fontSize: 14.0,
                color: Colors.grey,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ButtonBar(
            alignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: onEdit,
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: onDelete,
              ),
              Switch(
                value: false,
                onChanged: onPause,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
