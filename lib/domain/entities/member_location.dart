/// A member pinned on the community map.
///
/// The map ships with three of these across different cities, as the brief asks;
/// the entity exists so a future sprint can load them from Firestore without
/// touching the map screen.
class MemberLocation {
  const MemberLocation({
    required this.id,
    required this.name,
    required this.city,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final String city;
  final double latitude;
  final double longitude;
}
