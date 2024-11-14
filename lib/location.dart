
//this is for geocoding
import 'dart:convert';
import 'package:http/http.dart' as http;

Future<List> getCoordinates(String address) async {
  final apiKey = "AIzaSyCTxw759gV1fkaNvzY0gR0F9mF-aioLU4o"; // Replace with your geolocation API key
  final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(address)}&key=$apiKey');

  try {
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['status'] == 'OK') {
        final location = data['results'][0]['geometry']['location'];
        final latitude = location['lat'];
        final longitude = location['lng'];
        return [latitude,longitude];
      }
    }
  } catch (e) {
    print('Error: $e');
  }
  return [];
}