//this function deal with calling geocode api to get the latitude and longitude of the any entered address, we gonna use this for event location

import 'dart:convert';
import 'package:http/http.dart' as http;


Future<List> getCoordinates(String address) async {
  final apiKey = "AIzaSyCTxw759gV1fkaNvzY0gR0F9mF-aioLU4o";
  final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(address)}&key=$apiKey');


    final response = await http.get(url);

    /* This is what api return, Amandeep Singh put it here so rest understand how it works
     {results: [{address_components: [{long_name: Oshawa, short_name: Oshawa, types: [locality, political]},
     {long_name: Regional Municipality of Durham, short_name: Regional Municipality of Durham, types: [administrative_area_level_2, political]},
     {long_name: Ontario, short_name: ON, types: [administrative_area_level_1, political]},
     {long_name: Canada, short_name: CA, types: [country, political]}], formatted_address: Oshawa, ON, Canada,
     geometry: {bounds: {northeast: {lat: 44.04739199999999, lng: -78.7974061}, southwest: {lat: 43.8493218, lng: -78.959296}}, location: {lat: 43.8975974, lng: -78.8635999},
     location_type: APPROXIMATE, viewport: {northeast: {lat: 44.04739199999999, lng: -78.7974061}, southwest: {lat: 43.8493218, lng: -78.959296}}},
     place_id: ChIJM3XTzCEd1YkRv_xE-PLvjN0, types: [locality, political]}], status: OK} */

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['status'] == 'OK') {
        final location = data['results'][0]['geometry']['location'];
        final latitude = location['lat'];
        final longitude = location['lng'];
        return [latitude,longitude];
      }
    }
  return [];
}