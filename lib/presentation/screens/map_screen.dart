import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/maps_config.dart';
import '../../domain/entities/member_location.dart';
import '../widgets/error_banner.dart';
import '../widgets/member_marker.dart';

/// The community map: three members, one marker each, an info window on tap.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  /// Three members across different cities, as the brief asks.
  static const List<MemberLocation> _members = <MemberLocation>[
    MemberLocation(
      id: 'member-cairo',
      name: 'Mariam Adel',
      city: 'Cairo',
      latitude: 30.0444,
      longitude: 31.2357,
    ),
    MemberLocation(
      id: 'member-alexandria',
      name: 'Youssef Hany',
      city: 'Alexandria',
      latitude: 31.2001,
      longitude: 29.9187,
    ),
    MemberLocation(
      id: 'member-dubai',
      name: 'Salma Nabil',
      city: 'Dubai',
      latitude: 25.2048,
      longitude: 55.2708,
    ),
  ];

  MemberLocation? _selected;

  Set<Marker> get _markers => _members
      .map(
        (MemberLocation member) => Marker(
          markerId: MarkerId(member.id),
          position: LatLng(member.latitude, member.longitude),
          infoWindow: InfoWindow(title: member.name, snippet: member.city),
          onTap: () => setState(() => _selected = member),
        ),
      )
      .toSet();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Community Map')),
      body: Stack(
        children: <Widget>[
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(28.5, 31.2),
              zoom: 5.2,
            ),
            markers: _markers,
            myLocationButtonEnabled: false,
            mapToolbarEnabled: false,
            onTap: (_) => setState(() => _selected = null),
          ),
          if (!kMapsApiKeyConfigured)
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: ErrorBanner(message: kMapsKeyNotice),
            ),
          if (_selected != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 18,
              child: MemberMarker(member: _selected!),
            ),
        ],
      ),
    );
  }
}
