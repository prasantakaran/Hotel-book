// ignore_for_file: deprecated_member_use

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hotel_book/model/hotel_model.dart';
import 'package:provider/provider.dart';
import '../providers/hotel_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  String selectedFilter = "Popular";

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => Provider.of<HotelProvider>(context, listen: false).fetchHotels(),
    );
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final provider = Provider.of<HotelProvider>(context, listen: false);
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      provider.fetchHotels(loadMore: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HotelProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Find Your Perfect Stay 🏨",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.teal,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          _searchSection(provider),
          //_filterChips(),
          Expanded(child: _hotelList(provider)),
        ],
      ),
    );
  }

  Widget _searchSection(HotelProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
      child: TextField(
        controller: _searchController,
        onChanged: provider.filterHotels,
        decoration: InputDecoration(
          hintText: "Search city, hotel name...",
          prefixIcon: const Icon(Icons.search, color: Colors.teal),
          filled: true,
          fillColor: Colors.grey.shade200,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _filterChips() {
    final filters = ["Popular", "Top Rated", "Budget", "Luxury"];

    return SizedBox(
      height: 40,
      child: ListView.builder(
        padding: const EdgeInsets.only(left: 14),
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final isSelected = selectedFilter == filters[index];

          return GestureDetector(
            onTap: () => setState(() => selectedFilter = filters[index]),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              margin: const EdgeInsets.only(right: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? Colors.teal.shade600 : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Text(
                filters[index],
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _hotelList(HotelProvider provider) {
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.green),
      );
    }

    // ✅ this will now ONLY show after loading completes
    if (!provider.isLoading && provider.filteredHotels.isEmpty) {
      return const Center(
        child: Text(
          "No hotels found",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      itemCount:
          provider.filteredHotels.length + (provider.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == provider.filteredHotels.length) {
          return const Padding(
            padding: EdgeInsets.all(10),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final hotel = provider.filteredHotels[index];
        return _hotelCard(hotel);
      },
    );
  }

  Widget _hotelCard(Hotel hotel) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              blurRadius: 15,
              spreadRadius: 1.5,
              offset: const Offset(0, 6),
              color: Colors.black.withOpacity(.08),
            ),
          ],
        ),
        child: Column(
          children: [
            _hotelImage(hotel),
            Padding(
              padding: const EdgeInsets.all(14),
              child: _hotelDetails(hotel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hotelImage(Hotel hotel) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          child: Hero(
            tag: hotel.imageUrl,
            child: Image.network(
              hotel.imageUrl.isNotEmpty ? hotel.imageUrl : '',
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,

              // ✅ Loading placeholder
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  height: 200,
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                );
              },

              // ✅ Error placeholder
              // ✅ Error placeholder - FIXED layout
              errorBuilder: (context, error, stackTrace) {
                return SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: Container(
                    color: Colors.grey.shade300,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.broken_image,
                      size: 45,
                      color: Colors.grey,
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        _ratingBadge(hotel),
      ],
    );
  }

  Widget _ratingBadge(Hotel hotel) {
    return Positioned(
      top: 14,
      right: 14,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(.45),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.star, size: 16, color: Colors.amber),
            Text(
              " ${hotel.rating.toStringAsFixed(1)} (${hotel.totalRatings})",
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hotelDetails(Hotel hotel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hotel.name.isNotEmpty ? hotel.name : "Unnamed Property",
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),

        Row(
          children: [
            const Icon(Icons.location_on, size: 18, color: Colors.teal),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                hotel.city.isNotEmpty ? hotel.city : "Location not available",
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        Row(
          children: [
            Text(
              "${hotel.price ?? 'N/A'}",
              style: TextStyle(
                color: Colors.teal.shade700,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            if (hotel.markedPrice != null &&
                hotel.markedPrice.toString().isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                "₹${hotel.markedPrice}",
                style: TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: Colors.grey.shade500,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),

        const SizedBox(height: 10),

        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            if (hotel.freeWifi) _amenityChip(Icons.wifi, "Free WiFi"),
            if (hotel.freeCancellation)
              _amenityChip(Icons.cancel_outlined, "Free Cancel"),
            if (hotel.coupleFriendly)
              _amenityChip(Icons.favorite, "Couple-Friendly"),
            if (hotel.payAtHotel) _amenityChip(Icons.payments, "Pay @ Hotel"),
          ],
        ),
      ],
    );
  }

  Widget _amenityChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.teal.withOpacity(.15),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.teal.shade700),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.teal.shade700),
          ),
        ],
      ),
    );
  }
}
