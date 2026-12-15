/// Route arguments of `Routes.allSubCategoriesView`: the main category whose
/// sub-sections are shown.
class AllSubCategoriesArgs {
  const AllSubCategoriesArgs({
    required this.mainCategoryId,
    required this.mainCategoryName,
    this.mainCategoryImage = '',
    this.mainCategoryIsAvailable = true,
  });

  final int mainCategoryId;
  final String mainCategoryName;
  final String mainCategoryImage;

  /// A locked category shows a placeholder instead of loading its sections.
  final bool mainCategoryIsAvailable;
}
