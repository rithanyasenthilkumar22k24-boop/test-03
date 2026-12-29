/// Represents a dog available for adoption in the Furry Adopt app.
class DogModel {
  const DogModel({
    required this.id,
    required this.name,
    required this.breed,
    required this.ageYears,
    required this.gender,
    required this.size,
    required this.location,
    required this.description,
    required this.imageUrl,
    this.isVaccinated = true,
    this.isNeutered = true,
    this.isAdopted = false,
  });

  final String id;
  final String name;
  final String breed;
  final double ageYears;
  final String gender;
  final String size;
  final String location;
  final String description;
  final String imageUrl;
  final bool isVaccinated;
  final bool isNeutered;
  final bool isAdopted;

  DogModel copyWith({
    String? id,
    String? name,
    String? breed,
    double? ageYears,
    String? gender,
    String? size,
    String? location,
    String? description,
    String? imageUrl,
    bool? isVaccinated,
    bool? isNeutered,
    bool? isAdopted,
  }) {
    return DogModel(
      id: id ?? this.id,
      name: name ?? this.name,
      breed: breed ?? this.breed,
      ageYears: ageYears ?? this.ageYears,
      gender: gender ?? this.gender,
      size: size ?? this.size,
      location: location ?? this.location,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      isVaccinated: isVaccinated ?? this.isVaccinated,
      isNeutered: isNeutered ?? this.isNeutered,
      isAdopted: isAdopted ?? this.isAdopted,
    );
  }
}
