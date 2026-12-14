/// The steps of the add / edit ad wizard, in order.
enum AdFormStep {
  category,
  details,
  price,
  images,
  shipping,
  location;

  bool get isFirst => this == values.first;
  bool get isLast => this == values.last;

  AdFormStep get next => isLast ? this : values[index + 1];
  AdFormStep get previous => isFirst ? this : values[index - 1];
}

/// Why the form (or one of its steps) can't go further yet.
enum AdFormError {
  categoryRequired,
  subCategoryRequired,
  nameRequired,
  descRequired,
  priceRequired,
  imagesRequired,
  cityRequired,
  centerRequired,
}
