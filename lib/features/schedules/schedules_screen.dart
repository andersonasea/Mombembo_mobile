import "package:flutter/material.dart";

import "../../core/api_client.dart";
import "../bookings/booking_screen.dart";
import "schedules_api.dart";

class SchedulesScreen extends StatefulWidget {
  const SchedulesScreen({
    super.key,
    required this.apiClient,
    required this.route,
  });

  final ApiClient apiClient;
  final Map<String, dynamic> route;

  @override
  State<SchedulesScreen> createState() => _SchedulesScreenState();
}

class _SchedulesScreenState extends State<SchedulesScreen> {
  late final SchedulesApi _api = SchedulesApi(widget.apiClient);
  bool _loading = true;
  String? _error;
  List<dynamic> _schedules = const [];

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
      final list = await _api.listByRoute(widget.route["id"].toString());
      setState(() => _schedules = list);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final routeTitle =
        "${widget.route["departure"] ?? "-"} -> ${widget.route["destination"] ?? "-"}";
    return Scaffold(
      appBar: AppBar(title: const Text("Horaires disponibles")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : _schedules.isEmpty
          ? const Center(child: Text("Aucun horaire disponible"))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _schedules.length,
              itemBuilder: (context, index) {
                final schedule = _schedules[index] as Map<String, dynamic>;
                final departure = DateTime.tryParse(
                  schedule["departureTime"]?.toString() ?? "",
                );
                debugPrint(
                  "Schedule[$index] departureTime=${schedule["departureTime"]} parsed=$departure",
                );
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    title: Text(
                      routeTitle,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        "${departure?.toLocal() ?? "Date inconnue"}\n"
                        "Places: ${schedule["availableSeats"] ?? "-"}",
                      ),
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BookingScreen(
                            apiClient: widget.apiClient,
                            schedule: schedule,
                            route: widget.route,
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
