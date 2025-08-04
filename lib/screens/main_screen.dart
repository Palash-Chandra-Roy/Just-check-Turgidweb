import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddMovie extends StatefulWidget {
  final bool editingMovie;
  final Map<String, dynamic>? movieData;
  final String? genre;
  final String? movieId;

  const AddMovie({
    super.key,
    this.editingMovie = false,
    this.movieData,
    this.genre,
    this.movieId,
  });

  @override
  _AddMovieState createState() => _AddMovieState();
}

class _AddMovieState extends State<AddMovie> {
  final _formKey = GlobalKey<FormState>();
  String _movieName = '';
  String _movieThumbnail = '';
  String _movieMainPageUrl = '';
  String _description = '';
  String _genre = 'Nollywood and African Movies';
  String _language = 'English';
  String _videoUrl = '';
  String _contentType = 'Paid';
  String _contentRating = '';
  String _trailerUrl = '';
  String _appleProductId = '';
  int _ppvDays = 1;
  double _ppvPrice = 100.0;
  bool _isPaidContent = true;
  bool _isUpcomingMovie = false;
  bool _isPPVContent = false;
  DateTime? _releaseDate;

  @override
  void initState() {
    super.initState();
    if (widget.editingMovie && widget.movieData != null) {
      _movieName = widget.movieData!['movieName'] ?? '';
      _movieThumbnail = widget.movieData!['movieThumbnail'] ?? '';
      _movieMainPageUrl = widget.movieData!['mainMovieThumbnail'] ?? '';
      _description = widget.movieData!['description'] ?? '';
      _genre = widget.genre ?? 'Nollywood and African Movies';
      _language = widget.movieData!['language'] ?? 'English';
      _videoUrl = widget.movieData!['videoUrl'] ?? '';
      _contentType = widget.movieData!['contentType'] ?? 'Paid';
      _contentRating = widget.movieData!['contentRating'] ?? '';
      _trailerUrl = widget.movieData!['trailerUrl'] ?? '';
      _isPaidContent = _contentType == 'Paid';
      _isPPVContent = _contentType == 'Pay-per-View';
      _isUpcomingMovie = widget.movieData!.containsKey('releaseDate');
      _releaseDate = _isUpcomingMovie
          ? DateTime.parse(widget.movieData!['releaseDate'])
          : null;
      _appleProductId = widget.movieData!['appleProductId'] ?? '';
      _ppvDays = widget.movieData!['ppvDays'] ?? 1;
      _ppvPrice = widget.movieData!['ppvPrice'] ?? 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editingMovie ? 'Edit Movie' : 'Add Movie'),
        backgroundColor: const Color(0xFFfb800e),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Wrap(
            spacing: 16.0,
            runSpacing: 16.0,
            children: <Widget>[
              SizedBox(
                width: MediaQuery.of(context).size.width / 2 - 24,
                child: TextFormField(
                  initialValue: _movieName,
                  decoration: const InputDecoration(
                    labelText: 'Movie Name',
                    border: OutlineInputBorder(),
                  ),
                  onSaved: (value) {
                    _movieName = value!;
                  },
                ),
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width / 2 - 24,
                child: TextFormField(
                  initialValue: _movieThumbnail,
                  decoration: const InputDecoration(
                    labelText: 'Movie Thumbnail URL',
                    border: OutlineInputBorder(),
                  ),
                  onSaved: (value) {
                    _movieThumbnail = value!;
                  },
                ),
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width / 2 - 24,
                child: TextFormField(
                  initialValue: _movieMainPageUrl,
                  decoration: const InputDecoration(
                    labelText: 'Movie Main Page URL',
                    border: OutlineInputBorder(),
                  ),
                  onSaved: (value) {
                    _movieMainPageUrl = value!;
                  },
                ),
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width / 2 - 24,
                child: TextFormField(
                  initialValue: _description,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  onSaved: (value) {
                    _description = value!;
                  },
                ),
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width / 2 - 24,
                child: TextFormField(
                  initialValue: _contentRating,
                  decoration: const InputDecoration(
                    labelText: 'Content Rating',
                    border: OutlineInputBorder(),
                  ),
                  onSaved: (value) {
                    _contentRating = value!;
                  },
                ),
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width / 2 - 24,
                child: DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Genre',
                    border: OutlineInputBorder(),
                  ),
                  value: _genre,
                  onChanged: (String? newValue) {
                    setState(() {
                      _genre = newValue!;
                      _isUpcomingMovie = newValue == 'Upcoming Movies';
                    });
                  },
                  items: <String>[
                    'Nollywood and African Movies',
                    'Music Videos',
                    'Talk Shows and Podcasts',
                    'Upcoming Movies'
                  ].map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
              ),
              if (_isUpcomingMovie)
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2 - 24,
                  child: TextFormField(
                    initialValue: _releaseDate?.toString().split(' ')[0],
                    decoration: const InputDecoration(
                      labelText: 'Release Date (YYYY-MM-DD)',
                      border: OutlineInputBorder(),
                    ),
                    onSaved: (value) {
                      _releaseDate = DateTime.parse(value!);
                    },
                  ),
                ),
              SizedBox(
                width: MediaQuery.of(context).size.width / 2 - 24,
                child: DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Language',
                    border: OutlineInputBorder(),
                  ),
                  value: _language,
                  onChanged: (String? newValue) {
                    setState(() {
                      _language = newValue!;
                    });
                  },
                  items: <String>['English']
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width / 2 - 24,
                child: TextFormField(
                  initialValue: _videoUrl,
                  decoration: const InputDecoration(
                    labelText: 'Video File URL',
                    border: OutlineInputBorder(),
                  ),
                  onSaved: (value) {
                    _videoUrl = value!;
                  },
                ),
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width / 2 - 24,
                child: DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Content Type',
                    border: OutlineInputBorder(),
                  ),
                  value: _contentType,
                  onChanged: (String? newValue) {
                    setState(() {
                      _contentType = newValue!;
                      _isPaidContent = newValue == 'Paid';
                      _isPPVContent = newValue == 'Pay-per-View';
                    });
                  },
                  items: <String>['Paid', 'Unpaid', 'Pay-per-View']
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
              ),
              if (_isPaidContent)
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2 - 24,
                  child: TextFormField(
                    initialValue: _trailerUrl,
                    decoration: const InputDecoration(
                      labelText: 'Trailer URL',
                      border: OutlineInputBorder(),
                    ),
                    onSaved: (value) {
                      _trailerUrl = value!;
                    },
                  ),
                ),
              if (_isPPVContent)
                Column(
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 2 - 24,
                      child: TextFormField(
                        initialValue: _appleProductId,
                        decoration: const InputDecoration(
                          labelText: 'Apple Product ID',
                          border: OutlineInputBorder(),
                        ),
                        onSaved: (value) {
                          _appleProductId = value!;
                        },
                      ),
                    ),
                    const SizedBox(
                      height: 15,
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 2 - 24,
                      child: DropdownButtonFormField<int>(
                        decoration: const InputDecoration(
                          labelText: 'PPV Availability (Days)',
                          border: OutlineInputBorder(),
                        ),
                        value: _ppvDays,
                        onChanged: (int? newValue) {
                          setState(() {
                            _ppvDays = newValue!;
                          });
                        },
                        items:
                            [1, 2, 3].map<DropdownMenuItem<int>>((int value) {
                          return DropdownMenuItem<int>(
                            value: value,
                            child: Text('$value days'),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(
                      height: 15,
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 2 - 24,
                      child: DropdownButtonFormField<double>(
                        decoration: const InputDecoration(
                          labelText: 'PPV Price (NGN)',
                          border: OutlineInputBorder(),
                        ),
                        value: _ppvPrice,
                        onChanged: (double? newValue) {
                          setState(() {
                            _ppvPrice = newValue!;
                          });
                        },
                        items: [
                          100.0,
                          200.0,
                          500.0,
                          700.0,
                          900.0,
                          1200.0,
                          1500.0,
                          1900.0,
                        ].map<DropdownMenuItem<double>>((double value) {
                          return DropdownMenuItem<double>(
                            value: value,
                            child: Text('NGN $value'),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              SizedBox(
                width: MediaQuery.of(context).size.width,
                child: ElevatedButton(
                  onPressed: _addOrEditMovie,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFfb800e),
                  ),
                  child: Text(widget.editingMovie ? 'Edit Movie' : 'Add Movie'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addOrEditMovie() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final randomId = Random().nextInt(100000);
      final movieData = {
        'movieName': _movieName,
        'movieThumbnail': _movieThumbnail,
        'mainMovieThumbnail': _movieMainPageUrl,
        'description': _description,
        'dateAdded': FieldValue.serverTimestamp(),
        'genre': _genre,
        'id': randomId.toString(),
        'language': _language,
        'videoUrl': _videoUrl,
        'contentType': _contentType,
        'contentRating': _contentRating,
        'ppvDays': _ppvDays,
        'ppvPrice': _ppvPrice,
      };

      if (_isPaidContent) {
        movieData['trailerUrl'] = _trailerUrl;
      }

      if (_isPPVContent) {
        movieData['appleProductId'] = _appleProductId;
        movieData['ppvDays'] = _ppvDays;
        movieData['ppvPrice'] = _ppvPrice;
      }

      if (_isUpcomingMovie) {
        movieData['releaseDate'] = _releaseDate.toString();
      }

      if (widget.editingMovie) {
        // Edit movie
        await FirebaseFirestore.instance
            .collection('content')
            .doc(_genre)
            .collection('shows')
            .doc(widget.movieId)
            .update(movieData);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Movie edited successfully')),
        );
      } else {
        // Add new movie
        await FirebaseFirestore.instance
            .collection('content')
            .doc(_genre)
            .collection('shows')
            .doc(randomId.toString())
            .set(movieData);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Movie added successfully')),
        );
      }

      // Reset the form
      _formKey.currentState!.reset();

      // Reset state variables
      setState(() {
        _movieName = '';
        _movieThumbnail = '';
        _movieMainPageUrl = '';
        _description = '';
        _genre = 'Nollywood and African Movies';
        _language = 'English';
        _videoUrl = '';
        _contentType = 'Paid';
        _contentRating = '';
        _trailerUrl = '';
        _appleProductId = '';
        _ppvDays = 1;
        _ppvPrice = 0.0;
        _isPaidContent = true;
        _isPPVContent = false;
        _isUpcomingMovie = false;
        _releaseDate = null;
      });
    }
  }
}
