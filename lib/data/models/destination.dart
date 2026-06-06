class Destination {
  final String id;
  final String name;
  final String country;
  final String city;
  final String description;
  final String imageUrl;
  final double rating;
  final String? travelTips;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;

  const Destination({
    required this.id,
    required this.name,
    required this.country,
    required this.city,
    required this.description,
    required this.imageUrl,
    required this.rating,
    this.travelTips,
    this.latitude,
    this.longitude,
    required this.createdAt,
  });

  factory Destination.fromJson(Map<String, dynamic> json) {
    return Destination(
      id: json['id'] as String,
      name: json['name'] as String,
      country: json['country'] as String,
      city: json['city'] as String,
      description: json['description'] as String,
      imageUrl: json['image_url'] as String,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      travelTips: json['travel_tips'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'country': country,
      'city': city,
      'description': description,
      'image_url': imageUrl,
      'rating': rating,
      'travel_tips': travelTips,
      'latitude': latitude,
      'longitude': longitude,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Destination copyWith({
    String? id,
    String? name,
    String? country,
    String? city,
    String? description,
    String? imageUrl,
    double? rating,
    String? travelTips,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
  }) {
    return Destination(
      id: id ?? this.id,
      name: name ?? this.name,
      country: country ?? this.country,
      city: city ?? this.city,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      travelTips: travelTips ?? this.travelTips,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
