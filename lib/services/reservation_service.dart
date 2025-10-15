import 'package:flutter/foundation.dart';
import '../models/reservation.dart';

class ReservationService with ChangeNotifier {
  final List<Reservation> _reservations = [];

  List<Reservation> get reservations => List.unmodifiable(_reservations);

  // Add sample data
  ReservationService() {
    _addSampleData();
  }

  void _addSampleData() {
    _reservations.addAll([
      Reservation(
        id: '1',
        guestName: 'Gopikrishna',
        guestEmail: 'gopi@example.com',
        guestPhone: '9876543210',
        checkInDate: DateTime.now().add(const Duration(days: 1)),
        checkOutDate: DateTime.now().add(const Duration(days: 3)),
        numberOfGuests: 2,
        roomType: 'Deluxe',
        status: 'Confirmed',
        totalAmount: 300.0,
      ),
      Reservation(
        id: '2',
        guestName: 'rahul',
        guestEmail: 'rahul@example.com',
        guestPhone: '7410852963',
        checkInDate: DateTime.now().add(const Duration(days: 2)),
        checkOutDate: DateTime.now().add(const Duration(days: 5)),
        numberOfGuests: 1,
        roomType: 'Standard',
        status: 'Pending',
        totalAmount: 450.0,
      ),
    ]);
    notifyListeners();
  }

  void addReservation(Reservation reservation) {
    _reservations.add(reservation);
    notifyListeners();
  }

  void updateReservation(String id, Reservation updatedReservation) {
    final index = _reservations.indexWhere((res) => res.id == id);
    if (index != -1) {
      _reservations[index] = updatedReservation;
      notifyListeners();
    }
  }

  void deleteReservation(String id) {
    _reservations.removeWhere((res) => res.id == id);
    notifyListeners();
  }

  Reservation? getReservationById(String id) {
    try {
      return _reservations.firstWhere((res) => res.id == id);
    } catch (e) {
      return null;
    }
  }

  int get totalReservations => _reservations.length;
  
  int get pendingReservations => _reservations.where((res) => res.status == 'Pending').length;
  
  int get confirmedReservations => _reservations.where((res) => res.status == 'Confirmed').length;
}