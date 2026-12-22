import 'package:matumizi/src/features/category/domain/default_categories.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/category/domain/category.dart';

/// The starting categories in every supported language, by language code.
final Map<String, List<Category>> _defaults = {
  for (final locale in AppLocalizations.supportedLocales)
    locale.languageCode: defaultCategories(lookupAppLocalizations(locale)),
};

extension CategoryDisplayTitle on Category {
  /// The name to show. A starting category the user never renamed is stored
  /// with the name it got in the language of the day it was created; it is
  /// shown in the current language instead. Display only: rewriting the
  /// stored name would make two phones in different languages rename it
  /// back and forth through the sync.
  String displayTitle(AppLocalizations l10n) {
    for (final defaults in _defaults.values) {
      for (var i = 0; i < defaults.length; i++) {
        final d = defaults[i];
        if (d.title == title &&
            d.iconName == iconName &&
            d.categoryType == categoryType) {
          return _defaults[l10n.localeName.split('_').first]?[i].title ?? title;
        }
      }
    }
    return title;
  }

  /// Every name this category goes by, for search: what is stored, plus
  /// the starting category's name in each language ("Courses" finds
  /// "Groceries").
  String searchableTitle() {
    for (final defaults in _defaults.values) {
      for (var i = 0; i < defaults.length; i++) {
        final d = defaults[i];
        if (d.title == title &&
            d.iconName == iconName &&
            d.categoryType == categoryType) {
          return [for (final list in _defaults.values) list[i].title].join(' ');
        }
      }
    }
    return title;
  }
}
