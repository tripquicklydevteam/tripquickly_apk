import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/packages/data/package_categories.dart';
import 'package:tripquickly/features/packages/widgets/package_list.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';

/// The packages of one [theme] or [category]. All of them are in the
/// `ListingsScreen`.
class PackageListScreen extends StatelessWidget {
  const PackageListScreen({super.key, this.theme, this.category})
    : assert(theme != null || category != null);

  final PackageTheme? theme;
  final PackageCategory? category;

  @override
  Widget build(BuildContext context) => AppPage(
    title: theme != null
        ? '${theme!.label} Tours'
        : '${category!.name} Packages',
    children: [PackageList(theme: theme, category: category)],
  );
}
