import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Orangze'**
  String get appTitle;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get tabItems;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @spacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Spaces'**
  String get spacesTitle;

  /// No description provided for @noSpaces.
  ///
  /// In en, this message translates to:
  /// **'No spaces yet'**
  String get noSpaces;

  /// No description provided for @noSpacesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to create your first space'**
  String get noSpacesHint;

  /// No description provided for @addSpace.
  ///
  /// In en, this message translates to:
  /// **'Add Space'**
  String get addSpace;

  /// No description provided for @editSpace.
  ///
  /// In en, this message translates to:
  /// **'Edit Space'**
  String get editSpace;

  /// No description provided for @deleteSpace.
  ///
  /// In en, this message translates to:
  /// **'Delete Space'**
  String get deleteSpace;

  /// No description provided for @deleteSpaceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this space and all its locations and items?'**
  String get deleteSpaceConfirm;

  /// No description provided for @spaceName.
  ///
  /// In en, this message translates to:
  /// **'Space Name'**
  String get spaceName;

  /// No description provided for @spaceNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Home, Office'**
  String get spaceNameHint;

  /// No description provided for @locations.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get locations;

  /// No description provided for @noLocations.
  ///
  /// In en, this message translates to:
  /// **'No locations yet'**
  String get noLocations;

  /// No description provided for @addLocation.
  ///
  /// In en, this message translates to:
  /// **'Add Location'**
  String get addLocation;

  /// No description provided for @editLocation.
  ///
  /// In en, this message translates to:
  /// **'Edit Location'**
  String get editLocation;

  /// No description provided for @deleteLocation.
  ///
  /// In en, this message translates to:
  /// **'Delete Location'**
  String get deleteLocation;

  /// No description provided for @deleteLocationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this location and all its sub-locations and items?'**
  String get deleteLocationConfirm;

  /// No description provided for @locationName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get locationName;

  /// No description provided for @locationNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Bedroom, Cabinet'**
  String get locationNameHint;

  /// No description provided for @parentLocation.
  ///
  /// In en, this message translates to:
  /// **'Parent Location'**
  String get parentLocation;

  /// No description provided for @noParent.
  ///
  /// In en, this message translates to:
  /// **'None (root)'**
  String get noParent;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @noItems.
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get noItems;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get addItem;

  /// No description provided for @editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Item'**
  String get editItem;

  /// No description provided for @deleteItem.
  ///
  /// In en, this message translates to:
  /// **'Delete Item'**
  String get deleteItem;

  /// No description provided for @deleteItemConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this item?'**
  String get deleteItemConfirm;

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get itemName;

  /// No description provided for @itemNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Screwdriver, T-shirt'**
  String get itemNameHint;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'Additional notes...'**
  String get noteHint;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @expiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get expiryDate;

  /// No description provided for @setExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Set Expiry Date'**
  String get setExpiryDate;

  /// No description provided for @isFrequent.
  ///
  /// In en, this message translates to:
  /// **'Frequently Used'**
  String get isFrequent;

  /// No description provided for @moveItem.
  ///
  /// In en, this message translates to:
  /// **'Move Item'**
  String get moveItem;

  /// No description provided for @moveToLocation.
  ///
  /// In en, this message translates to:
  /// **'Move to Location'**
  String get moveToLocation;

  /// No description provided for @selectLocation.
  ///
  /// In en, this message translates to:
  /// **'Select Location'**
  String get selectLocation;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search items, locations...'**
  String get searchHint;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @filterByTag.
  ///
  /// In en, this message translates to:
  /// **'By Tag'**
  String get filterByTag;

  /// No description provided for @filterBySpace.
  ///
  /// In en, this message translates to:
  /// **'By Space'**
  String get filterBySpace;

  /// No description provided for @filterByExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry Status'**
  String get filterByExpiry;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @expiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring Soon'**
  String get expiringSoon;

  /// No description provided for @allItems.
  ///
  /// In en, this message translates to:
  /// **'All Items'**
  String get allItems;

  /// No description provided for @itemDetail.
  ///
  /// In en, this message translates to:
  /// **'Item Detail'**
  String get itemDetail;

  /// No description provided for @locationPath.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationPath;

  /// No description provided for @belongsToSuites.
  ///
  /// In en, this message translates to:
  /// **'Belongs to Suites'**
  String get belongsToSuites;

  /// No description provided for @noSuites.
  ///
  /// In en, this message translates to:
  /// **'Not in any suite'**
  String get noSuites;

  /// No description provided for @tagsManagement.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tagsManagement;

  /// No description provided for @addTag.
  ///
  /// In en, this message translates to:
  /// **'Add Tag'**
  String get addTag;

  /// No description provided for @editTag.
  ///
  /// In en, this message translates to:
  /// **'Edit Tag'**
  String get editTag;

  /// No description provided for @deleteTag.
  ///
  /// In en, this message translates to:
  /// **'Delete Tag'**
  String get deleteTag;

  /// No description provided for @deleteTagConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this tag? It will be removed from all items.'**
  String get deleteTagConfirm;

  /// No description provided for @tagName.
  ///
  /// In en, this message translates to:
  /// **'Tag Name'**
  String get tagName;

  /// No description provided for @tagNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Electronics, Clothing'**
  String get tagNameHint;

  /// No description provided for @tagColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get tagColor;

  /// No description provided for @suites.
  ///
  /// In en, this message translates to:
  /// **'Suites'**
  String get suites;

  /// No description provided for @noSuitesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to create a suite'**
  String get noSuitesHint;

  /// No description provided for @addSuite.
  ///
  /// In en, this message translates to:
  /// **'Create Suite'**
  String get addSuite;

  /// No description provided for @editSuite.
  ///
  /// In en, this message translates to:
  /// **'Edit Suite'**
  String get editSuite;

  /// No description provided for @deleteSuite.
  ///
  /// In en, this message translates to:
  /// **'Delete Suite'**
  String get deleteSuite;

  /// No description provided for @deleteSuiteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this suite? Items will not be deleted.'**
  String get deleteSuiteConfirm;

  /// No description provided for @suiteName.
  ///
  /// In en, this message translates to:
  /// **'Suite Name'**
  String get suiteName;

  /// No description provided for @suiteNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Tea Set, Suit Set'**
  String get suiteNameHint;

  /// No description provided for @suiteMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get suiteMembers;

  /// No description provided for @addMembers.
  ///
  /// In en, this message translates to:
  /// **'Add Members'**
  String get addMembers;

  /// No description provided for @coverItem.
  ///
  /// In en, this message translates to:
  /// **'Cover Item'**
  String get coverItem;

  /// No description provided for @missingItems.
  ///
  /// In en, this message translates to:
  /// **'Missing Items'**
  String get missingItems;

  /// No description provided for @allPresent.
  ///
  /// In en, this message translates to:
  /// **'All items present'**
  String get allPresent;

  /// No description provided for @missingAt.
  ///
  /// In en, this message translates to:
  /// **'Missing at'**
  String get missingAt;

  /// No description provided for @moveSuite.
  ///
  /// In en, this message translates to:
  /// **'Move All to...'**
  String get moveSuite;

  /// No description provided for @moveSuiteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Move all suite members to this location?'**
  String get moveSuiteConfirm;

  /// No description provided for @moveSuiteSuccess.
  ///
  /// In en, this message translates to:
  /// **'All members moved successfully'**
  String get moveSuiteSuccess;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @noReminders.
  ///
  /// In en, this message translates to:
  /// **'No reminders'**
  String get noReminders;

  /// No description provided for @addReminder.
  ///
  /// In en, this message translates to:
  /// **'Add Reminder'**
  String get addReminder;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get reminderTitle;

  /// No description provided for @reminderNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get reminderNote;

  /// No description provided for @remindAt.
  ///
  /// In en, this message translates to:
  /// **'Remind At'**
  String get remindAt;

  /// No description provided for @customReminder.
  ///
  /// In en, this message translates to:
  /// **'Custom Reminder'**
  String get customReminder;

  /// No description provided for @itemReminder.
  ///
  /// In en, this message translates to:
  /// **'Item Expiry Reminder'**
  String get itemReminder;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @markCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark Completed'**
  String get markCompleted;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backup;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get exportData;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import Data'**
  String get importData;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Export successful'**
  String get exportSuccess;

  /// No description provided for @importSuccess.
  ///
  /// In en, this message translates to:
  /// **'Import successful'**
  String get importSuccess;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed'**
  String get exportFailed;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed'**
  String get importFailed;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @move.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get move;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResults;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 items} =1{1 item} other{{count} items}}'**
  String itemsCount(int count);

  /// No description provided for @totalItems.
  ///
  /// In en, this message translates to:
  /// **'Total Items'**
  String get totalItems;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove Photo'**
  String get removePhoto;

  /// No description provided for @selectIcon.
  ///
  /// In en, this message translates to:
  /// **'Select Icon'**
  String get selectIcon;

  /// No description provided for @selectColor.
  ///
  /// In en, this message translates to:
  /// **'Select Color'**
  String get selectColor;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @sortByName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortByName;

  /// No description provided for @sortByDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get sortByDate;

  /// No description provided for @sortByQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get sortByQuantity;

  /// No description provided for @recentlyUsed.
  ///
  /// In en, this message translates to:
  /// **'Recently Used'**
  String get recentlyUsed;

  /// No description provided for @lastUsedLocation.
  ///
  /// In en, this message translates to:
  /// **'Last Used Location'**
  String get lastUsedLocation;

  /// No description provided for @noLastUsed.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noLastUsed;

  /// No description provided for @batchMove.
  ///
  /// In en, this message translates to:
  /// **'Batch Move'**
  String get batchMove;

  /// No description provided for @selectItems.
  ///
  /// In en, this message translates to:
  /// **'Select Items'**
  String get selectItems;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'zh': return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
