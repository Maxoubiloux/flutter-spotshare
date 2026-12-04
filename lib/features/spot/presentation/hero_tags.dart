/// Hero tag of a spot's first photo.
///
/// Two Heroes with the same tag on one screen make Flutter throw. The same
/// spot can appear in several places of the navigation stack (feed, map,
/// profile grid, favorites), so the tag includes the [source] screen:
/// `feed`, `map`, `grid` or `fav`. The detail page receives the source to
/// build the matching tag.
String spotHeroTag(String source, String spotId) =>
    '$source-spot-$spotId-photo-0';
