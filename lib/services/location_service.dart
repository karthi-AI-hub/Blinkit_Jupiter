
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../models/user_model.dart';

class LocationService {
  // Get current location
  static Future<Position> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;
    
    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }
    
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }
    
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }
  
  // Get address from coordinates
  static Future<String> getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );
      
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        return '${place.street}, ${place.subLocality}, ${place.locality}, ${place.postalCode}';
      }
      return 'Unknown location';
    } catch (e) {
      return 'Unable to get address';
    }
  }
  
  // Get coordinates from address
  static Future<Position?> getCoordinatesFromAddress(String address) async {
    try {
      List<Location> locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        Location location = locations[0];
        return Position(
          latitude: location.latitude,
          longitude: location.longitude,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        );
      }
      return null;
    } catch (e) {
      return null;
    }
  }
  
  // Calculate distance between two points
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }
  
  // Check if location is within delivery radius
  static bool isWithinDeliveryRadius(
    double userLat,
    double userLon,
    double storeLat,
    double storeLon,
    double radiusInMeters,
  ) {
    double distance = calculateDistance(userLat, userLon, storeLat, storeLon);
    return distance <= radiusInMeters;
  }
  
  // Get delivery time estimate
  static int getDeliveryTimeEstimate(double distanceInMeters) {
    // Base delivery time: 15 minutes
    // Additional time: 2 minutes per km
    int baseTime = 15;
    int additionalTime = ((distanceInMeters / 1000) * 2).round();
    return baseTime + additionalTime;
  }
  
  // Find nearest store
  static Address? findNearestStore(
    double userLat,
    double userLon,
    List<Address> stores,
  ) {
    if (stores.isEmpty) return null;
    
    Address? nearestStore;
    double minDistance = double.infinity;
    
    for (Address store in stores) {
      double distance = calculateDistance(
        userLat,
        userLon,
        store.latitude,
        store.longitude,
      );
      
      if (distance < minDistance) {
        minDistance = distance;
        nearestStore = store;
      }
    }
    
    return nearestStore;
  }
}
