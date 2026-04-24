import "package:flutter/material.dart";

import "../../core/api_client.dart";
import "company_detail_screen.dart";
import "companies_api.dart";

class CompaniesScreen extends StatefulWidget {
  const CompaniesScreen({
    super.key,
    required this.apiClient,
  });

  final ApiClient apiClient;

  @override
  State<CompaniesScreen> createState() => _CompaniesScreenState();
}

class _CompaniesScreenState extends State<CompaniesScreen> {
  late final CompaniesApi _api = CompaniesApi(widget.apiClient);
  bool _loading = true;
  String? _error;
  List<dynamic> _companies = const [];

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
      final list = await _api.listCompanies();
      setState(() => _companies = list);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sociétés de Transport")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : _companies.isEmpty
          ? const Center(
              child: Text("Aucune société disponible"),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _companies.length,
                itemBuilder: (context, index) {
                  final company = _companies[index] as Map<String, dynamic>;
                  final count = company["_count"] as Map<String, dynamic>?;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: Container(
                        height: 46,
                        width: 46,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEDD5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.directions_bus,
                          color: Color(0xFFEA580C),
                        ),
                      ),
                      title: Text(
                        company["name"]?.toString() ?? "-",
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          "${count?["routes"] ?? 0} destination(s) • ${count?["buses"] ?? 0} bus",
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CompanyDetailScreen(
                              apiClient: widget.apiClient,
                              company: company,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
    );
  }
}
