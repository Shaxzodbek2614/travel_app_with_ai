import 'package:loyiha/data/models/destination.dart';

class Favorite {
  final String id;
  final String userId;
  final String destinationId;
  final Destination? destination;

  const Favorite({
    required this.id,
    required this.userId,
    required this.destinationId,
    this.destination,
  });

  factory Favorite.fromJson(Map<String, dynamic> json) {
    return Favorite(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      destinationId: json['destination_id'] as String,
      destination: json['destinations'] != null
          ? Destination.fromJson(json['destinations'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'destination_id': destinationId,
      if (destination != null) 'destinations': destination!.toJson(),
    };
  }
}
