import 'package:cloud_firestore/cloud_firestore.dart';
import 'hotel.dart';

class HotelService {
  HotelService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  static bool _seeded = false;

  static const List<Map<String, Object>> sampleHotels = [
    {
      'name': 'Samarahan Garden Hotel',
      'city': 'Kota Samarahan',
      'price_per_night': 150,
      'latitude': 1.4672,
      'longitude': 110.4315,
    },
    {
      'name': 'Campus View Inn',
      'city': 'Kota Samarahan',
      'price_per_night': 110,
      'latitude': 1.4635,
      'longitude': 110.4262,
    },
    {
      'name': 'Borneo Lakeside Stay',
      'city': 'Kota Samarahan',
      'price_per_night': 180,
      'latitude': 1.4701,
      'longitude': 110.4350,
    },
    {
      'name': 'Kota Samarahan Suites',
      'city': 'Kota Samarahan',
      'price_per_night': 220,
      'latitude': 1.4590,
      'longitude': 110.4310,
    },
    {
      'name': 'Riverside Budget Lodge',
      'city': 'Kota Samarahan',
      'price_per_night': 90,
      'latitude': 1.4720,
      'longitude': 110.4245,
    },
  ];

  /// Adds the sample hotels once, only if the collection is empty.
  Future<void> seedHotelsIfEmpty() async {
    if (_seeded) return;
    _seeded = true;
    try {
      final col = _db.collection('hotels');
      final existing = await col.limit(1).get();
      if (existing.docs.isNotEmpty) return;
      for (final hotel in sampleHotels) {
        await col.add({
          ...hotel,
          'created_at': FieldValue.serverTimestamp(),
        });
      }
    } catch (_) {
      _seeded = false; // try again next time
    }
  }

  /// Live list of hotels that have a valid latitude and longitude.
  Stream<List<Hotel>> watchHotels() {
    return _db.collection('hotels').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Hotel.fromMap(doc.id, doc.data()))
              .whereType<Hotel>()
              .toList(),
        );
  }
}
