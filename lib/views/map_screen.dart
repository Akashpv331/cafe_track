import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../controllers/favorites_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  LatLng? currentLocation;

  final List<Map<String, dynamic>> coffeeShops = [
    {
      'name': 'Café Coffee Day',
      'lat': 11.75224793029092,
      'lng': 75.54585228025988,
    },
    {'name': 'Brewberrys', 'lat': 11.759190338080085, 'lng': 75.57729687851756},
    {
      'name': 'Costa Coffee',
      'lat': 11.822527726530499,
      'lng': 75.55159142996575,
    },
  ];

  @override
  void initState() {
    super.initState();
    getCurrentLocation();
  }

  Future<void> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enable location services')),
      );
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission denied')),
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location permission permanently denied')),
      );
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      currentLocation = LatLng(position.latitude, position.longitude);
    });
  }

  void _showBottomSheet(BuildContext context, Map<String, dynamic> shop) {
    final favController = Provider.of<FavoritesController>(
      context,
      listen: false,
    );
    bool isFav = favController.isFavorite(shop['name']);

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                shop['name'],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
                label: Text(
                  isFav ? "Remove from Favorites" : "Add to Favorites",
                ),
                onPressed: () {
                  if (isFav) {
                    favController.removeFavorite(shop['name']);
                  } else {
                    favController.addFavorite(
                      shop['name'],
                      shop['lat'],
                      shop['lng'],
                    );
                  }
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final favController = Provider.of<FavoritesController>(context);

    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text("Kannur Coffee Shops")),
        actions: [
          IconButton(
            icon: Icon(Icons.favorite),
            onPressed: () {
              Navigator.pushNamed(context, '/favorites');
            },
          ),
        ],
      ),
      body: FlutterMap(
        options: MapOptions(
          center:
              currentLocation ?? LatLng(11.759190338080085, 75.57729687851756),
          zoom: 15.0,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          ),
          MarkerLayer(
            markers: [
              ...coffeeShops.map((shop) {
                bool isFav = favController.isFavorite(shop['name']);
                return Marker(
                  width: 120.0,
                  height: 120.0,
                  point: LatLng(shop['lat'], shop['lng']),
                  child: GestureDetector(
                    onTap: () => _showBottomSheet(context, shop),
                    child: Icon(
                      isFav ? Icons.coffee : Icons.coffee,
                      color: isFav ? Colors.red : Colors.brown,
                      size: 35,
                    ),
                  ),
                );
              }).toList(),

              if (currentLocation != null)
                Marker(
                  width: 80,
                  height: 80,
                  point: currentLocation!,
                  child: const Icon(
                    Icons.person_pin_circle,
                    color: Colors.blue,
                    size: 35,
                  ),
                ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: getCurrentLocation,
        child: Icon(Icons.my_location),
      ),
    );
  }
}
