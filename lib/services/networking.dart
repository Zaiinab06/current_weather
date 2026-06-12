import 'package:http/http.dart' as http;
import 'dart:convert';

class NetworkHelper {
  final String url;
  NetworkHelper(this.url);

  // Iska return type hum ne Map kar diya taake model class isay samajh sake
  Future<Map<String, dynamic>?> getData() async {
    http.Response response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      String data = response.body;
      return jsonDecode(data) as Map<String, dynamic>;
    } else {
      print(response.statusCode);
      return null;
    }
  }
}
