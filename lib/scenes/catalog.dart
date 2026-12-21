import 'dart:ui';

import 'city_scene.dart';
import 'landmarks.dart';
import 'pixel_art.dart';

/// The capitals the globe can show, in menu order.
abstract final class Catalog {
  static const scenes = <CityScene>[
    CityScene(
      id: 'paris',
      city: 'Paris',
      country: 'France',
      skyTop: Color(0xFF0B1C2C),
      skyBottom: Color(0xFF2A3F5C),
      landmark: Landmarks.eiffelTower,
      moonX: 0.8,
      skylineSeed: 4,
      skylineHeight: 0.2,
    ),
    // Test: Paris drawn from pixel-art strips, to compare with the vector
    // version above.
    CityScene(
      id: 'paris-pixel',
      city: 'Paris (pixel)',
      country: 'France',
      // Matches the top of the sky strip, so its clouds blend in.
      skyTop: Color(0xFF070C2A),
      skyBottom: Color(0xFF03154A),
      landmark: Landmarks.eiffelTower,
      pixelArt: PixelArt(
        [
          PixelLayer(
            'assets/scenes/paris_pixel/sky.png',
            pixelWidth: 1051,
            pixelHeight: 224,
            // Low enough that the strip's flat bottom edge hides behind the
            // solid part of the far skyline.
            bottom: -0.19,
            depth: 0.1,
          ),
          PixelLayer(
            'assets/scenes/paris_pixel/far.png',
            pixelWidth: 1031,
            pixelHeight: 182,
            bottom: -0.16,
            depth: 0.25,
          ),
          PixelLayer(
            'assets/scenes/paris_pixel/landmark.png',
            pixelWidth: 1039,
            pixelHeight: 270,
            bottom: -0.1,
            depth: 0.45,
          ),
          PixelLayer(
            'assets/scenes/paris_pixel/buildings.png',
            pixelWidth: 1050,
            pixelHeight: 185,
            bottom: -0.03,
            depth: 0.7,
          ),
        ],
        [
          PixelLayer(
            'assets/scenes/paris_pixel/foreground.png',
            pixelWidth: 1049,
            pixelHeight: 155,
            bottom: 0.1,
            depth: 1,
          ),
        ],
      ),
    ),
    CityScene(
      id: 'london',
      city: 'London',
      country: 'United Kingdom',
      skyTop: Color(0xFF0E1A28),
      skyBottom: Color(0xFF2E3B4E),
      landmark: Landmarks.bigBen,
      landmarkX: 0.66,
      moonX: 0.22,
      skylineSeed: 8,
    ),
    CityScene(
      id: 'rome',
      city: 'Rome',
      country: 'Italy',
      skyTop: Color(0xFF0D1B2E),
      skyBottom: Color(0xFF3A3F5C),
      landmark: Landmarks.colosseum,
      moonX: 0.75,
      skylineSeed: 15,
      skylineHeight: 0.16,
    ),
    CityScene(
      id: 'tokyo',
      city: 'Tokyo',
      country: 'Japan',
      skyTop: Color(0xFF0A1830),
      skyBottom: Color(0xFF2B3E63),
      landmark: Landmarks.tokyoTower,
      landmarkX: 0.68,
      moonX: 0.82,
      skylineSeed: 21,
      skylineHeight: 0.26,
      backdrop: Landmarks.mountFuji,
    ),
    CityScene(
      id: 'washington',
      city: 'Washington, D.C.',
      country: 'United States',
      skyTop: Color(0xFF0B1A2B),
      skyBottom: Color(0xFF283E57),
      landmark: Landmarks.capitol,
      landmarkX: 0.56,
      moonX: 0.84,
      skylineSeed: 30,
      skylineHeight: 0.15,
    ),
    CityScene(
      id: 'moscow',
      city: 'Moscow',
      country: 'Russia',
      skyTop: Color(0xFF0C1726),
      skyBottom: Color(0xFF33394F),
      landmark: Landmarks.stBasils,
      moonX: 0.2,
      skylineSeed: 42,
    ),
    CityScene(
      id: 'berlin',
      city: 'Berlin',
      country: 'Germany',
      skyTop: Color(0xFF0B1A2A),
      skyBottom: Color(0xFF2C3C52),
      landmark: Landmarks.brandenburgGate,
      landmarkX: 0.44,
      moonX: 0.18,
      skylineSeed: 55,
    ),
    CityScene(
      id: 'brasilia',
      city: 'Brasília',
      country: 'Brazil',
      skyTop: Color(0xFF0B1C30),
      skyBottom: Color(0xFF2D4566),
      landmark: Landmarks.congresso,
      moonX: 0.8,
      skylineSeed: 61,
      skylineHeight: 0.12,
    ),
    CityScene(
      id: 'madrid',
      city: 'Madrid',
      country: 'Spain',
      skyTop: Color(0xFF0C1A2C),
      skyBottom: Color(0xFF34405A),
      landmark: Landmarks.puertaDeAlcala,
      landmarkX: 0.56,
      moonX: 0.8,
      skylineSeed: 70,
      skylineHeight: 0.18,
    ),
    CityScene(
      id: 'beijing',
      city: 'Beijing',
      country: 'China',
      skyTop: Color(0xFF0B1829),
      skyBottom: Color(0xFF2E3D58),
      landmark: Landmarks.templeOfHeaven,
      moonX: 0.2,
      skylineSeed: 77,
      skylineHeight: 0.2,
    ),
    CityScene(
      id: 'ottawa',
      city: 'Ottawa',
      country: 'Canada',
      skyTop: Color(0xFF0A1828),
      skyBottom: Color(0xFF263D57),
      landmark: Landmarks.peaceTower,
      moonX: 0.82,
      skylineSeed: 84,
      skylineHeight: 0.16,
    ),
    CityScene(
      id: 'buenos-aires',
      city: 'Buenos Aires',
      country: 'Argentina',
      skyTop: Color(0xFF0B1A2E),
      skyBottom: Color(0xFF2C4262),
      landmark: Landmarks.obelisco,
      moonX: 0.22,
      skylineSeed: 91,
      skylineHeight: 0.24,
    ),
  ];

  static CityScene byId(String? id) =>
      scenes.firstWhere((s) => s.id == id, orElse: () => scenes.first);
}
