import "package:flutter/material.dart";

import "../../core/api_client.dart";
import "../schedules/schedules_screen.dart";
import "routes_api.dart";

class RoutesScreen extends StatefulWidget {
  const RoutesScreen({
    super.key,
    required this.apiClient,
    required this.company,
  });

  final ApiClient apiClient;
  final Map<String, dynamic> company;

  @override
  State<RoutesScreen> createState() => _RoutesScreenState();
}

class _RoutesScreenState extends State<RoutesScreen> {
  late final RoutesApi _api = RoutesApi(widget.apiClient);
  bool _loading = true;
  String? _error;
  List<dynamic> _routes = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _api.listByCompany(widget.company["id"].toString());
      setState(() => _routes = list);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.company["name"]?.toString() ?? "Trajets")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : _routes.isEmpty
          ? const Center(child: Text("Aucune destination disponible"))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _routes.length,
              itemBuilder: (context, index) {
                final route = _routes[index] as Map<String, dynamic>;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    title: Text(
                      "${route["departure"] ?? "-"} -> ${route["destination"] ?? "-"}",
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        "${route["price"] ?? "-"} CDF • ${route["durationMinutes"] ?? "-"} min",
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SchedulesScreen(
                            apiClient: widget.apiClient,
                            route: route,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
