/// Bar lengths for the status bars, as fractions from 0.0 to 1.0.
///
/// The biggest count gets 1.0. Every other count is `count / biggest`.
/// - A zero or a negative count gives 0.0 (the server number is not
///   trusted, so a bad value never draws a bar).
/// - When the biggest count is 0 (or the list is empty), every fraction is
///   0.0. There is no division by 0.
///
/// The painter turns a fraction into pixels, because only it knows the width.
List<double> statusBarFractions(List<int> counts) {
  var biggest = 0;
  for (final count in counts) {
    if (count > biggest) {
      biggest = count;
    }
  }
  if (biggest == 0) {
    return List<double>.filled(counts.length, 0);
  }
  return <double>[
    for (final count in counts)
      if (count <= 0) 0 else count / biggest,
  ];
}
