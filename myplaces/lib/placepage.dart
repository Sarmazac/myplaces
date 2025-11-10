import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PlacePage extends StatefulWidget {
  const PlacePage({super.key});

  @override
  State<PlacePage> createState() => _PlacePageState();
}

class _PlacePageState extends State<PlacePage> {
  List<dynamic> placeList = [];
  bool vis = false;
  String status = "Click the button to load places";

  Future<void> fetchPlaces() async {
    setState(() {
      vis = true;
    });

    try {
      final response = await http.get(Uri.parse(
          'https://slumberjer.com/teaching/a251/locations.php?state=&category=&name='));

      if (response.statusCode == 200) {
        setState(() {
          placeList = json.decode(response.body);
          vis = false;
        });
      } else {
        setState(() {
          vis = false;
          status = "Failed to load data (Server error: ${response.statusCode})";
        });
      }
    } catch (e) {
      setState(() {
        vis = false;
        status = "Error: Please check your Internet connection.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Interesting Places in Malaysia'),
        backgroundColor: Colors.lightBlueAccent,
      ),
      body: Container(
        color: Colors.blueGrey[50], 
        child: Center(
          child: vis
              ? CircularProgressIndicator()
              : placeList.isEmpty
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/tourmalaysia.png',
                          width: 300, 
                          height: 300, 
                        ),
                        SizedBox(height: 5),

                        Text(
                          status,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 30),

                        ElevatedButton(
                          onPressed: fetchPlaces,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                          ),
                          child: Text('Click Here',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        ),
                      ],
                    )

                    : ListView.builder(
                        itemCount: placeList.length,
                        itemBuilder: (context, index) {
                          final place = placeList[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 12),
                              elevation: 4,
                              child: ListTile(
                                leading: Image.network(
                                  place['image_url'],
                                  width: 70,
                                  height: 70,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>Icon(Icons.broken_image,color: Colors.red),
                                ),

                                title: Text(place['name']),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(place['state']),
                                    Text("Rating: ${place['rating']}"),
                                  ],
                                ),
                                onTap: () => showPlaceDetails(place as Map),
                              ),
                          );
                        },
                      ),
        ),
      ),
    );
  }
  void showPlaceDetails(Map place) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(place['name']),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.network(
                place['image_url'],
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>Icon(Icons.broken_image, color: Colors.red, size: 80),
              ),
              SizedBox(height: 10),

              Text(place['description'] ?? 'No description available.'),
              SizedBox(height: 10),

              Text("State: ${place['state']}"),
              Text("Contact: ${place['contact']}"),
              SizedBox(height: 5),

              Text(
                "Map: http://maps.google.com/maps?q=${place['latitude']},${place['longitude']}",
                style: TextStyle(color: Colors.blue),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("CLOSE"),
          ),
        ],
      ),
    );
  }
}
