import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'auth_page.dart';
import 'booking_form_page.dart';
import 'hotel_service.dart';
import 'reservation_service.dart';
import 'firebase_ai_service.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          unawaited(HotelService().seedHotelsIfEmpty());
                    return BookingFormPage(
            reservations: ReservationService(),
            aiService: FirebaseAiService(),
          );
        }
        return const AuthPage();
      },
    );
  }
}
