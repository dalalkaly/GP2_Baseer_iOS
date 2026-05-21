import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:geolocator/geolocator.dart';

import 'bin_model.dart';
import 'app_frame.dart';
import 'routing/osrm_service.dart';

class DriverMapPage extends StatefulWidget {
  final List<Bin>? routeBins;
  final String? selectedArea;
  final bool showRouteLine;

  const DriverMapPage({
    super.key,
    this.routeBins,
    this.selectedArea,
    this.showRouteLine = false,
  });

  @override
  State<DriverMapPage> createState() =>
      _DriverMapPageState();
}

class _DriverMapPageState
    extends State<DriverMapPage>
    with TickerProviderStateMixin {
  final _osrm = OsrmService();

  List<LatLng>? _roadPolyline;

  String? _routeError;

  LatLng? _driverLocation;

  late AnimationController
      _pulseController;

  @override
  void initState() {
    super.initState();

    _pulseController =
        AnimationController(
      vsync: this,
      duration:
          const Duration(seconds: 1),
    )..repeat(reverse: true);

    _initializeMap();
  }

  @override
  void dispose() {
    _pulseController.dispose();

    super.dispose();
  }

  Future<void> _initializeMap() async {
    await _loadDriverLocation();

    if (widget.showRouteLine) {
      await _buildRoadPolylineIfNeeded();
    }
  }

  @override
  void didUpdateWidget(
    covariant DriverMapPage oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.routeBins !=
            widget.routeBins ||
        oldWidget.showRouteLine !=
            widget.showRouteLine) {
      _initializeMap();
    }
  }

  Future<void> _loadDriverLocation() async {
    try {
      bool serviceEnabled =
          await Geolocator
              .isLocationServiceEnabled();

      if (!serviceEnabled) {
        return;
      }

      LocationPermission permission =
          await Geolocator
              .checkPermission();

      if (permission ==
          LocationPermission.denied) {
        permission =
            await Geolocator
                .requestPermission();
      }

      if (permission ==
          LocationPermission
              .deniedForever) {
        return;
      }

      final pos =
          await Geolocator
              .getCurrentPosition();

      if (!mounted) return;

      setState(() {
        _driverLocation = LatLng(
          pos.latitude,
          pos.longitude,
        );
      });
    } catch (e) {
      print(
        'LOCATION ERROR: $e',
      );
    }
  }

  Future<void>
      _buildRoadPolylineIfNeeded() async {
    final bins = widget.routeBins;

    if (!widget.showRouteLine ||
        bins == null ||
        bins.isEmpty ||
        _driverLocation == null) {
      return;
    }

    try {
      final stops = <LatLng>[
        _driverLocation!,
      ];

      stops.addAll(
        bins.map(
          (b) => LatLng(
            b.latitude,
            b.longitude,
          ),
        ),
      );

      final poly =
          await _osrm.routeForStops(
        stops,
      );

      if (!mounted) return;

      setState(() {
        _roadPolyline = poly;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _routeError =
            'Road routing failed: $e';
      });
    }
  }

  void _showBinDetails(
    BuildContext context,
    Bin bin,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          'Bin Details: ${bin.id}',
        ),
        content: Text(
          'Fill Level: ${bin.fillLevel}%\n'
          'Area: ${bin.areaId}\n'
          'Fire Detected: ${bin.fireDetected}\n'
          'Latitude: ${bin.latitude}\n'
          'Longitude: ${bin.longitude}',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(context)
                    .pop(),
            child:
                const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppFrame(
      currentIndex:
          widget.routeBins != null
              ? 2
              : 3,
      child:
          StreamBuilder<DatabaseEvent>(
        stream: FirebaseDatabase
            .instance
            .ref('Baseer/bins')
            .onValue,
        builder: (
          context,
          snapshot,
        ) {
          if (!snapshot.hasData ||
              snapshot
                      .data!
                      .snapshot
                      .value ==
                  null) {
            return const Center(
              child: Text(
                'No bins found.',
              ),
            );
          }

          final rawData = snapshot
              .data!
              .snapshot
              .value;

          final Map<dynamic, dynamic>
              data = {};

          if (rawData is Map) {
            data.addAll(rawData);
          } else if (rawData is List) {
            for (
              int i = 0;
              i < rawData.length;
              i++
            ) {
              final item = rawData[i];

              if (item != null) {
                data[i.toString()] =
                    item;
              }
            }
          }

          final List<Bin> allBins =
              [];

          data.forEach((key, value) {
            if (value is Map) {
              allBins.add(
                Bin.fromRTDB(
                  Map.from(value),
                  key.toString(),
                ),
              );
            }
          });

          final binsToShow =
              widget.routeBins ??
                  allBins;

          final first =
              binsToShow.first;

          final List<Marker>
              markers = [];

          if (_driverLocation !=
              null) {
            markers.add(
              Marker(
                width: 70,
                height: 70,
                point:
                    _driverLocation!,
                child: const Icon(
                  Icons
                      .local_shipping,
                  color: Colors.blue,
                  size: 42,
                ),
              ),
            );
          }

          for (
            int i = 0;
            i < binsToShow.length;
            i++
          ) {
            final bin =
                binsToShow[i];

            markers.add(
              Marker(
                width: 70,
                height: 70,
                point: LatLng(
                  bin.latitude,
                  bin.longitude,
                ),
                child:
                    GestureDetector(
                  onTap: () =>
                      _showBinDetails(
                    context,
                    bin,
                  ),
                  child: Stack(
                    alignment:
                        Alignment
                            .center,
                    children: [
                      if (bin
                          .fireDetected)
                        AnimatedBuilder(
                          animation:
                              _pulseController,
                          builder:
                              (
                                context,
                                child,
                              ) {
                            return Container(
                              width:
                                  50 +
                                      (_pulseController.value *
                                          20),
                              height:
                                  50 +
                                      (_pulseController.value *
                                          20),
                              decoration:
                                  BoxDecoration(
                                shape:
                                    BoxShape.circle,
                                color: Colors
                                    .deepOrangeAccent
                                    .withOpacity(
                                  0.25 -
                                      (_pulseController.value *
                                          0.15),
                                ),
                              ),
                            );
                          },
                        ),

                      Icon(
                        Icons.delete,
                        color: bin
                            .statusColor,
                        size: 38,
                      ),

                      if (bin
                          .fireDetected)
                        const Positioned(
                          top: 16,
                          left: 16,
                          child: Stack(
                            alignment:
                                Alignment
                                    .center,
                            children: [
                              Icon(
                                Icons
                                    .local_fire_department,
                                color:
                                    Colors.black,
                                size: 22,
                              ),
                              Icon(
                                Icons
                                    .local_fire_department,
                                color: Colors
                                    .deepOrangeAccent,
                                size: 16,
                              ),
                            ],
                          ),
                        ),

                      if (widget
                              .routeBins !=
                          null)
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child:
                              Container(
                            padding:
                                const EdgeInsets
                                    .all(
                              4,
                            ),
                            decoration:
                                BoxDecoration(
                              color: Colors
                                  .black
                                  .withOpacity(
                                0.75,
                              ),
                              borderRadius:
                                  BorderRadius.circular(
                                12,
                              ),
                            ),
                            child: Text(
                              '${i + 1}',
                              style:
                                  const TextStyle(
                                color: Colors
                                    .white,
                                fontSize:
                                    10,
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          }

          return Column(
            children: [
              if (widget.routeBins !=
                  null)
                Container(
                  width:
                      double.infinity,
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  color: Colors
                      .grey.shade100,
                  child: Text(
                    widget.showRouteLine
                        ? 'Active Route: ${widget.selectedArea ?? ''} (${binsToShow.length} stops)'
                        : 'Route Stops: ${widget.selectedArea ?? ''} (${binsToShow.length} stops)',
                    style:
                        const TextStyle(
                      fontWeight:
                          FontWeight
                              .bold,
                    ),
                  ),
                ),

              if (widget.routeBins !=
                      null &&
                  !widget.showRouteLine)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Align(
                    alignment:
                        Alignment
                            .centerRight,
                    child:
                        ElevatedButton(
                      onPressed: () {
                        Navigator
                            .pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) =>
                                    DriverMapPage(
                              routeBins:
                                  widget
                                      .routeBins,
                              selectedArea:
                                  widget
                                      .selectedArea,
                              showRouteLine:
                                  true,
                            ),
                          ),
                        );
                      },
                      child:
                          const Text(
                        'Start Route',
                      ),
                    ),
                  ),
                ),

              if (_routeError !=
                  null)
                Container(
                  width:
                      double.infinity,
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  color:
                      Colors.red.shade50,
                  child: Text(
                    _routeError!,
                    style: TextStyle(
                      color: Colors
                          .red.shade800,
                    ),
                  ),
                ),

              Expanded(
                child: FlutterMap(
                  options:
                      MapOptions(
                    initialCenter:
                        _driverLocation ??
                            LatLng(
                              first
                                  .latitude,
                              first
                                  .longitude,
                            ),
                    initialZoom:
                        13,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName:
                          'baseer.app',
                    ),

                    if (_roadPolyline !=
                        null)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points:
                                _roadPolyline!,
                            strokeWidth:
                                4,
                          ),
                        ],
                      ),

                    MarkerLayer(
                      markers:
                          markers,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}