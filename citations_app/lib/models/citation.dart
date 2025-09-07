class Citation {
  final int? id;
  final String quote;
  final String author;

  Citation({
    this.id,
    required this.quote,
    required this.author,
  });

  factory Citation.fromJson(Map<String, dynamic> json) {
    return Citation(
      id: json['id'],
      quote: json['quote'],
      author: json['author'],
    );
  }
  // Convertit l'objet Citation en Map pour la base de données
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'texte': quote,
      'auteur': author,
    };
  }

  @override
  String toString() {
    return 'Citation{id: $id, quote: $quote, author: $author}';
  }
}