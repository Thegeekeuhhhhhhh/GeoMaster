/// The continents of the countries_data table, where [key] is stored.
enum Continent {
  africa('africa'),
  antarctica('antarctica'),
  asia('asia'),
  europe('europe'),
  northAmerica('north_america'),
  oceania('oceania'),
  southAmerica('south_america');

  final String key;

  const Continent(this.key);
}
