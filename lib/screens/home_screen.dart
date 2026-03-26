import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/service.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/service_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ShoeService> _services = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  Future<void> _loadServices() async {
    setState(() { _loading = true; _error = null; });
    try {
      final token = context.read<AuthService>().token;
      final data = await ApiService.get('/api/services', token: token);
      final list = (data as List).map((e) => ShoeService.fromJson(e)).where((s) => s.active).toList();
      setState(() { _services = list; _loading = false; });
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        _handleUnauthorized();
      } else {
        setState(() { _error = e.message; _loading = false; });
      }
    } catch (e) {
      setState(() { _error = 'Error de conexión'; _loading = false; });
    }
  }

  void _handleUnauthorized() {
    context.read<AuthService>().logout();
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sesión expirada. Iniciá sesión nuevamente.'), backgroundColor: Colors.orange),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shoe Shine'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            tooltip: 'Mis Citas',
            onPressed: () => Navigator.pushNamed(context, '/my-appointments'),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                auth.logout();
                Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                enabled: false,
                child: Text(
                  'Hola, ${auth.user?.firstName ?? ""}',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'logout', child: Text('Cerrar Sesión')),
            ],
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: _loadServices, child: const Text('Reintentar')),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadServices,
                  child: _services.isEmpty
                      ? const Center(child: Text('No hay servicios disponibles'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _services.length,
                          itemBuilder: (context, index) {
                            final service = _services[index];
                            return ServiceCard(
                              service: service,
                              onBook: () {
                                Navigator.pushNamed(context, '/booking', arguments: service);
                              },
                            );
                          },
                        ),
                ),
    );
  }
}
