import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/api_object.dart';

class ApiService {
  static const _base = 'https://api.restful-api.dev/objects';

  Future<List<ApiObject>> getAll() async {
    final res = await http.get(Uri.parse(_base));
    _assertOk(res);
    final list = jsonDecode(res.body) as List;
    return list.map((e) => ApiObject.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ApiObject> getById(String id) async {
    final res = await http.get(Uri.parse('$_base/$id'));
    _assertOk(res);
    return ApiObject.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<ApiObject> create(String name, Map<String, dynamic>? data) async {
    final body = jsonEncode({'name': name, if (data != null) 'data': data});
    final res = await http.post(
      Uri.parse(_base),
      headers: {'Content-Type': 'application/json'},
      body: body,
    );
    _assertOk(res);
    return ApiObject.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<ApiObject> update(String id, String name, Map<String, dynamic>? data) async {
    final body = jsonEncode({'name': name, if (data != null) 'data': data});
    final res = await http.put(
      Uri.parse('$_base/$id'),
      headers: {'Content-Type': 'application/json'},
      body: body,
    );
    _assertOk(res);
    return ApiObject.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> delete(String id) async {
    final res = await http.delete(Uri.parse('$_base/$id'));
    _assertOk(res);
  }

  void _assertOk(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
  }
}
