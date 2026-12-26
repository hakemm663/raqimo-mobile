/// One place returned by address search (OpenStreetMap Nominatim).
class AddressResult {
  const AddressResult({required this.label, required this.lat, required this.lng});
  final String label;
  final double lat;
  final double lng;
}
