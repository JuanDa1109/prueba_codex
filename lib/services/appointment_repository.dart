import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/appointment.dart';

class AppointmentRepository {
  AppointmentRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _userCollection(String userId) {
    return _firestore.collection('users').doc(userId).collection('appointments');
  }

  Future<List<Appointment>> fetchAppointments(String userId) async {
    final query = await _userCollection(userId)
        .orderBy('scheduledAt', descending: false)
        .get();
    return query.docs.map(Appointment.fromFirestore).toList();
  }

  Future<Appointment> createAppointment(String userId, Appointment appointment) async {
    final reference = _userCollection(userId).doc();
    await reference.set(appointment.copyWith(id: reference.id).toMap());
    final snapshot = await reference.get();
    return Appointment.fromFirestore(snapshot);
  }

  Future<void> updateStatus(String userId, String appointmentId, AppointmentStatus status) {
    return _userCollection(userId)
        .doc(appointmentId)
        .update({'status': status.name});
  }

  Future<void> delete(String userId, String appointmentId) {
    return _userCollection(userId).doc(appointmentId).delete();
  }
}
