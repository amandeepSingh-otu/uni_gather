//this function deal with calling geocode api to get the latitude and longitude of the any entered address, we gonna use this for event location

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:math';
import 'package:geolocator/geolocator.dart';


Position? _cachedPosition;

Future<Position> getCachedPosition() async {
  if (_cachedPosition != null) {
    return _cachedPosition!;
  }
  _cachedPosition = await Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.high,
  );
  return _cachedPosition!;
}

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

//Chatgpt, Write a function to given dimension of bounding box for given lat, lan and radius
//bounding box basically make it easier to get some events, we can measure distance between them later

Future<Map<String, double>> calculateBoundingBox(
  double radiusInKm,
) async {
  Position? currentPosition = await getCachedPosition();
  double? latitude= currentPosition?.latitude;
  double? longitude= currentPosition?.longitude;
  const double earthRadius = 6371.0;
  // Convert latitude and longitude from degrees to radians
  double lat = latitude! * (pi / 180);
  double lon = longitude! * (pi / 180);

  // Radius of the bounding box in radians
  double radiusInRadians = radiusInKm / earthRadius;

  // Calculate min and max latitudes
  double minLat = lat - radiusInRadians;
  double maxLat = lat + radiusInRadians;

  // Calculate min and max longitudes
  double minLon = lon - asin(sin(radiusInRadians) / cos(lat));
  double maxLon = lon + asin(sin(radiusInRadians) / cos(lat));

  // Convert the results back to degrees
  return {
    "minLat": minLat * (180 / pi),
    "maxLat": maxLat * (180 / pi),
    "minLon": minLon * (180 / pi),
    "maxLon": maxLon * (180 / pi),
  };
}

Future<void> requestLocationPermission() async {
  LocationPermission permission = await Geolocator.checkPermission();

  if (permission == LocationPermission.denied) {
    // Request permission if it's currently denied
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      // If still denied, throw an exception or handle appropriately
      throw Exception('Location permissions are denied');
    }
  }

  if (permission == LocationPermission.deniedForever) {
    // Permissions are permanently denied
    // You need to redirect the user to the app settings
    throw Exception(
        'Location permissions are permanently denied. Please enable them in settings.');
  }

  if (permission == LocationPermission.whileInUse ||
      permission == LocationPermission.always) {
    // Permissions are granted
    print('Location permissions granted.');
  }
}


