import "../../core/api_client.dart";

class BookingsApi {
  BookingsApi(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> create({
    required String scheduleId,
    int? seatsBooked,
    List<int>? selectedSeats,
  }) async {
    final body = <String, dynamic>{"scheduleId": scheduleId};
    if (selectedSeats != null && selectedSeats.isNotEmpty) {
      body["selectedSeats"] = selectedSeats;
    } else if (seatsBooked != null && seatsBooked > 0) {
      body["seatsBooked"] = seatsBooked;
    }

    final response = await _client.post(
      "/bookings",
      auth: true,
      body: body,
    );
    final data = response["data"];
    if (data is Map<String, dynamic>) return data;
    throw ApiException(500, "Format booking invalide");
  }

  Future<Map<String, dynamic>> getById(String id) async {
    final response = await _client.get("/bookings/$id", auth: true);
    final data = response["data"];
    if (data is Map<String, dynamic>) return data;
    throw ApiException(500, "Format booking invalide");
  }
}
