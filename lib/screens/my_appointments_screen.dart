import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/appointment.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/appointment_card.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  List<Appointment> _appointments = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    final auth = context.read<AuthService>();
    try {
      final data = await ApiService.get('/api/appointments/mine', token: auth.token);
      final list = (data as List).map((e) => Appointment.fromJson(e)).toList();
      setState(() { _appointments = list; _loading = false; });
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        auth.logout();
        if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
      } else {
        setState(() { _error = e.message; _loading = false; });
      }
    } catch (_) {
      setState(() { _error = 'Error de conexión'; _loading = false; });
    }
  }

  Future<void> _cancel(Appointment appointment) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancelar cita'),
        content: const Text('¿Estás seguro de que querés cancelar esta cita?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sí, cancelar')),
        ],
      ),
    );
    if (confirm != true) return;

    final auth = context.read<AuthService>();
    try {
      await ApiService.put('/api/appointments/${appointment.id}/cancel', token: auth.token);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cita cancelada'), backgroundColor: Colors.green),
      );
      _load();
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        auth.logout();
        if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Citas')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: _load, child: const Text('Reintentar')),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: _appointments.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.event_busy, size: 64, color: Colors.grey),
                              SizedBox(height: 16),
                              Text('No tenés citas aún', style: TextStyle(fontSize: 18, color: Colors.grey)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _appointments.length,
                          itemBuilder: (context, index) {
                            final apt = _appointments[index];
                            return AppointmentCard(
                              appointment: apt,
                              onCancel: apt.status == 'REQUESTED' ? () => _cancel(apt) : null,
                            );
                          },
                        ),
                ),
    );
  }
}
