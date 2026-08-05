// ============================================
// 🚫 UBICACIÓN DESACTIVADA TEMPORALMENTE
// ============================================
// TODO: Reactivar cuando se tenga API Key

class LocationService {
  Future<bool> requestPermission() async {
    return true;
  }

  Future<dynamic> getCurrentLocation() async {
    return null;
  }

  Future<String?> getAddressFromLatLng(double lat, double lng) async {
    return null;
  }

  double calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    return 0.0;
  }
}
