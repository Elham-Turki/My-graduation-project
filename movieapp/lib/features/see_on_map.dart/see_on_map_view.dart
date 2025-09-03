import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For loading assets
import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart'; // Supabase package for database interaction

class SeeOnMapView extends StatefulWidget {
  const SeeOnMapView({super.key, required this.movie_id});

  final int movie_id;

  @override
  _SeeOnMapViewState createState() => _SeeOnMapViewState();
}

class _SeeOnMapViewState extends State<SeeOnMapView> {
  List<String> cities = [];
  List<String> filteredCities = [];
  List<Map<String, dynamic>> filteredCinemas = [];
  List<dynamic> filterd = [];
  String? selectedCity;

  @override
  void initState() {
    super.initState();
    loadCities(); // Load cities from local assets when the widget is initialized
    fetchCinemas(); // Fetch cinemas initially
  }

  // Load cities from the assets file
  Future<void> loadCities() async {
    try {
      final String response = await rootBundle.loadString('assets/cities.json');
      final Map<String, dynamic> data = json.decode(response);

      // If the 'cities' key exists, update the cities list
      if (data.containsKey('cities')) {
        setState(() {
          cities = List<String>.from(data['cities']);
          filteredCities = List.from(cities); // Initially show all cities
        });
      } else {
        print('The "cities" key is missing in the JSON.');
      }
    } catch (e) {
      print('Error loading cities from assets: $e');
    }
  }

  // Fetch cinemas from the Supabase database
  Future<void> fetchCinemas() async {
    try {
      final response = await Supabase.instance.client.from('cinemas').select();

      List<Map<String, dynamic>> cinemas =
          List<Map<String, dynamic>>.from(response);

      // Filter cinemas by matching movie_id
      List<Map<String, dynamic>> filtered = cinemas.where((cinema) {
        return cinema['movie'] == widget.movie_id;
      }).toList();

      setState(() {
        filteredCinemas = filtered;
      });
    } catch (e) {
      print('Error fetching cinemas from Supabase: $e');
    }
  }

  // Handle city selection and update the selected city
  void _selectCity(String? city) {
    setState(() {
      selectedCity = city;
    });
    _filterCinemasByCity();
  }

  // Function to filter cinemas by selected city
  void _filterCinemasByCity() {
    setState(() {
      filterd = filteredCinemas.where((cinema) {
        if (selectedCity == null || selectedCity!.isEmpty) {
          return true; // Show all cinemas if no city is selected
        }
        return (cinema['cinema_address'] as String)
            .toLowerCase()
            .contains(selectedCity!.toLowerCase());
      }).toList();
    });
  }

  // Function to format and display showtimes
  String _formatShowtimes(dynamic showtimes) {
    List<String> formattedShowtimes = [];
    showtimes.forEach((day, times) {
      String timeList = times.join(', ');
      formattedShowtimes.add('$day: $timeList');
    });
    return formattedShowtimes.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Available Cinemas',
          style: TextStyle(fontSize: 16),
        ),
        backgroundColor: Colors.black,
      ),
      body: Container(
        color: Colors.black,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Button to select city
            DropdownButton<String>(
              hint: Text(
                selectedCity ?? 'Select a City',
                style: const TextStyle(color: Colors.white),
              ),
              items: cities.map((city) {
                return DropdownMenuItem<String>(
                  value: city,
                  child:
                      Text(city, style: const TextStyle(color: Colors.white)),
                );
              }).toList(),
              onChanged: _selectCity,
              dropdownColor: Colors.grey[800],
            ),
            const SizedBox(height: 20),

            // Display filtered cinemas
            Expanded(
              child: ListView.builder(
                itemCount:
                    filterd.isEmpty ? filteredCinemas.length : filterd.length,
                itemBuilder: (context, index) {
                  final cinema =
                      filterd.isEmpty ? filteredCinemas[index] : filterd[index];
                  // final showtimes =
                  //     cinema['show_times'] as Map<String, dynamic>;

                  // final screenId = cinema['screen_id'] ?? 'N/A';
                  // final status = cinema['status'] ?? 'Unknown';
                  // final isSpecialShowing =
                  //     cinema['is_special_showing'] ?? false;
                  // final totalCapacity = cinema['total_capacity'] ?? 'Unknown';
                  final contactInfo =
                      cinema['contact_number'] ?? 'Not Available';

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 8.0, horizontal: 5.0),
                    child: Card(
                      elevation: 8.0, // Adds shadow for a more elevated look
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(16.0), // Rounded corners
                      ),
                      color: Colors.black.withOpacity(
                          0.8), // Dark background for professionalism
                      child: Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Cinema Address with icon
                            Icon(
                              Icons.location_on,
                              color: Colors.white70,
                              size: 24.0,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cinema['cinema_name'],
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17,
                                    ),
                                  ),
                                  // Cinema Address
                                  Text(
                                    cinema['cinema_address'] ??
                                        'Unknown Address',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14.0,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow
                                        .ellipsis, // Prevents text overflow
                                  ),
                                  const SizedBox(height: 8),

                                  // // Showtimes
                                  // Text(
                                  //   _formatShowtimes(showtimes),
                                  //   style: const TextStyle(
                                  //     color: Colors.white70,
                                  //     fontSize: 14.0,
                                  //     fontWeight: FontWeight.w500,
                                  //   ),
                                  // ),
                                  const SizedBox(height: 8),

                                  // // Screen and Status info
                                  // Row(
                                  //   mainAxisAlignment:
                                  //       MainAxisAlignment.spaceBetween,
                                  //   children: [
                                  //     Text(
                                  //       'Screen: $screenId',
                                  //       style: const TextStyle(
                                  //         color: Colors.white70,
                                  //         fontSize: 14.0,
                                  //       ),
                                  //     ),
                                  //     Text(
                                  //       'Status: $status',
                                  //       style: TextStyle(
                                  //         color: status == 'Available'
                                  //             ? Colors.green
                                  //             : Colors.red,
                                  //         fontSize: 14.0,
                                  //         fontWeight: FontWeight.bold,
                                  //       ),
                                  //     ),
                                  //   ],
                                  // ),
                                  // const SizedBox(height: 8),

                                  // // Special Showing label (if applicable)

                                  const SizedBox(height: 8),

                                  // // Capacity and Contact info
                                  // Row(
                                  //   mainAxisAlignment:
                                  //       MainAxisAlignment.spaceBetween,
                                  //   children: [
                                  //     Text(
                                  //       'Capacity: $totalCapacity',
                                  //       style: const TextStyle(
                                  //         color: Colors.white70,
                                  //         fontSize: 14.0,
                                  //       ),
                                  //     ),
                                  //   ],
                                  // ),
                                  Text(
                                    'Contact: $contactInfo',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
