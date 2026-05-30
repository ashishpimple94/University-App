import 'package:collection/collection.dart';

class Profile {
  const Profile({
    required this.name,
    required this.city,
    required this.collegeName,
    required this.batch,
  });

  final String name;
  final String city;
  final String collegeName;
  final String batch;

  bool get isComplete =>
      name.trim().isNotEmpty &&
      city.trim().isNotEmpty &&
      collegeName.trim().isNotEmpty &&
      batch.trim().isNotEmpty;

  Profile copyWith({
    String? name,
    String? city,
    String? collegeName,
    String? batch,
  }) {
    return Profile(
      name: name ?? this.name,
      city: city ?? this.city,
      collegeName: collegeName ?? this.collegeName,
      batch: batch ?? this.batch,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Profile &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          city == other.city &&
          collegeName == other.collegeName &&
          batch == other.batch;

  @override
  int get hashCode => const ListEquality<Object?>().hash([name, city, collegeName, batch]);
}

