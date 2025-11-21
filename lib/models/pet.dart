class Pet {
  final int id;
  final String name;
  final String species;
  final String breed;
  final String notes;

  Pet({required this.id, required this.name, required this.species, required this.breed, required this.notes});

  factory Pet.fromJson(Map<String, dynamic> json) {
    return Pet(
      id: json['id'],
      name: json['name'],
      species: json['species'],
      breed: json['breed'],
      notes: json['notes'] ?? "",
    );
  }
}
