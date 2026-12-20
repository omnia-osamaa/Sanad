import 'package:equatable/equatable.dart';

class FamilyContact extends Equatable {
  const FamilyContact({
    required this.id,
    required this.name,
    required this.number,
    this.relation = '',
    this.photoPath,
    this.isPrimary = false,
  });

  final int id;
  final String name;
  final String number;
  final String relation;
  final String? photoPath;
  final bool isPrimary;

  FamilyContact copyWith({
    String? name,
    String? number,
    String? relation,
    String? photoPath,
    bool clearPhoto = false,
    bool? isPrimary,
  }) {
    return FamilyContact(
      id: id,
      name: name ?? this.name,
      number: number ?? this.number,
      relation: relation ?? this.relation,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'number': number,
        'relation': relation,
        'photoPath': photoPath,
        'isPrimary': isPrimary,
      };

  factory FamilyContact.fromJson(Map<String, dynamic> json) {
    return FamilyContact(
      id: json['id'] as int,
      name: (json['name'] as String?) ?? '',
      number: (json['number'] as String?) ?? '',
      relation: (json['relation'] as String?) ?? '',
      photoPath: json['photoPath'] as String?,
      isPrimary: (json['isPrimary'] as bool?) ?? false,
    );
  }

  @override
  List<Object?> get props => [id, name, number, relation, photoPath, isPrimary];
}
