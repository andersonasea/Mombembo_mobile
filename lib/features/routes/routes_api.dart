import "../../core/api_client.dart";

class RoutesApi {
  RoutesApi(this._client);
  final ApiClient _client;

  Future<List<dynamic>> listByCompany(String companyId) async {
    final response = await _client.get(
      "/routes",
      query: {"companyId": companyId},
    );
    final data = response["data"];
    if (data is List<dynamic>) return data;
    throw ApiException(500, "Format routes invalide");
  }
}
