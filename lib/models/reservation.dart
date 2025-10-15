class Reservation {
  final String id;
  final String guestName;
  final String guestEmail;
  final String guestPhone;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int numberOfGuests;
  final String roomType;
  final String status;
  final double totalAmount;
  final String? specialRequests;

  Reservation({
    required this.id,
    required this.guestName,
    required this.guestEmail,
    required this.guestPhone,
    required this.checkInDate,
    required this.checkOutDate,
    required this.numberOfGuests,
    required this.roomType,
    required this.status,
    required this.totalAmount,
    this.specialRequests,
  });

  Reservation copyWith({
    String? id,
    String? guestName,
    String? guestEmail,
    String? guestPhone,
    DateTime? checkInDate,
    DateTime? checkOutDate,
    int? numberOfGuests,
    String? roomType,
    String? status,
    double? totalAmount,
    String? specialRequests,
  }) {
    return Reservation(
      id: id ?? this.id,
      guestName: guestName ?? this.guestName,
      guestEmail: guestEmail ?? this.guestEmail,
      guestPhone: guestPhone ?? this.guestPhone,
      checkInDate: checkInDate ?? this.checkInDate,
      checkOutDate: checkOutDate ?? this.checkOutDate,
      numberOfGuests: numberOfGuests ?? this.numberOfGuests,
      roomType: roomType ?? this.roomType,
      status: status ?? this.status,
      totalAmount: totalAmount ?? this.totalAmount,
      specialRequests: specialRequests ?? this.specialRequests,
    );
  }
}