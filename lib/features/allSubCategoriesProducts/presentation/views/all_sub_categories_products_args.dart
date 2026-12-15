/// Route arguments of `Routes.allSubCategoriesProductsView`: the
/// sub-category whose products are listed.
class AllSubCategoriesProductsArgs {
  const AllSubCategoriesProductsArgs({
    required this.subCategoryId,
    required this.subCategoryName,
  });

  final int subCategoryId;
  final String subCategoryName;
}
