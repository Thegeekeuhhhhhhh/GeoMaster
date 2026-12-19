import 'package:geo_master/models/country.dart';
import 'package:geo_master/services/quiz_choices.dart';

/// The land borders between [countries].
class BorderRoutes {
  final Map<Country, List<Country>> _neighbours;

  BorderRoutes(List<Country> countries)
    : _neighbours = {
        for (final a in countries)
          a: [
            for (final b in countries)
              if (areNeighbours(a, b)) b,
          ],
      };

  /// The shortest route from [start] to each country that can be reached, with
  /// both ends.
  Map<Country, List<Country>> from(Country start) {
    final routes = {
      start: [start],
    };
    final queue = [start];
    for (var i = 0; i < queue.length; i++) {
      for (final next in _neighbours[queue[i]]!) {
        if (routes.containsKey(next)) continue;
        routes[next] = [...routes[queue[i]]!, next];
        queue.add(next);
      }
    }
    return routes;
  }
}
