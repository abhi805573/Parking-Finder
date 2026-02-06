class ParkingSpot {
  final int? id;
  final String? name;
  final String? address;
  final dynamic totalSpots;
  final dynamic occupiedSpots;
  final String? imageUrl;
  final int? costPerHour;
  final dynamic owner;

  ParkingSpot({
    this.id,
    this.name,
    this.address,
    this.totalSpots,
    this.occupiedSpots,
    this.imageUrl,
    this.costPerHour,
    this.owner,
  });

  // Firestore se model banane ke liye
  factory ParkingSpot.fromMap(Map<String, dynamic> map, String docId) {
    return ParkingSpot(
      id: map['id'],
      name: map['name'],
      address: map['address'],
      totalSpots: map['totalSpots'],
      occupiedSpots: map['occupiedSpots'],
      imageUrl: map['imageUrl'],
      costPerHour: map['costPerHour'],
      owner: map['owner'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'totalSpots': totalSpots,
      'occupiedSpots': occupiedSpots,
      'imageUrl': imageUrl,
      'costPerHour': costPerHour,
      'owner': owner,
    };
  }
}
