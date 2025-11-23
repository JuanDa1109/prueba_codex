import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum AppointmentStatus { pending, confirmed, completed, cancelled }

extension AppointmentStatusX on AppointmentStatus {
  String get label {
    switch (this) {
      case AppointmentStatus.pending:
        return 'Pendiente';
      case AppointmentStatus.confirmed:
        return 'Confirmada';
      case AppointmentStatus.completed:
        return 'Completada';
      case AppointmentStatus.cancelled:
        return 'Cancelada';
    }
  }

  Color badgeColor(ColorScheme scheme) {
    switch (this) {
      case AppointmentStatus.pending:
        return scheme.secondaryContainer;
      case AppointmentStatus.confirmed:
        return scheme.primaryContainer;
      case AppointmentStatus.completed:
        return scheme.tertiaryContainer;
      case AppointmentStatus.cancelled:
        return scheme.errorContainer;
    }
  }
}

class Appointment {
  Appointment({
    required this.id,
    required this.clientName,
    required this.service,
    required this.scheduledAt,
    this.status = AppointmentStatus.pending,
    this.notes,
  });

  factory Appointment.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return Appointment(
      id: doc.id,
      clientName: data['clientName'] as String? ?? 'Cliente',
      service: data['service'] as String? ?? 'Servicio',
      scheduledAt: (data['scheduledAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: AppointmentStatus.values.firstWhere(
        (status) => status.name == (data['status'] as String? ?? AppointmentStatus.pending.name),
        orElse: () => AppointmentStatus.pending,
      ),
      notes: data['notes'] as String?,
    );
  }

  final String id;
  final String clientName;
  final String service;
  final DateTime scheduledAt;
  final AppointmentStatus status;
  final String? notes;

  Map<String, dynamic> toMap() {
    return {
      'clientName': clientName,
      'service': service,
      'scheduledAt': Timestamp.fromDate(scheduledAt),
      'status': status.name,
      'notes': notes,
    };
  }

  Appointment copyWith({
    String? id,
    String? clientName,
    String? service,
    DateTime? scheduledAt,
    AppointmentStatus? status,
    String? notes,
  }) {
    return Appointment(
      id: id ?? this.id,
      clientName: clientName ?? this.clientName,
      service: service ?? this.service,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }

  String get formattedDate => DateFormat('EEE d MMM, HH:mm', 'es').format(scheduledAt);
}
