import "package:flutter/material.dart";

import "../../core/api_client.dart";
import "../routes/routes_api.dart";
import "../schedules/schedules_screen.dart";

class CompanyDetailScreen extends StatefulWidget {
  const CompanyDetailScreen({
    super.key,
    required this.apiClient,
    required this.company,
  });

  final ApiClient apiClient;
  final Map<String, dynamic> company;

  @override
  State<CompanyDetailScreen> createState() => _CompanyDetailScreenState();
}

class _CompanyDetailScreenState extends State<CompanyDetailScreen> {
  late final RoutesApi _routesApi = RoutesApi(widget.apiClient);
  bool _loading = true;
  String? _error;
  List<dynamic> _routes = const [];

  @override
  void initState() {
    super.initState();
    _loadRoutes();
  }

  Future<void> _loadRoutes() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final companyId = widget.company["id"]?.toString() ?? "";
      final list = await _routesApi.listByCompany(companyId);
      if (!mounted) return;
      setState(() => _routes = list);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.company["name"]?.toString() ?? "-";
    final description = widget.company["description"]?.toString();
    final phone = widget.company["phone"]?.toString();
    final email = widget.company["email"]?.toString();

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: RefreshIndicator(
        onRefresh: _loadRoutes,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (description != null && description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(description),
                    ],
                    if ((phone != null && phone.isNotEmpty) ||
                        (email != null && email.isNotEmpty)) ...[
                      const SizedBox(height: 8),
                      Text(
                        "${phone?.isNotEmpty == true ? phone : "-"} • ${email?.isNotEmpty == true ? email : "-"}",
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Destinations disponibles",
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: 8),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Card(
                child: ListTile(
                  title: const Text("Impossible de charger les destinations"),
                  subtitle: Text(_error!),
                  trailing: TextButton(
                    onPressed: _loadRoutes,
                    child: const Text("Réessayer"),
                  ),
                ),
              )
            else if (_routes.isEmpty)
              const Card(
                child: ListTile(
                  title: Text("Aucune destination disponible"),
                ),
              )
            else
              ..._routes.map((item) {
                final route = item as Map<String, dynamic>;
                final price = (route["price"] as num?)?.toDouble() ?? 0;
                final duration = (route["durationMinutes"] as num?)?.toInt();
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      "${route["departure"] ?? "-"} -> ${route["destination"] ?? "-"}",
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        "${price.toStringAsFixed(0)} CDF${duration != null ? " • $duration min" : ""}",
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
              }),
          ],
        ),
      ),
    );
  }
}
