import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/reservation.dart';
import '../services/reservation_service.dart';
import 'reservation_list_screen.dart';

class EditReservationScreen extends StatefulWidget {
  final Reservation reservation;

  const EditReservationScreen({super.key, required this.reservation});

  @override
  State<EditReservationScreen> createState() => _EditReservationScreenState();
}

class _EditReservationScreenState extends State<EditReservationScreen> {
  final _formKey = GlobalKey<FormState>();
  final ReservationService _reservationService = ReservationService();

  late TextEditingController _guestNameController;
  late TextEditingController _guestEmailController;
  late TextEditingController _guestPhoneController;
  late TextEditingController _checkInController;
  late TextEditingController _checkOutController;
  late TextEditingController _guestsController;
  late TextEditingController _specialRequestsController;

  late String _selectedRoomType;
  final List<String> _roomTypes = ['Standard', 'Deluxe', 'Suite', 'Executive'];
  
  late String _selectedStatus;
  final List<String> _statusTypes = ['Pending', 'Confirmed', 'Cancelled'];

  late DateTime _checkInDate;
  late DateTime _checkOutDate;

  @override
  void initState() {
    super.initState();
    _guestNameController = TextEditingController(text: widget.reservation.guestName);
    _guestEmailController = TextEditingController(text: widget.reservation.guestEmail);
    _guestPhoneController = TextEditingController(text: widget.reservation.guestPhone);
    _checkInDate = widget.reservation.checkInDate;
    _checkOutDate = widget.reservation.checkOutDate;
    _checkInController = TextEditingController(text: DateFormat('yyyy-MM-dd').format(_checkInDate));
    _checkOutController = TextEditingController(text: DateFormat('yyyy-MM-dd').format(_checkOutDate));
    _guestsController = TextEditingController(text: widget.reservation.numberOfGuests.toString());
    _specialRequestsController = TextEditingController(text: widget.reservation.specialRequests ?? '');
    _selectedRoomType = widget.reservation.roomType;
    _selectedStatus = widget.reservation.status;
  }

  Future<void> _selectDate(
      BuildContext context, 
      TextEditingController controller, 
      bool isCheckIn
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isCheckIn ? _checkInDate : _checkOutDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    
    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          _checkInDate = picked;
        } else {
          _checkOutDate = picked;
        }
        controller.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  bool _validateDates() {
    return _checkOutDate.isAfter(_checkInDate);
  }

  double _calculateTotalAmount() {
    final duration = _checkOutDate.difference(_checkInDate).inDays;
    final basePrice = _getRoomPrice(_selectedRoomType);
    return duration * basePrice;
  }

  double _getRoomPrice(String roomType) {
    switch (roomType) {
      case 'Standard':
        return 100.0;
      case 'Deluxe':
        return 150.0;
      case 'Suite':
        return 250.0;
      case 'Executive':
        return 200.0;
      default:
        return 100.0;
    }
  }

  void _submitForm(BuildContext context) {
  if (_formKey.currentState!.validate() && _validateDates()) {
    final reservationService = Provider.of<ReservationService>(context, listen: false);
    
    final updatedReservation = widget.reservation.copyWith(
      guestName: _guestNameController.text,
      guestEmail: _guestEmailController.text,
      guestPhone: _guestPhoneController.text,
      checkInDate: _checkInDate,
      checkOutDate: _checkOutDate,
      numberOfGuests: int.parse(_guestsController.text),
      roomType: _selectedRoomType,
      status: _selectedStatus,
      totalAmount: _calculateTotalAmount(),
      specialRequests: _specialRequestsController.text.isEmpty 
          ? null 
          : _specialRequestsController.text,
    );

    reservationService.updateReservation(widget.reservation.id, updatedReservation);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reservation updated successfully!'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const ReservationListScreen()),
      (route) => false,
    );
  } else if (!_validateDates()) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Check-out date must be after check-in date'),
        backgroundColor: Colors.red,
      ),
    );
  }
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Reservation'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _guestNameController,
                decoration: const InputDecoration(
                  labelText: 'Guest Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter guest name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _guestEmailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter email';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _guestPhoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _checkInController,
                      decoration: const InputDecoration(
                        labelText: 'Check-in Date',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      readOnly: true,
                      onTap: () => _selectDate(context, _checkInController, true),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select check-in date';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _checkOutController,
                      decoration: const InputDecoration(
                        labelText: 'Check-out Date',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      readOnly: true,
                      onTap: () => _selectDate(context, _checkOutController, false),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select check-out date';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _guestsController,
                decoration: const InputDecoration(
                  labelText: 'Number of Guests',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter number of guests';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedRoomType,
                decoration: const InputDecoration(
                  labelText: 'Room Type',
                  border: OutlineInputBorder(),
                ),
                items: _roomTypes.map((String roomType) {
                  return DropdownMenuItem<String>(
                    value: roomType,
                    child: Text(roomType),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedRoomType = newValue!;
                  });
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: _statusTypes.map((String status) {
                  return DropdownMenuItem<String>(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedStatus = newValue!;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _specialRequestsController,
                decoration: const InputDecoration(
                  labelText: 'Special Requests (Optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Booking Summary',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Room Type: $_selectedRoomType'),
                      Text('Nights: ${_checkOutDate.difference(_checkInDate).inDays}'),
                      Text('Price per night: \$${_getRoomPrice(_selectedRoomType)}'),
                      const Divider(),
                      Text(
                        'Total Amount: \$${_calculateTotalAmount().toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: (){
                  _submitForm(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Update Reservation',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _guestNameController.dispose();
    _guestEmailController.dispose();
    _guestPhoneController.dispose();
    _checkInController.dispose();
    _checkOutController.dispose();
    _guestsController.dispose();
    _specialRequestsController.dispose();
    super.dispose();
  }
}