class Hotel {
  final String name;
  final String imageUrl;
  final String city;
  final dynamic price;
  final dynamic markedPrice;
  final double rating;
  final int totalRatings;
  final bool freeWifi;
  final bool freeCancellation;
  final bool coupleFriendly;
  final bool payAtHotel;
  final int star;

  Hotel({
    required this.name,
    required this.imageUrl,
    required this.city,
    required this.price,
    required this.markedPrice,
    required this.rating,
    required this.totalRatings,
    required this.freeWifi,
    required this.freeCancellation,
    required this.coupleFriendly,
    required this.payAtHotel,
    required this.star,
  });

  factory Hotel.fromJson(Map<String, dynamic> json) {
    final amenities = json["propertyPoliciesAndAmmenities"]?["data"] ?? {};
    final review = json["googleReview"]?["data"] ?? {};
    final address = json['propertyAddress']?['street'];

    return Hotel(
      name: json['propertyName'] ?? "Unnamed",
      imageUrl: json['propertyImage'] ?? "",
      city: address ?? "",
      price: json['staticPrice']?['displayAmount'] ?? "N/A",
      markedPrice: json['markedPrice']?['displayAmount'] ?? "N/A",
      rating: (review['overallRating'] ?? 0).toDouble(),
      totalRatings: review['totalUserRating'] ?? 0,
      freeWifi: amenities['freeWifi'] ?? false,
      freeCancellation: amenities['freeCancellation'] ?? false,
      coupleFriendly: amenities['coupleFriendly'] ?? false,
      payAtHotel: amenities['payAtHotel'] ?? false,
      star: json['propertyStar'] ?? 0,
    );
  }
}
