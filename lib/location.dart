//this function deal with calling geocode api to get the latitude and longitude of the any entered address, we gonna use this for event location

import 'dart:convert';
import 'package:http/http.dart' as http;

Future<List> getCoordinates(String address) async {
  final apiKey = "AIzaSyCTxw759gV1fkaNvzY0gR0F9mF-aioLU4o";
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
    print('Error');
  }
  return [];
}
// Function to get the proper address from latitude and longitude
Future<String> getAddress(double latitude, double longitude) async {
  final apiKey = "AIzaSyCTxw759gV1fkaNvzY0gR0F9mF-aioLU4o";
  final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/geocode/json?latlng=$latitude,$longitude&key=$apiKey');

  try {
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['status'] == 'OK') {
        final address = data['results'][0]['formatted_address'];
        return address;
      }
    }
  } catch (e) {
    print('Error');
  }
  return "Address not found";
}