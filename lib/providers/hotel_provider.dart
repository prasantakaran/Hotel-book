import 'package:flutter/material.dart';
import 'package:hotel_book/model/hotel_model.dart';
import '../services/hotel_service.dart';

class HotelProvider with ChangeNotifier {
  final HotelService _hotelService = HotelService();

  List<Hotel> hotels = [];
  List<Hotel> filteredHotels = [];

  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMoreData = true;

  int limit = 10;
  int offset = 0;
  String query = "";

  Future<void> fetchHotels({bool loadMore = false}) async {
    if (loadMore && (!hasMoreData || isLoadingMore)) return;

    if (loadMore) {
      isLoadingMore = true;
      notifyListeners();
    } else {
      isLoading = true;
      offset = 0;
      hotels.clear();
      hasMoreData = true;
      notifyListeners();
    }

    final data = await _hotelService.fetchHotels(limit: limit, offset: offset);

    if (data.isEmpty) {
      hasMoreData = false;
    } else {
      offset += limit;
      hotels.addAll(data.map((json) => Hotel.fromJson(json)).toList());
    }

    isLoading = false; // ✅ stop loading
    isLoadingMore = false; // ✅ stop loading more

    filterHotels(query, notify: false); // ✅ filter AFTER loading ends

    notifyListeners();
  }

  void filterHotels(String q, {bool notify = true}) {
    query = q.toLowerCase();
    filteredHotels = hotels.where((hotel) {
      return hotel.name.toLowerCase().contains(query) ||
          hotel.city.toLowerCase().contains(query);
    }).toList();

    if (notify) notifyListeners();
  }
}
