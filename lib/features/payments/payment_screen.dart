import "package:flutter/material.dart";

import "../../core/api_client.dart";
import "payments_api.dart";

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({
    super.key,
    required this.apiClient,
    required this.booking,
  });

  final ApiClient apiClient;
  final Map<String, dynamic> booking;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late final PaymentsApi _paymentsApi = PaymentsApi(widget.apiClient);
  final TextEditingController _phoneController = TextEditingController();
  String _method = "MPESA";
  bool _loading = false;
  String? _status;

  Future<void> _pay() async {
    setState(() {
      _loading = true;
      _status = null;
    });
    try {
      await _paymentsApi.create(
        bookingId: widget.booking["id"].toString(),
        method: _method,
        phoneNumber: _phoneController.text.trim(),
      );
      setState(() => _status = "Paiement initié avec succès");
    } on ApiException catch (e) {
      setState(() => _status = "Erreur paiement: ${e.message}");
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = (widget.booking["totalPrice"] as num?)?.toDouble() ?? 0;
    final seatSelections = (widget.booking["seatSelections"] as List<dynamic>?)
        ?.map(
          (s) =>
              ((s as Map<String, dynamic>)["seatNumber"] as num?)?.toInt() ?? -1,
        )
        .where((seat) => seat > 0)
        .toList();
    final schedule = widget.booking["schedule"] as Map<String, dynamic>?;
    final route = schedule?["route"] as Map<String, dynamic>?;
    final bus = schedule?["bus"] as Map<String, dynamic>?;
    final departure = DateTime.tryParse(
      schedule?["departureTime"]?.toString() ?? "",
    );

    return Scaffold(
      appBar: AppBar(title: const Text("Paiement")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Récapitulatif",
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text("Société: ${route?["company"]?["name"] ?? "-"}"),
                  Text(
                    "Trajet: ${route?["departure"] ?? "-"} -> ${route?["destination"] ?? "-"}",
                  ),
                  Text("Départ: ${departure?.toLocal() ?? "-"}"),
                  Text("Bus: ${bus?["model"] ?? bus?["plateNumber"] ?? "-"}"),
                  Text(
                    "Places: ${seatSelections != null && seatSelections.isNotEmpty ? seatSelections.join(", ") : (widget.booking["seatsBooked"] as num?)?.toInt() ?? 0}",
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Total: ${total.toStringAsFixed(0)} CDF",
                    style: const TextStyle(
                      color: Color(0xFFEA580C),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _method,
                    decoration: const InputDecoration(labelText: "Méthode"),
                    items: const [
                      DropdownMenuItem(value: "MPESA", child: Text("M-Pesa")),
                      DropdownMenuItem(
                        value: "AIRTEL_MONEY",
                        child: Text("Airtel Money"),
                      ),
                      DropdownMenuItem(
                        value: "ORANGE_MONEY",
                        child: Text("Orange Money"),
                      ),
                      DropdownMenuItem(
                        value: "AFRI_MONEY",
                        child: Text("Afri Money"),
                      ),
                    ],
                    onChanged: (value) =>
                        setState(() => _method = value ?? "MPESA"),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: "Numéro de téléphone",
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _loading ? null : _pay,
            child: _loading
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text("Payer ${total.toStringAsFixed(0)} CDF"),
          ),
          if (_status != null) ...[
            const SizedBox(height: 12),
            Text(_status!),
          ],
        ],
      ),
    );
  }
}
