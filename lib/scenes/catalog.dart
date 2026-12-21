import 'dart:ui';

import 'city_scene.dart';
import 'landmarks.dart';
import 'paris_contours.dart';
import 'rio_contours.dart';
import 'pixel_art.dart';

/// The cities the globe can show, in menu order: twelve capitals and Rio de
/// Janeiro.
abstract final class Catalog {
  static const scenes = <CityScene>[
    // Paris in layered pixel art. The layers share a 1440x3200 canvas. The
    // picture's middle (between the landmarks and the city) stays put on a
    // tilt; what is behind it slides one way and what is in front the
    // other. Each depth of snow lands on the outline of one layer.
    CityScene(
      id: 'paris',
      city: 'Paris',
      country: 'France',
      skyTop: Color(0xFF00022E),
      skyBottom: Color(0xFF00022E),
      landmark: Landmarks.eiffelTower,
      // The river fills the bottom of the picture; snow settles on the
      // snowy bank along the bottom edge instead.
      snowLine: 0.95,
      pixelArt: PixelArt(
        [
          PixelLayer('assets/scenes/paris/01_sky.png', depth: -0.8),
          PixelLayer('assets/scenes/paris/02_clouds.png', depth: -0.6),
          PixelLayer(
            'assets/scenes/paris/03_landmarks.png',
            depth: -0.25,
            surface: PixelSurface(ParisContours.landmarks, snowLayer: 0),
          ),
          PixelLayer(
            'assets/scenes/paris/04_city_water.png',
            depth: 0.2,
            surface: PixelSurface(ParisContours.cityWater, snowLayer: 1),
          ),
          PixelLayer(
            'assets/scenes/paris/05_foreground.png',
            depth: 1,
            surface: PixelSurface(ParisContours.foreground, snowLayer: 2),
          ),
        ],
        canvasWidth: 1440,
        canvasHeight: 3200,
      ),
    ),
    // Rio de Janeiro in layered pixel art, on the same canvas and depths
    // as Paris. It is not a capital, but it is the city the pack was made
    // for alongside Paris.
    CityScene(
      id: 'rio',
      city: 'Rio de Janeiro',
      country: 'Brazil',
      skyTop: Color(0xFF030933),
      skyBottom: Color(0xFF001255),
      // Snow settles on the promenade along the bottom edge.
      snowLine: 0.95,
      pixelArt: PixelArt(
        [
          PixelLayer('assets/scenes/rio/01_sky.png', depth: -0.8),
          PixelLayer('assets/scenes/rio/02_clouds.png', depth: -0.6),
          PixelLayer(
            'assets/scenes/rio/03_landmarks.png',
            depth: -0.25,
            surface: PixelSurface(RioContours.landmarks, snowLayer: 0),
          ),
          PixelLayer(
            'assets/scenes/rio/04_city_water.png',
            depth: 0.2,
            surface: PixelSurface(RioContours.cityWater, snowLayer: 1),
          ),
          PixelLayer(
            'assets/scenes/rio/05_foreground.png',
            depth: 1,
            surface: PixelSurface(RioContours.foreground, snowLayer: 2),
          ),
        ],
        canvasWidth: 1440,
        canvasHeight: 3200,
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
