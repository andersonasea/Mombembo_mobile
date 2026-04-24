import "../../core/api_client.dart";

class PaymentsApi {
  PaymentsApi(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> create({
    required String bookingId,
    required String method,
    required String phoneNumber,
  }) async {
    final response = await _client.post(
      "/payments",
      auth: true,
      body: {
        "bookingId": bookingId,
        "method": method,
        "phoneNumber": phoneNumber,
      },
    );
    final data = response["data"];
    if (data is Map<String, dynamic>) return data;
    throw ApiException(500, "Format payment invalide");
  }
}
