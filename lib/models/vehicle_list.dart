class VehicleData {
  final dynamic id;
  final String? title;
  final String? url;
  final String? thumbnail;
  final String? owner;
  final String? vehicleNumber;

  VehicleData({
    this.id,
    this.title,
    this.url,
    this.thumbnail,
    this.owner,
    this.vehicleNumber,
  });

  factory VehicleData.fromMap(Map<String, dynamic> map, String docId) {
    return VehicleData(
      id: docId,
      title: map['title'],
      url: map['url'],
      thumbnail: map['thumbnail'],
      owner: map['owner'],
      vehicleNumber: map['vehicleNumber'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'url': url,
      'thumbnail': thumbnail,
      'owner': owner,
      'vehicleNumber': vehicleNumber,
    };
  }
}
