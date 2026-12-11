import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../theme/app_colors.dart';

/// Free OpenStreetMap preview used across the app. Tiles come directly from
/// OpenStreetMap, so no API key or billing account is required.
class FoundlyMap extends StatefulWidget {
  final double latitude;
  final double longitude;
  final double height;
  final int zoom;
  final double? radiusMeters;
  final IconData markerIcon;
  final bool interactive;
  final bool showMarker;
  final ValueChanged<LatLng>? onTap;
  final BorderRadius? borderRadius;

  const FoundlyMap({
    super.key,
    required this.latitude,
    required this.longitude,
    this.height = 150,
    this.zoom = 16,
    this.radiusMeters,
    this.markerIcon = Icons.location_on,
    this.interactive = false,
    this.showMarker = true,
    this.onTap,
    this.borderRadius,
  });

  @override
  State<FoundlyMap> createState() => _FoundlyMapState();
}

class _FoundlyMapState extends State<FoundlyMap> {
  final MapController _controller = MapController();

  @override
  void didUpdateWidget(FoundlyMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.latitude == widget.latitude &&
        oldWidget.longitude == widget.longitude) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller.move(
        LatLng(widget.latitude, widget.longitude),
        widget.zoom.toDouble(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final point = LatLng(widget.latitude, widget.longitude);

    return ClipRRect(
      borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: point,
            initialZoom: widget.zoom.toDouble(),
            interactionOptions: InteractionOptions(
              flags: widget.interactive
                  ? InteractiveFlag.all & ~InteractiveFlag.rotate
                  : InteractiveFlag.none,
            ),
            onTap: widget.onTap == null
                ? null
                : (_, tapped) => widget.onTap!(tapped),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.de/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.foundly',
              maxZoom: 18,
            ),
            if (widget.radiusMeters != null)
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: point,
                    radius: widget.radiusMeters!,
                    useRadiusInMeter: true,
                    color: FoundlyColors.electric.withValues(alpha: 0.16),
                    borderColor: FoundlyColors.electric.withValues(alpha: 0.5),
                    borderStrokeWidth: 1.5,
                  ),
                ],
              ),
            if (widget.showMarker)
              MarkerLayer(
                markers: [
                  Marker(
                    point: point,
                    width: 42,
                    height: 42,
                    alignment: Alignment.topCenter,
                    child: Icon(
                      widget.markerIcon,
                      size: 38,
                      color: FoundlyColors.danger,
                      shadows: const [
                        Shadow(color: Colors.white, blurRadius: 4),
                      ],
                    ),
                  ),
                ],
              ),
            const SimpleAttributionWidget(
              source: Text(
                'OpenStreetMap contributors',
                style: TextStyle(fontSize: 8, color: Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
