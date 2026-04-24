import "../../core/api_client.dart";

class CompaniesApi {
  CompaniesApi(this._client);
  final ApiClient _client;

  Future<List<dynamic>> listCompanies() async {
    final response = await _client.get("/companies");
    final data = response["data"];
    if (data is List<dynamic>) return data;
    throw ApiException(500, "Format companies invalide");
  }
}
