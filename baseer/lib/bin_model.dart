import 'package:flutter/material.dart';

class Bin {
  final String id;
  final String name;
  final String areaId;
  final int capacity;
  final int fillLevel;
  final double latitude;
  final double longitude;
  final String assignedDriverId;

  final bool isOverflowing;
  final bool isAssigned;

  final bool fireDetected;

  final String lastEmptied;
  final String status;
  final String sensorId;
  final String lastUpdate;

  Bin({
    required this.id,
    required this.name,
    required this.areaId,
    required this.fillLevel,
    required this.latitude,
    required this.longitude,
    required this.assignedDriverId,
    required this.capacity,
    required this.isOverflowing,
    required this.isAssigned,
    required this.fireDetected,
    required this.lastEmptied,
    required this.status,
    required this.sensorId,
    required this.lastUpdate,
  });

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }

    return 0;
  }

  static double _parseDouble(
    dynamic value,
  ) {
    if (value is double) return value;

    if (value is int) {
      return value.toDouble();
    }

    if (value is String) {
      return double.tryParse(value) ??
          0.0;
    }

    return 0.0;
  }

  static bool _parseBool(
    dynamic value,
  ) {
    if (value is bool) return value;

    return false;
  }

  factory Bin.fromRTDB(
    Map data,
    String key,
  ) {
    final lat = _parseDouble(
      data['LocationLatitude'],
    );

    final lng = _parseDouble(
      data['LocationLongitude'],
    );

    return Bin(
      id: key,
      name:
          data['Name']?.toString() ??
              'N/A',
      areaId:
          data['AreaId']
                  ?.toString() ??
              'Unknown Area',
      fillLevel:
          _parseInt(
        data['FillLevel'],
      ),
      latitude: lat,
      longitude: lng,
      assignedDriverId:
          data['AssignedDriverId']
                  ?.toString() ??
              'N/A',
      capacity:
          _parseInt(
        data['Capacity'],
      ),
      isOverflowing:
          _parseBool(
        data['IsOverflowing'],
      ),
      isAssigned:
          _parseBool(
        data['IsAssigned'],
      ),
      fireDetected:
          _parseBool(
        data['FireDetected'],
      ),
      lastEmptied:
          data['LastEmptied']
                  ?.toString() ??
              'N/A',
      sensorId:
          data['SensorId']
                  ?.toString() ??
              'N/A',
      lastUpdate:
          data['LastUpdate']
                  ?.toString() ??
              'N/A',
      status:
          data['Status']
                  ?.toString() ??
              'N/A',
    );
  }

  String get statusText {
    if (fillLevel >= 100) {
      return 'FULL';
    }

    if (fillLevel >= 50) {
      return 'HALF';
    }

    return 'EMPTY';
  }

  Color get statusColor {
    if (fireDetected) {
      return Colors.red.shade900;
    }

    if (fillLevel >= 100) {
      return Colors.red.shade700;
    }

    if (fillLevel >= 50) {
      return Colors.orange.shade700;
    }

    return Colors.green.shade700;
  }
}