class TravelBooking {
  final String? id;
  final String userId;
  final String destinationId;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int travelers;
  final String packageType;
  final double totalPrice;
  final String status;
  final DateTime? createdAt;

  const TravelBooking({
    this.id,
    required this.userId,
    required this.destinationId,
    required this.checkInDate,
    required this.checkOutDate,
    required this.travelers,
    required this.packageType,
    required this.totalPrice,
    this.status = 'confirmed',
    this.createdAt,
  });

  factory TravelBooking.fromJson(Map<String, dynamic> json) {
    return TravelBooking(
      id: json['id'] as String?,
      userId: json['user_id'] as String,
      destinationId: json['destination_id'] as String,
      checkInDate: DateTime.parse(json['check_in_date'] as String),
      checkOutDate: DateTime.parse(json['check_out_date'] as String),
      travelers: json['travelers'] as int,
      packageType: json['package_type'] as String,
      totalPrice: (json['total_price'] as num).toDouble(),
      status: json['status'] as String? ?? 'confirmed',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'user_id': userId,
      'destination_id': destinationId,
      'check_in_date': checkInDate.toIso8601String(),
      'check_out_date': checkOutDate.toIso8601String(),
      'travelers': travelers,
      'package_type': packageType,
      'total_price': totalPrice,
      'status': status,
    };
  }
}
