import 'city_scene.dart';
import 'pixel_art.dart';
import 'scene_contours.dart';

/// The cities the globe can show, in menu order: twelve capitals, then Rio
/// de Janeiro. Each id names its folder in assets/scenes and appears in gift
/// links, so it must not change.
abstract final class Catalog {
  static final scenes = <CityScene>[
    _city('paris', 'Paris', 'France', SceneContours.paris),
    _city('london', 'London', 'United Kingdom', SceneContours.london),
    _city('rome', 'Rome', 'Italy', SceneContours.rome),
    _city('tokyo', 'Tokyo', 'Japan', SceneContours.tokyo),
    _city(
      'washington',
      'Washington, D.C.',
      'United States',
      SceneContours.washington,
    ),
    _city('moscow', 'Moscow', 'Russia', SceneContours.moscow),
    _city('berlin', 'Berlin', 'Germany', SceneContours.berlin),
    _city('brasilia', 'Brasília', 'Brazil', SceneContours.brasilia),
    _city('madrid', 'Madrid', 'Spain', SceneContours.madrid),
    _city('beijing', 'Beijing', 'China', SceneContours.beijing),
    _city('ottawa', 'Ottawa', 'Canada', SceneContours.ottawa),
    _city(
      'buenos-aires',
      'Buenos Aires',
      'Argentina',
      SceneContours.buenosAires,
    ),
    // Not a capital: an extra city, after the twelve.
    _city('rio', 'Rio de Janeiro', 'Brazil', SceneContours.rio),
  ];

  static CityScene _city(
    String id,
    String city,
    String country,
    SceneOutlines outlines,
  ) => CityScene(
    id: id,
    city: city,
    country: country,
    pixelArt: PixelArt.pack(id, outlines),
  );

  static CityScene byId(String? id) =>
      scenes.firstWhere((s) => s.id == id, orElse: () => scenes.first);
}
