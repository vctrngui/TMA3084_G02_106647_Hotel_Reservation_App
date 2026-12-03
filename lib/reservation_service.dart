import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReservationService {
  ReservationService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  Future<void> save({
    required String guestName,
    required String phone,
    required DateTime checkIn,
    required int guests,
    required String roomType,
    required bool breakfast,
  }) async {
    final user = _auth.currentUser;
    await _db.collection('reservations').add({
      'user_uid': user?.uid,
      'user_email': user?.email,
      'guest_name': guestName,
      'phone': phone,
      'check_in': Timestamp.fromDate(checkIn),
      'guests': guests,
      'room_type': roomType,
      'breakfast': breakfast,
      'created_at': FieldValue.serverTimestamp(),
    });
  }
}
