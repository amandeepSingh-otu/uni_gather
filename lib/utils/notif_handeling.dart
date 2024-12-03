
/*

Vedant trivdei  (it's not working properly as of now)
This class handles sending Firebase Cloud Messaging (FCM) notifications to a device using Firebase Admin SDK.

- It initializes the service account credentials required for accessing Firebase.
- Loads the credentials from a local JSON file.
- Sends notifications to devices using the FCM HTTP v1 API.
- JWT authentication is used to securely communicate with Firebase using the private key from the service account.
- The FCM API request includes both Android and iOS notification payloads.

 Citation: Some inspiration is taken from class code, used chatgpt for debugging some sepcific parts.
 */

import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

class NotificationHandler {
  late String _projectId;
  late String _privateKey;
  late String _clientEmail;

  NotificationHandler() {
    _initialize();
  }

  Future<void> _initialize() async {
    // Load the service account key JSON file
    String jsonString = await rootBundle.loadString('assets/unigatherer-firebase-adminsdk-tb3f5-d194f5b1c2.json');
    Map<String, dynamic> serviceAccount = jsonDecode(jsonString);

    // Extract necessary fields
    _projectId = serviceAccount['project_id'];
    _privateKey = serviceAccount['private_key'];
    _clientEmail = serviceAccount['client_email'];
  }

  Future<void> sendNotification({
    required String title,
    required String body,
    required String deviceToken,
  }) async {

    String accessToken = await _generateAccessToken();
    String url = 'https://fcm.googleapis.com/v1/projects/$_projectId/messages:send';

    Map<String, dynamic> messagePayload = {
      "message": {
        "token": deviceToken,
        "notification": {
          "title": title,
          "body": body,
        },
        "android": {
          "priority": "high",
        },
        "apns": {
          "headers": {
            "apns-priority": "10",
          },
          "payload": {
            "aps": {
              "alert": {
                "title": title,
                "body": body,
              },
              "sound": "default",
            },
          },
        },
      },
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode(messagePayload),
      );

      if (response.statusCode == 200) {
        print('Notification sent successfully!');
      } else {
        print('Failed to send notification: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      print('Error sending notification: $e');
    }
  }

  Future<String> _generateAccessToken() async {
    final header = {
      "alg": "RS256",
      "typ": "JWT",
    };

    final claimSet = {
      "iss": _clientEmail,
      "scope": "https://www.googleapis.com/auth/firebase.messaging",
      "aud": "https://oauth2.googleapis.com/token",
      "exp": (DateTime.now().millisecondsSinceEpoch / 1000).round() + 3600,
      "iat": (DateTime.now().millisecondsSinceEpoch / 1000).round(),
    };

    String base64Header = base64UrlEncode(utf8.encode(jsonEncode(header)));
    String base64ClaimSet = base64UrlEncode(utf8.encode(jsonEncode(claimSet)));
    String unsignedToken = "$base64Header.$base64ClaimSet";

    var rsaKey = _privateKey.replaceAll(r'\n', '\n'); // Ensure proper formatting of private key
    final sign = await _signJwt(unsignedToken, rsaKey);

    return "$unsignedToken.$sign";
  }

  Future<String> _signJwt(String unsignedToken, String privateKey) async {
    // Use a library like `cryptography` to sign the JWT with RS256
    throw UnimplementedError("JWT signing logic needed here.");
  }
}
