import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/dashboard_screen.dart';
import 'services/reservation_service.dart';

class HotelManagementApp extends StatelessWidget {
  const HotelManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ReservationService(),
      child: MaterialApp(
        title: 'Hotel Management System',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: const WillPopScopeWrapper(
          child: DashboardScreen(),
        ),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

// Wrapper widget to handle back button press
class WillPopScopeWrapper extends StatefulWidget {
  final Widget child;

  const WillPopScopeWrapper({super.key, required this.child});

  @override
  State<WillPopScopeWrapper> createState() => _WillPopScopeWrapperState();
}

class _WillPopScopeWrapperState extends State<WillPopScopeWrapper> {
  DateTime? _lastPressTime;

  Future<bool> _onWillPop() async {
    final currentTime = DateTime.now();
    
    // If back button is pressed twice within 2 seconds, exit app
    if (_lastPressTime == null || 
        currentTime.difference(_lastPressTime!) > const Duration(seconds: 2)) {
      _lastPressTime = currentTime;
      
      // Show snackbar message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Press back again to exit'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return false;
    }

    // Show confirmation dialog for exit
    return await _showExitConfirmationDialog();
  }

  Future<bool> _showExitConfirmationDialog() async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.exit_to_app, color: Colors.blue),
              SizedBox(width: 8),
              Text('Exit App'),
            ],
          ),
          content: const Text(
            'Are you sure you want to exit the Hotel Management System?',
            style: TextStyle(fontSize: 16),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(
                foregroundColor: Colors.grey,
              ),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Exit'),
            ),
          ],
        );
      },
    );
    
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: widget.child,
    );
  }
}