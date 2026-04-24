import "../../core/api_client.dart";

class SchedulesApi {
  SchedulesApi(this._client);
  final ApiClient _client;

  Future<List<dynamic>> listByRoute(String routeId) async {
    final response = await _client.get(
      "/schedules",
      query: {"routeId": routeId},
    );
    final data = response["data"];
    if (data is List<dynamic>) return data;
    throw ApiException(500, "Format schedules invalide");
  }
}
