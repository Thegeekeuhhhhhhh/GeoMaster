/// How the player answers, or what they play with.
enum GameMode {
  choose,
  type,
  map,

  // Mystery Country: different countries, or the same one for everyone.
  random,
  daily,

  // The decks of the flashcards. Their progress is kept under these names.
  flagCards,
  capitalCards,
  mapCards,
}
