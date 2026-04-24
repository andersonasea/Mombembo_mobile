import "package:flutter/material.dart";

import "../../core/api_client.dart";
import "../payments/payment_screen.dart";
import "bookings_api.dart";

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    required this.apiClient,
    required this.schedule,
    required this.route,
  });

  final ApiClient apiClient;
  final Map<String, dynamic> schedule;
  final Map<String, dynamic> route;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  late final BookingsApi _bookingsApi = BookingsApi(widget.apiClient);
  List<int> _selectedSeats = const [];
  bool _scheduleLoading = true;
  Map<String, dynamic>? _scheduleDetail;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadScheduleDetail();
  }

  Future<void> _loadScheduleDetail() async {
    setState(() {
      _scheduleLoading = true;
      _error = null;
    });
    try {
      final response = await widget.apiClient.get(
        "/schedules/${widget.schedule["id"]}",
      );
      final data = response["data"];
      if (data is Map<String, dynamic>) {
        setState(() => _scheduleDetail = data);
      }
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      setState(() => _scheduleLoading = false);
    }
  }

  void _toggleSeat(int seat) {
    final takenSeats = ((_scheduleDetail?["seatSelections"] as List<dynamic>?) ?? [])
        .map(
          (s) =>
              ((s as Map<String, dynamic>)["seatNumber"] as num?)?.toInt() ?? -1,
        )
        .toSet();
    if (takenSeats.contains(seat)) return;
    setState(() {
      if (_selectedSeats.contains(seat)) {
        _selectedSeats = _selectedSeats.where((s) => s != seat).toList();
      } else {
        _selectedSeats = [..._selectedSeats, seat]..sort();
      }
    });
  }

  Future<void> _createBooking() async {
    if (_selectedSeats.isEmpty) {
      setState(() => _error = "Choisissez au moins une place");
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final booking = await _bookingsApi.create(
        scheduleId: widget.schedule["id"].toString(),
        selectedSeats: _selectedSeats,
      );
      final bookingId = booking["id"]?.toString();
      if (bookingId == null || bookingId.isEmpty) {
        throw ApiException(500, "ID réservation manquant");
      }
      final bookingDetails = await _bookingsApi.getById(bookingId);
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PaymentScreen(
            apiClient: widget.apiClient,
            booking: bookingDetails,
          ),
        ),
      );
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxSeats =
        (_scheduleDetail?["bus"]?["totalSeats"] as num?)?.toInt() ??
        (widget.schedule["availableSeats"] as num?)?.toInt() ??
        1;
    final takenSeats = ((_scheduleDetail?["seatSelections"] as List<dynamic>?) ?? [])
        .map(
          (s) =>
              ((s as Map<String, dynamic>)["seatNumber"] as num?)?.toInt() ?? -1,
        )
        .where((seat) => seat > 0)
        .toSet();
    final availableNow = maxSeats - takenSeats.length;
    final price = (widget.route["price"] as num?)?.toDouble() ?? 0;
    final total = price * _selectedSeats.length;
    return Scaffold(
      appBar: AppBar(title: const Text("Réservation")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${widget.route["departure"]} -> ${widget.route["destination"]}",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text("Prix/place: ${price.toStringAsFixed(0)} CDF"),
                  const SizedBox(height: 8),
                  Text("Places disponibles: $availableNow / $maxSeats"),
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
                  const Text(
                    "Choisissez vos places",
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  if (_scheduleLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: CircularProgressIndicator(),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(maxSeats, (index) {
                        final seatNumber = index + 1;
                        final isTaken = takenSeats.contains(seatNumber);
                        final isSelected = _selectedSeats.contains(seatNumber);
                        return InkWell(
                          onTap: (isTaken || _loading)
                              ? null
                              : () => _toggleSeat(seatNumber),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 44,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isTaken
                                  ? Colors.grey.shade300
                                  : isSelected
                                  ? const Color(0xFFFFEDD5)
                                  : Colors.white,
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFEA580C)
                                    : Colors.grey.shade400,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              "$seatNumber",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: isTaken ? Colors.grey.shade600 : null,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      _SeatLegendItem(
                        label: "Libre",
                        fillColor: Colors.white,
                        borderColor: Colors.grey,
                      ),
                      _SeatLegendItem(
                        label: "Sélectionnée",
                        fillColor: const Color(0xFFFFEDD5),
                        borderColor: const Color(0xFFEA580C),
                      ),
                      _SeatLegendItem(
                        label: "Occupée",
                        fillColor: Color(0xFFE5E7EB),
                        borderColor: Color(0xFF9CA3AF),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Places choisies: ${_selectedSeats.isEmpty ? "-" : _selectedSeats.join(", ")}",
                  ),
                  Text("Total: ${total.toStringAsFixed(0)} CDF"),
                ],
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _loading ? null : _createBooking,
            child: _loading
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text("Confirmer la réservation"),
          ),
        ],
      ),
    );
  }
}

class _SeatLegendItem extends StatelessWidget {
  const _SeatLegendItem({
    required this.label,
    required this.fillColor,
    required this.borderColor,
  });

  final String label;
  final Color fillColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: borderColor),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
