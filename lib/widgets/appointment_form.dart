import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/appointment.dart';

class AppointmentForm extends StatefulWidget {
  const AppointmentForm({super.key, required this.onSubmit});

  final Future<void> Function(Appointment appointment) onSubmit;

  @override
  State<AppointmentForm> createState() => _AppointmentFormState();
}

class _AppointmentFormState extends State<AppointmentForm> {
  final _formKey = GlobalKey<FormState>();
  final _clientController = TextEditingController();
  final _serviceController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now().add(const Duration(hours: 1));

  @override
  void dispose() {
    _clientController.dispose();
    _serviceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 180)),
      locale: const Locale('es'),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate),
    );

    if (time == null) return;

    setState(() {
      _selectedDate = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('EEEE d MMMM, HH:mm', 'es').format(_selectedDate);
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _clientController,
            decoration: const InputDecoration(labelText: 'Nombre del cliente'),
            validator: (value) => (value == null || value.isEmpty)
                ? 'Ingresa un nombre para identificar el turno'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _serviceController,
            decoration: const InputDecoration(labelText: 'Servicio / Motivo'),
            validator: (value) => (value == null || value.isEmpty)
                ? 'Describe el servicio o motivo de la cita'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _notesController,
            decoration: const InputDecoration(labelText: 'Notas (opcional)'),
            minLines: 1,
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Fecha y hora'),
            subtitle: Text(dateLabel),
            trailing: IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: _pickDate,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                await widget.onSubmit(
                  Appointment(
                    id: '',
                    clientName: _clientController.text,
                    service: _serviceController.text,
                    scheduledAt: _selectedDate,
                    notes: _notesController.text.isEmpty ? null : _notesController.text,
                  ),
                );
                if (mounted) Navigator.of(context).pop();
              },
              child: const Text('Guardar turno'),
            ),
          ),
        ],
      ),
    );
  }
}
