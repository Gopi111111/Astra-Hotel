import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/reservation.dart';
import '../services/reservation_service.dart';
import 'reservation_list_screen.dart';

class AddReservationScreen extends StatefulWidget {
  const AddReservationScreen({super.key});

  @override
  State<AddReservationScreen> createState() => _AddReservationScreenState();
}

class _AddReservationScreenState extends State<AddReservationScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _guestNameController = TextEditingController();
  final TextEditingController _guestEmailController = TextEditingController();
  final TextEditingController _guestPhoneController = TextEditingController();
  final TextEditingController _checkInController = TextEditingController();
  final TextEditingController _checkOutController = TextEditingController();
  final TextEditingController _guestsController = TextEditingController();
  final TextEditingController _specialRequestsController = TextEditingController();

  String _selectedRoomType = 'Standard';
  final List<String> _roomTypes = ['Standard', 'Deluxe', 'Suite', 'Executive'];
  
  String _selectedStatus = 'Pending';
  final List<String> _statusTypes = ['Pending', 'Confirmed', 'Cancelled'];

  DateTime? _checkInDate;
  DateTime? _checkOutDate;

  Future<void> _selectDate(
      BuildContext context, 
      TextEditingController controller, 
      bool isCheckIn
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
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
    if (_checkInDate != null && _checkOutDate != null) {
      return _checkOutDate!.isAfter(_checkInDate!);
    }
    return false;
  }

  double _calculateTotalAmount() {
    if (_checkInDate == null || _checkOutDate == null) return 0.0;
    
    final duration = _checkOutDate!.difference(_checkInDate!).inDays;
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
      
      final newReservation = Reservation(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        guestName: _guestNameController.text,
        guestEmail: _guestEmailController.text,
        guestPhone: _guestPhoneController.text,
        checkInDate: _checkInDate!,
        checkOutDate: _checkOutDate!,
        numberOfGuests: int.parse(_guestsController.text),
        roomType: _selectedRoomType,
        status: _selectedStatus,
        totalAmount: _calculateTotalAmount(),
        specialRequests: _specialRequestsController.text.isEmpty 
            ? null 
            : _specialRequestsController.text,
      );

      reservationService.addReservation(newReservation);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reservation added successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      // Navigate back to reservation list
      // Navigator.pushAndRemoveUntil(
      //   context,
      //   MaterialPageRoute(builder: (context) => const ReservationListScreen()),
      //   (route) => false,
      // );
    } else if (!_validateDates()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Check-out date must be after check-in date'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    setState(() {
      _guestNameController.clear();
      _guestEmailController.clear();
      _guestPhoneController.clear();
      _checkInController.clear();
      _checkOutController.clear();
      _guestsController.clear();
      _specialRequestsController.clear();
      _selectedRoomType = 'Standard';
      _selectedStatus = 'Pending';
      _checkInDate = null;
      _checkOutDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Reservation'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: _clearForm,
            tooltip: 'Clear Form',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Guest Information Section
              _buildSectionHeader('Guest Information'),
              TextFormField(
                controller: _guestNameController,
                decoration: const InputDecoration(
                  labelText: 'Guest Name *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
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
                  labelText: 'Email *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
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
                  labelText: 'Phone *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Booking Details Section
              _buildSectionHeader('Booking Details'),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _checkInController,
                      decoration: const InputDecoration(
                        labelText: 'Check-in Date *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_today),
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
                        labelText: 'Check-out Date *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_today),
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
                  labelText: 'Number of Guests *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.people),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter number of guests';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  if (int.parse(value) <= 0) {
                    return 'Number of guests must be greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedRoomType,
                decoration: const InputDecoration(
                  labelText: 'Room Type *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.king_bed),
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
                  labelText: 'Status *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.star),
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
                  labelText: 'Special Requests',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              // Booking Summary
              if (_checkInDate != null && _checkOutDate != null && _validateDates())
                _buildBookingSummary(),

              const SizedBox(height: 24),

              // Submit Button
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _clearForm,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: Colors.grey),
                      ),
                      child: const Text(
                        'Clear Form',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _submitForm(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Create Reservation',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildBookingSummary() {
    final duration = _checkOutDate!.difference(_checkInDate!).inDays;
    final totalAmount = _calculateTotalAmount();

    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📋 Booking Summary',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 12),
            _buildSummaryRow('Room Type', _selectedRoomType),
            _buildSummaryRow('Check-in', _checkInController.text),
            _buildSummaryRow('Check-out', _checkOutController.text),
            _buildSummaryRow('Duration', '$duration night(s)'),
            _buildSummaryRow('Guests', '${_guestsController.text} person(s)'),
            _buildSummaryRow('Price per night', '\$${_getRoomPrice(_selectedRoomType)}'),
            const Divider(),
            _buildSummaryRow(
              'Total Amount',
              '\$${totalAmount.toStringAsFixed(2)}',
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: isTotal ? FontWeight.normal : FontWeight.normal,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
              color: isTotal ? Colors.green : Colors.black,
            ),
          ),
        ],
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