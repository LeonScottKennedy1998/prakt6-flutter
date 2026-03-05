import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../movie.dart';
import '../database_helper.dart';

class MovieListScreen extends StatefulWidget {
  final bool isDarkMode;
  final Function(bool) onThemeChanged;

  const MovieListScreen({
    Key? key,
    required this.isDarkMode,
    required this.onThemeChanged,
  }) : super(key: key);

  @override
  _MovieListScreenState createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _genreController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  List<Movie> _movies = [];
  Movie? _editingMovie;
  String? _selectedImagePath;

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    final movies = await _dbHelper.getMovies();
    setState(() {
      _movies = movies;
    });
  }

  Future<void> _pickImage() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 75,
    );

    if (image != null) {
      setState(() {
        _selectedImagePath = image.path;
      });
    }
  }

  void _clearForm() {
    _titleController.clear();
    _genreController.clear();
    _yearController.clear();
    setState(() {
      _editingMovie = null;
      _selectedImagePath = null;
    });
  }

  Future<void> _saveMovie() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите название фильма')),
      );
      return;
    }

    final movie = Movie(
      id: _editingMovie?.id,
      title: _titleController.text,
      genre: _genreController.text.isNotEmpty ? _genreController.text : null,
      year: _yearController.text.isNotEmpty
          ? int.tryParse(_yearController.text)
          : null,
      imagePath: _selectedImagePath,
    );

    if (_editingMovie == null) {
      await _dbHelper.insertMovie(movie);
    } else {
      await _dbHelper.updateMovie(movie);
    }

    _clearForm();
    _loadMovies();
  }

  Future<void> _deleteMovie(int id) async {
    await _dbHelper.deleteMovie(id);
    _loadMovies();
  }

  void _editMovie(Movie movie) {
    setState(() {
      _editingMovie = movie;
      _titleController.text = movie.title;
      _genreController.text = movie.genre ?? '';
      _yearController.text = movie.year?.toString() ?? '';
      _selectedImagePath = movie.imagePath;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мини Кинопоиск'),
        actions: [
          Row(
            children: [
              const Text('Тема'),
              Switch(
                value: widget.isDarkMode,
                onChanged: widget.onThemeChanged,
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(8.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Название фильма *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _genreController,
                    decoration: const InputDecoration(
                      labelText: 'Жанр',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _yearController,
                    decoration: const InputDecoration(
                      labelText: 'Год выпуска',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _pickImage,
                          icon: const Icon(Icons.image),
                          label: const Text('Выбрать изображение'),
                        ),
                      ),
                    ],
                  ),
                  if (_selectedImagePath != null) ...[
                    const SizedBox(height: 8),
                    Stack(
                      alignment: Alignment.topRight,
                      children: [
                        Image.file(
                          File(_selectedImagePath!),
                          height: 100,
                          width: 100,
                          fit: BoxFit.cover,
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              _selectedImagePath = null;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _saveMovie,
                          child: Text(_editingMovie == null
                              ? 'Добавить фильм'
                              : 'Сохранить изменения'),
                        ),
                      ),
                      if (_editingMovie != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _clearForm,
                            child: const Text('Отмена'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _movies.isEmpty
                ? const Center(
                    child: Text('Нет добавленных фильмов'),
                  )
                : ListView.builder(
                    itemCount: _movies.length,
                    itemBuilder: (context, index) {
                      final movie = _movies[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 4.0,
                        ),
                        child: ListTile(
                          leading: movie.imagePath != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    File(movie.imagePath!),
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Container(
                                  width: 50,
                                  height: 50,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.movie),
                                ),
                          title: Text(movie.title),
                          subtitle: Text(
                            '${movie.genre ?? 'Не указан'} ${movie.year != null ? '(${movie.year})' : ''}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _editMovie(movie),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteMovie(movie.id!),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _genreController.dispose();
    _yearController.dispose();
    super.dispose();
  }
}