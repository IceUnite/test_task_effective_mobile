import 'package:hive/hive.dart';

part 'character_model.g.dart';

@HiveType(typeId: 0)
class CharacterModel {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final String status;

  @HiveField(2)
  final String species;

  @HiveField(3)
  final String image;

  @HiveField(4)
  bool isFavorite;

  @HiveField(5)
  final int id;

  @HiveField(6)
  final String gender;

  @HiveField(7)
  final String origin;

  @HiveField(8)
  final String location;

  CharacterModel({
    required this.name,
    required this.status,
    required this.species,
    required this.image,
    required this.id,
    required this.gender,
    required this.origin,
    required this.location,
    this.isFavorite = false,
  });

  factory CharacterModel.fromJson(Map<String, dynamic> json) {
    return CharacterModel(
      name: json['name'],
      status: json['status'],
      species: json['species'],
      image: json['image'],
      id: json['id'],
      gender: json['gender'] ?? 'Unknown',
      origin: json['origin']?['name'] ?? 'Unknown',
      location: json['location']?['name'] ?? 'Unknown',
      isFavorite: false,
    );
  }

  CharacterModel copyWith({
    String? name,
    String? status,
    String? species,
    String? image,
    bool? isFavorite,
    int? id,
    String? gender,
    String? origin,
    String? location,
  }) {
    return CharacterModel(
      name: name ?? this.name,
      status: status ?? this.status,
      species: species ?? this.species,
      image: image ?? this.image,
      id: id ?? this.id,
      gender: gender ?? this.gender,
      origin: origin ?? this.origin,
      location: location ?? this.location,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
