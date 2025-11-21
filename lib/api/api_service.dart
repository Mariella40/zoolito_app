import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class ApiService {
  static const String baseUrl = "http://192.168.1.8:8000/api";

  static Future<List<dynamic>> fetchPets() async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse("$baseUrl/pets/"),
      headers: {"Authorization": "Bearer $token"},
    );
    return jsonDecode(response.body);
  }

  static Future<bool> addPet(Map<String, dynamic> petData) async {
    final token = await AuthService.getToken();
    final response = await http.post(
      Uri.parse("$baseUrl/pets/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode(petData),
    );
    return response.statusCode == 201;
  }

  static Future<List<dynamic>> fetchRequests() async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse("$baseUrl/requests/"),
      headers: {"Authorization": "Bearer $token"},
    );
    return jsonDecode(response.body);
  }

  static Future<bool> addRequest({
    required String serviceType, // "traslado"|"paseo"|"veterinaria"
    required String scheduleType, // "immediate"|"scheduled"
    DateTime? scheduledDatetime,
    required String originText,
    double? originLat,
    double? originLng,
    required String destText,
    double? destLat,
    double? destLng,
    int? petId, // si usas mascota guardada
    String? quickPetName, // si usas quick pet
    String? quickPetSpecies,
    String? quickPetNotes,
    String? observations,
  }) async {
    final token = await AuthService.getToken();
    final uri = Uri.parse("$baseUrl/requests/");
    final Map<String, dynamic> payload = {
      "service_type": serviceType,
      "schedule_type": scheduleType,
      "scheduled_datetime": scheduledDatetime != null ? scheduledDatetime.toUtc().toIso8601String() : null,
      "origin_text": originText,
      "origin_lat": originLat,
      "origin_lng": originLng,
      "dest_text": destText,
      "dest_lat": destLat,
      "dest_lng": destLng,
      "observations": observations ?? "",
    };

    if (petId != null) {
      payload["pet"] = petId;
      // ensure quick_pet_* empty
      payload["quick_pet_name"] = "";
      payload["quick_pet_species"] = "";
      payload["quick_pet_notes"] = "";
    } else {
      // quick pet fields (backend acepta quick_pet_name etc.)
      payload["pet"] = null;
      payload["quick_pet_name"] = quickPetName ?? "";
      payload["quick_pet_species"] = quickPetSpecies ?? "";
      payload["quick_pet_notes"] = quickPetNotes ?? "";
    }

    final response = await http.post(
      uri,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode(payload),
    );

    return response.statusCode == 201;
  }
  // Obtener detalle de una mascota
  static Future<Map<String, dynamic>?> getPetDetail(int id) async {
    final token = await AuthService.getToken();
    final uri = Uri.parse("$baseUrl/pets/$id/");
    final response = await http.get(uri, headers: {"Authorization": "Bearer $token"});
    if (response.statusCode == 200) return jsonDecode(response.body);
    return null;
  }
  // PATCH pet
  static Future<bool> updatePet(int id, Map<String, dynamic> data) async {
    final token = await AuthService.getToken();
    final uri = Uri.parse("$baseUrl/pets/$id/");
    final response = await http.patch(
      uri,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode(data),
    );
    return response.statusCode == 200;
  }

  // Eliminar mascota
  static Future<bool> deletePet(int id) async {
    final token = await AuthService.getToken();
    final uri = Uri.parse("$baseUrl/pets/$id/");
    final response = await http.delete(uri, headers: {"Authorization": "Bearer $token"});
    return response.statusCode == 204;
  }

  // Obtener detalle de una solicitud
  static Future<Map<String, dynamic>?> getRequestDetail(int id) async {
    final token = await AuthService.getToken();
    final uri = Uri.parse("$baseUrl/requests/$id/");
    final response = await http.get(uri, headers: {"Authorization": "Bearer $token"});
    if (response.statusCode == 200) return jsonDecode(response.body);
    return null;
  }
  // PATCH request
  static Future<bool> updateRequest(int id, Map<String, dynamic> data) async {
    final token = await AuthService.getToken();
    final uri = Uri.parse("$baseUrl/requests/$id/");
    final response = await http.patch(
      uri,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode(data),
    );
    return response.statusCode == 200;
  }

  // Eliminar solicitud
  static Future<bool> deleteRequest(int id) async {
    final token = await AuthService.getToken();
    final uri = Uri.parse("$baseUrl/requests/$id/");
    final response = await http.delete(uri, headers: {"Authorization": "Bearer $token"});
    return response.statusCode == 204;
  }

  static Future<Map<String, dynamic>?> register({
    required String username,
    required String email,
    required String password,
    required String password2,
    String? firstName,
    String? lastName,
    String role = 'user',
  }) async {
    final uri = Uri.parse("$baseUrl/register/");
    final response = await http.post(
      uri,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": username,
        "email": email,
        "password": password,
        "password2": password2,
        "first_name": firstName ?? "",
        "last_name": lastName ?? "",
        "role": role, // <-- incluido en el body
      }),
    );

    if (response.statusCode == 201) {
      try {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } catch (e) {
        return {"error": "Respuesta inválida del servidor"};
      }
    } else {
      // intentar parsear errores de validación devueltos por el backend
      try {
        final body = jsonDecode(response.body);
        return {"error": body};
      } catch (e) {
        return {"error": "Registro fallido (${response.statusCode})"};
      }
    }
  }
  // Lista solicitudes disponibles para guía
  static Future<List<dynamic>> fetchGuideAvailableRequests() async {
    final token = await AuthService.getToken();
    final uri = Uri.parse("$baseUrl/guide/available-requests/");
    final res = await http.get(uri, headers: {"Authorization":"Bearer $token"});
    return res.statusCode==200 ? jsonDecode(res.body) : [];
  }

  static Future<List<dynamic>> fetchGuideAssignedRequests() async {
    final token = await AuthService.getToken();
    final uri = Uri.parse("$baseUrl/guide/assigned-requests/");
    final res = await http.get(uri, headers: {"Authorization":"Bearer $token"});
    return res.statusCode==200 ? jsonDecode(res.body) : [];
  }

  static Future<bool> acceptRequest(int requestId) async {
    final token = await AuthService.getToken();
    final uri = Uri.parse("$baseUrl/requests/$requestId/accept/");
    final res = await http.post(uri, headers: {"Authorization":"Bearer $token","Content-Type":"application/json"});
    return res.statusCode == 200;
  }

  static Future<Map<String, dynamic>?> createMilestone(int requestId, String milestoneKey) async {
    final token = await AuthService.getToken();
    final uri = Uri.parse("$baseUrl/requests/$requestId/milestones/");
    final body = jsonEncode({"milestone": milestoneKey});
    final res = await http.post(uri, headers: {"Authorization":"Bearer $token","Content-Type":"application/json"}, body: body);
    if (res.statusCode == 201) return jsonDecode(res.body);
    try { return {"error": jsonDecode(res.body)}; } catch (e) { return {"error": "error"}; }
  }

  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final token = await AuthService.getToken();
    if (token == null) return null;
    final uri = Uri.parse("$baseUrl/me/");
    final res = await http.get(uri, headers: {"Authorization": "Bearer $token"});
    if (res.statusCode == 200) {
      try {
        return jsonDecode(res.body) as Map<String, dynamic>;
      } catch (e) {
        return null;
      }
    }
    return null;
  }
  // Pendientes de feedback (usuario)
  static Future<List<dynamic>> fetchPendingFeedback() async {
    final token = await AuthService.getToken();
    final uri = Uri.parse("$baseUrl/requests/pending-feedback/");
    final res = await http.get(uri, headers: {"Authorization": "Bearer $token"});
    return res.statusCode == 200 ? jsonDecode(res.body) : [];
  }

  // Enviar rating
  static Future<bool> submitRating(int requestId, int stars, String comment) async {
    final token = await AuthService.getToken();
    final uri = Uri.parse("$baseUrl/requests/$requestId/rating/");
    final res = await http.post(
      uri,
      headers: {"Authorization": "Bearer $token", "Content-Type": "application/json"},
      body: jsonEncode({"stars": stars, "comment": comment}),
    );
    return res.statusCode == 201;
  }

  // Perfil público del guía (promedio)
  static Future<Map<String, dynamic>?> fetchGuideProfile(int guideId) async {
    final uri = Uri.parse("$baseUrl/guides/$guideId/profile/");
    final res = await http.get(uri);
    if (res.statusCode == 200) return jsonDecode(res.body);
    return null;
  }

  // Historial de solicitudes del usuario (incluye rating si existe)
  static Future<List<dynamic>> fetchUserHistoryRequests() async {
    final token = await AuthService.getToken();
    final uri = Uri.parse("$baseUrl/history/requests/");
    final res = await http.get(uri, headers: {"Authorization": "Bearer $token"});
    return res.statusCode == 200 ? jsonDecode(res.body) : [];
  }
}
