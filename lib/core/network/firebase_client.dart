import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseClient {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Collection references
  CollectionReference<Map<String, dynamic>> get users =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get vehicles =>
      _firestore.collection('vehicles');

  CollectionReference<Map<String, dynamic>> get stations =>
      _firestore.collection('stations');

  CollectionReference<Map<String, dynamic>> get sessions =>
      _firestore.collection('sessions');

  CollectionReference<Map<String, dynamic>> get transactions =>
      _firestore.collection('transactions');

  CollectionReference<Map<String, dynamic>> get paymentMethods =>
      _firestore.collection('payment_methods');

  CollectionReference<Map<String, dynamic>> stationReviews(String stationId) =>
      _firestore.collection('stations').doc(stationId).collection('reviews');

  // Storage references
  Reference profilePhotos(String uid) =>
      _storage.ref().child('profile_photos/$uid');

  Reference stationImages(String stationId) =>
      _storage.ref().child('station_images/$stationId');
}
