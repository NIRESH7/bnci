import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image/image.dart' as img;

class LocationIconService {
  static final LocationIconService _instance = LocationIconService._internal();

  factory LocationIconService() => _instance;

  LocationIconService._internal();

  BitmapDescriptor? _cachedIcon;

  final String _iconUrl =
      'https://cdn-icons-png.flaticon.com/128/14035/14035451.png';

  Future<BitmapDescriptor> getMarkerIcon() async {
    if (_cachedIcon != null) return _cachedIcon!;

    try {
      final response = await Dio().get<Uint8List>(
        _iconUrl,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.statusCode == 200 && response.data != null) {
        _cachedIcon = await _resizeMarker(
          data: response.data!,
          width: 50,
          height: 50,
        );
        return _cachedIcon!;
      } else {
        throw Exception("Failed to load icon: ${response.statusCode}");
      }
    } catch (e) {
      return BitmapDescriptor.defaultMarker;
    }
  }

  Future<BitmapDescriptor> _resizeMarker({
    required Uint8List data,
    required int width,
    required int height,
  }) async {
    final image = img.decodeImage(data);
    if (image == null) return BitmapDescriptor.defaultMarker;

    final resized = img.copyResize(image, width: width, height: height);
    final resizedData = Uint8List.fromList(img.encodePng(resized));
    return BitmapDescriptor.bytes(resizedData);
  }
}
