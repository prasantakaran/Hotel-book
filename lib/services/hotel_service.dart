import 'dart:convert';
import 'package:http/http.dart' as http;

class HotelService {
  static const endpoint = 'https://api.mytravaly.com/public/v1/';
  static const authtoken = '71523fdd8d26f585315b4233e39d9263';
  static const visitortoken = '7a1f-1c7c-d871-aaf9-5ada-a1a0-abac-ccae';

  Future<List> fetchHotels({required int limit, required int offset}) async {
    final response = await http.post(
      Uri.parse(endpoint),
      headers: {
        'authtoken': authtoken,
        'visitortoken': visitortoken,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "action": "popularStay",
        "popularStay": {
          "limit": limit,
          "offset": offset,
          "entityType": "Any",
          "filter": {
            "searchType": "byCity",
            "searchTypeInfo": {
              "country": "India",
              "state": "Jharkhand",
              "city": "Jamshedpur",
            },
          },
          "currency": "INR",
        },
      }),
    );

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      if (jsonData['status'] == true) {
        return jsonData['data'];
      }
    }
    return [];
  }
}
