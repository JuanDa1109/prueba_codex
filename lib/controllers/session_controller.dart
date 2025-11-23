import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../firebase_options.dart';
import '../models/appointment.dart';
import '../services/appointment_repository.dart';
import '../services/auth_service.dart';

class SessionController extends ChangeNotifier {
  SessionController({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _authService = AuthService(auth: auth),
        _repository = AppointmentRepository(firestore: firestore);

  final AuthService _authService;
  final AppointmentRepository _repository;

  bool _isReady = false;
  bool _isLoading = false;
  bool _onboardingCompleted = false;
  String? _errorMessage;
  String? _initializationError;
  List<Appointment> _appointments = <Appointment>[];

  bool get isReady => _isReady;
  bool get isLoading => _isLoading;
  bool get onboardingCompleted => _onboardingCompleted;
  bool get isSignedIn => _authService.currentUser != null;
  String? get errorMessage => _errorMessage;
  String? get initializationError => _initializationError;
  User? get user => _authService.currentUser;
  List<Appointment> get appointments => _appointments;

  Future<void> initialize() async {
    _isReady = false;
    notifyListeners();

    try {
      _initializationError = null;
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      _isReady = true;
      await _refreshAppointments();
    } on FirebaseException catch (error) {
      _initializationError = error.message ?? 'No pudimos inicializar la app.';
      _isReady = true;
    } on Exception catch (error) {
      _initializationError = error.toString();
      _isReady = true;
    } finally {
      notifyListeners();
    }
  }

  Future<void> loadOnboardingState() async {
    final prefs = await SharedPreferences.getInstance();
    _onboardingCompleted = prefs.getBool('onboarding_completed') ?? false;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
    _onboardingCompleted = true;
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.signInWithGoogle();
      await _refreshAppointments();
    } on FirebaseAuthException catch (error) {
      _errorMessage = error.message ?? 'No pudimos iniciar sesión.';
    } on Exception catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _appointments = <Appointment>[];
    notifyListeners();
  }

  Future<void> addAppointment(Appointment appointment) async {
    if (user == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      final created = await _repository.createAppointment(user!.uid, appointment);
      _appointments = [..._appointments, created];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateAppointmentStatus(String appointmentId, AppointmentStatus status) async {
    if (user == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      await _repository.updateStatus(user!.uid, appointmentId, status);
      _appointments = _appointments
          .map((appointment) => appointment.id == appointmentId
              ? appointment.copyWith(status: status)
              : appointment)
          .toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteAppointment(String appointmentId) async {
    if (user == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      await _repository.delete(user!.uid, appointmentId);
      _appointments = _appointments.where((app) => app.id != appointmentId).toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _refreshAppointments() async {
    if (user == null) {
      _appointments = <Appointment>[];
      return;
    }

    _appointments = await _repository.fetchAppointments(user!.uid);
  }

  Future<void> retryInitialization() async {
    await initialize();
  }
}
