import 'dart:ui';

import 'city_scene.dart';
import 'landmarks.dart';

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
  ];

  static CityScene byId(String? id) =>
      scenes.firstWhere((s) => s.id == id, orElse: () => scenes.first);
}
