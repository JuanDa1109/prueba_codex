import 'package:flutter/material.dart';

import '../controllers/session_controller.dart';
import '../models/appointment.dart';
import '../widgets/appointment_card.dart';
import '../widgets/appointment_form.dart';

class AppointmentHome extends StatefulWidget {
  const AppointmentHome({super.key, required this.controller});

  final SessionController controller;

  @override
  State<AppointmentHome> createState() => _AppointmentHomeState();
}

class _AppointmentHomeState extends State<AppointmentHome> {
  AppointmentStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final appointments = controller.appointments.where((appointment) {
      if (_statusFilter == null) return true;
      return appointment.status == _statusFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agenda de turnos'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: controller.isLoading ? null : controller.signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          _SummaryBanner(controller: controller),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: Row(
              children: [
                const Text('Estado:'),
                const SizedBox(width: 8),
                DropdownButton<AppointmentStatus?>(
                  value: _statusFilter,
                  hint: const Text('Todos'),
                  items: [
                    const DropdownMenuItem<AppointmentStatus?>(
                      value: null,
                      child: Text('Todos'),
                    ),
                    ...AppointmentStatus.values.map(
                      (status) => DropdownMenuItem<AppointmentStatus?>(
                        value: status,
                        child: Text(status.label),
                      ),
                    ),
                  ],
                  onChanged: (status) => setState(() => _statusFilter = status),
                ),
                const Spacer(),
                if (controller.isLoading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),
          Expanded(
            child: appointments.isEmpty
                ? const _EmptyState()
                : ListView.builder(
                    itemCount: appointments.length,
                    itemBuilder: (context, index) {
                      final appointment = appointments[index];
                      return AppointmentCard(
                        appointment: appointment,
                        onStatusChange: (status) => controller.updateAppointmentStatus(
                          appointment.id,
                          status,
                        ),
                        onDelete: () => controller.deleteAppointment(appointment.id),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.isLoading
            ? null
            : () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (context) => Padding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom,
                      left: 16,
                      right: 16,
                      top: 24,
                    ),
                    child: AppointmentForm(
                      onSubmit: controller.addAppointment,
                    ),
                  ),
                );
              },
        icon: const Icon(Icons.add),
        label: const Text('Nuevo turno'),
      ),
    );
  }
}

class _SummaryBanner extends StatelessWidget {
  const _SummaryBanner({required this.controller});

  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    final pending = controller.appointments
        .where((appointment) => appointment.status == AppointmentStatus.pending)
        .length;
    final confirmed = controller.appointments
        .where((appointment) => appointment.status == AppointmentStatus.confirmed)
        .length;
    final completed = controller.appointments
        .where((appointment) => appointment.status == AppointmentStatus.completed)
        .length;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hola, ${controller.user?.displayName ?? 'dueño'}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text('Resumen de tu agenda de hoy'),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _Badge(label: 'Pendientes', value: pending.toString()),
              const SizedBox(height: 6),
              _Badge(label: 'Confirmadas', value: confirmed.toString()),
              const SizedBox(height: 6),
              _Badge(label: 'Completadas', value: completed.toString()),
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(label),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 48, color: scheme.outline),
            const SizedBox(height: 12),
            const Text(
              'Aún no hay turnos',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Agrega tu primer turno para comenzar a usar tu agenda.'),
          ],
        ),
      ),
    );
  }
}
