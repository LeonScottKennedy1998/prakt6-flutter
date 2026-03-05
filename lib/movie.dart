class Movie {
  int? id;
  String title;
  String? genre;
  int? year;
  String? imagePath;

  Movie({
    this.id,
    required this.title,
    this.genre,
    this.year,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'genre': genre,
      'year': year,
      'imagePath': imagePath,
    };
  }

  factory Movie.fromMap(Map<String, dynamic> map) {
    return Movie(
      id: map['id'],
      title: map['title'],
      genre: map['genre'],
      year: map['year'],
      imagePath: map['imagePath'],
    );
  }
}