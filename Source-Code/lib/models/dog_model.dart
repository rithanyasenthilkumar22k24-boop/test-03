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
    this.galleryImages = const [],
    this.vaccinationInfo = 'Rabies, DHPP, and Bordetella vaccines up to date.',
    this.healthInfo = 'Microchipped, dewormed, and cleared by shelter vet.',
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
  final List<String> galleryImages;
  final String vaccinationInfo;
  final String healthInfo;
  final bool isVaccinated;
  final bool isNeutered;
  final bool isAdopted;

  bool get isAvailable => !isAdopted;

  List<String> get images {
    final list = <String>[
      if (imageUrl.trim().isNotEmpty) imageUrl.trim(),
      ...galleryImages.where((e) => e.trim().isNotEmpty),
    ];
    return list;
  }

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
    List<String>? galleryImages,
    String? vaccinationInfo,
    String? healthInfo,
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
      galleryImages: galleryImages ?? this.galleryImages,
      vaccinationInfo: vaccinationInfo ?? this.vaccinationInfo,
      healthInfo: healthInfo ?? this.healthInfo,
      isVaccinated: isVaccinated ?? this.isVaccinated,
      isNeutered: isNeutered ?? this.isNeutered,
      isAdopted: isAdopted ?? this.isAdopted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'breed': breed,
      'ageYears': ageYears,
      'gender': gender,
      'size': size,
      'location': location,
      'description': description,
      'imageUrl': imageUrl,
      'galleryImages': galleryImages,
      'vaccinationInfo': vaccinationInfo,
      'healthInfo': healthInfo,
      'isVaccinated': isVaccinated,
      'isNeutered': isNeutered,
      'isAdopted': isAdopted,
    };
  }

  factory DogModel.fromMap(Map<String, dynamic> map, String id) {
    final rawGallery = map['galleryImages'];
    final gallery = rawGallery is List
        ? rawGallery.whereType<String>().toList()
        : const <String>[];
    return DogModel(
      id: id,
      name: (map['name'] as String?) ?? '',
      breed: (map['breed'] as String?) ?? '',
      ageYears: (map['ageYears'] as num?)?.toDouble() ?? 1.0,
      gender: (map['gender'] as String?) ?? 'Unknown',
      size: (map['size'] as String?) ?? 'Medium',
      location: (map['location'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      imageUrl: (map['imageUrl'] as String?) ?? '',
      galleryImages: gallery,
      vaccinationInfo: (map['vaccinationInfo'] as String?) ??
          'Rabies, DHPP, and Bordetella vaccines up to date.',
      healthInfo: (map['healthInfo'] as String?) ??
          'Microchipped, dewormed, and cleared by shelter vet.',
      isVaccinated: (map['isVaccinated'] as bool?) ?? true,
      isNeutered: (map['isNeutered'] as bool?) ?? true,
      isAdopted: (map['isAdopted'] as bool?) ?? false,
    );
  }
}
