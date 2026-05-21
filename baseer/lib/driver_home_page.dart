import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import 'bin_model.dart';
import 'app_frame.dart';
import 'user_session.dart';

class BinDashboardScreen extends StatefulWidget {
  const BinDashboardScreen({super.key});

  @override
  State<BinDashboardScreen> createState() =>
      _BinDashboardScreenState();
}

class _BinDashboardScreenState
    extends State<BinDashboardScreen> {
  int _prioritySorter(Bin a, Bin b) {
    if (a.fireDetected !=
        b.fireDetected) {
      return b.fireDetected ? 1 : -1;
    }

    return b.fillLevel.compareTo(
      a.fillLevel,
    );
  }

  @override
  Widget build(BuildContext context) {
    final DatabaseReference binsRef =
        FirebaseDatabase.instance.ref(
      'Baseer/bins',
    );

    final assignedArea =
        UserSession.assignedArea;

    return AppFrame(
      currentIndex: 1,
      child: StreamBuilder<DatabaseEvent>(
        stream: binsRef.onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading data: ${snapshot.error}',
              ),
            );
          }

          final rawData =
              snapshot.data?.snapshot.value;

          final Map<dynamic, dynamic>
              data = {};

          if (rawData is Map) {
            data.addAll(rawData);
          } else if (rawData is List) {
            for (int i = 0;
                i < rawData.length;
                i++) {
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

          List<Bin> displayBins =
              allBins
                  .where(
                    (bin) =>
                        bin.areaId ==
                        assignedArea,
                  )
                  .toList();

          displayBins.sort(
            _prioritySorter,
          );

          return Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Container(
                color: Colors.grey.shade100,
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Text(
                      'Assigned Area: $assignedArea',
                      style:
                          const TextStyle(
                        fontSize: 16,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                    const SizedBox(
                        height: 4),
                    Text(
                      '${displayBins.length} bins',
                      style: TextStyle(
                        color: Colors
                            .grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child:
                    displayBins.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment:
                                  MainAxisAlignment
                                      .center,
                              children: const [
                                Icon(
                                  Icons
                                      .location_off,
                                  size: 40,
                                  color:
                                      Colors.grey,
                                ),
                                SizedBox(
                                    height:
                                        10),
                                Text(
                                  'No bins found in your assigned area.',
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal:
                                  8.0,
                            ),
                            itemCount:
                                displayBins
                                    .length,
                            itemBuilder:
                                (
                                  context,
                                  index,
                                ) {
                              return BinListItem(
                                bin:
                                    displayBins[
                                        index],
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class BinListItem extends StatelessWidget {
  final Bin bin;

  const BinListItem({
    super.key,
    required this.bin,
  });

  void _showBinDetails(
    BuildContext context,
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
    return Card(
      margin:
          const EdgeInsets.symmetric(
        vertical: 8.0,
        horizontal: 4.0,
      ),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(
          10.0,
        ),
        side: BorderSide(
          color: bin.statusColor
              .withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Padding(
        padding:
            const EdgeInsets.all(
          12.0,
        ),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Stack(
              alignment:
                  Alignment.center,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.only(
                    top: 4.0,
                  ),
                  child: Icon(
                    bin.isOverflowing
                        ? Icons
                            .delete_forever
                        : Icons
                            .delete_outline,
                    color:
                        bin.statusColor,
                    size: 32,
                  ),
                ),

                if (bin.fireDetected)
                  const Positioned(
                    top: 16,
                    left: 16,
                    child: Stack(
                      alignment:
                          Alignment.center,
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
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  Row(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  bin.id,
                                  style:
                                      const TextStyle(
                                    fontWeight:
                                        FontWeight
                                            .bold,
                                    fontSize:
                                        18,
                                    color:
                                        Color(
                                      0xFF008080,
                                    ),
                                  ),
                                ),

                                if (bin
                                    .fireDetected)
                                  const Padding(
                                    padding:
                                        EdgeInsets.only(
                                      left:
                                          6,
                                    ),
                                    child:
                                        Stack(
                                      alignment:
                                          Alignment.center,
                                      children: [
                                        Icon(
                                          Icons
                                              .local_fire_department,
                                          color:
                                              Colors.black,
                                          size:
                                              24,
                                        ),
                                        Icon(
                                          Icons
                                              .local_fire_department,
                                          color: Colors
                                              .deepOrangeAccent,
                                          size:
                                              18,
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(
                                height: 4),
                            Text(
                              'Area: ${bin.areaId}',
                              style:
                                  TextStyle(
                                fontSize:
                                    14,
                                color: Colors
                                    .grey
                                    .shade600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal:
                              8.0,
                          vertical:
                              4.0,
                        ),
                        decoration:
                            BoxDecoration(
                          color: bin
                              .statusColor
                              .withOpacity(
                                  0.1),
                          borderRadius:
                              BorderRadius.circular(
                                  6.0),
                          border:
                              Border.all(
                            color: bin
                                .statusColor,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          bin.statusText
                              .toUpperCase(),
                          style:
                              TextStyle(
                            color: bin
                                .statusColor,
                            fontWeight:
                                FontWeight
                                    .bold,
                            fontSize:
                                10,
                          ),
                        ),
                      ),

                      const SizedBox(
                          width: 4),

                      SizedBox(
                        width: 30,
                        height: 30,
                        child: IconButton(
                          padding:
                              EdgeInsets.zero,
                          icon:
                              const Icon(
                            Icons.more_vert,
                            color:
                                Colors.grey,
                          ),
                          onPressed: () =>
                              _showBinDetails(
                            context,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                      height: 12),

                  ClipRRect(
                    borderRadius:
                        BorderRadius
                            .circular(
                                5),
                    child:
                        LinearProgressIndicator(
                      value:
                          bin.fillLevel /
                              100,
                      backgroundColor:
                          Colors.grey
                              .shade200,
                      color: bin
                          .statusColor,
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}