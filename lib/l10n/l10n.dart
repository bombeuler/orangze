import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('zh'),
  ];

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'appTitle': 'Orangze',
      'tabHome': 'Home',
      'tabItems': 'Items',
      'tabProfile': 'Profile',
      'spacesTitle': 'Spaces',
      'noSpaces': 'No spaces yet',
      'noSpacesHint': 'Tap + to create your first space',
      'addSpace': 'Add Space',
      'editSpace': 'Edit Space',
      'deleteSpace': 'Delete Space',
      'deleteSpaceConfirm': 'Items will be preserved. Delete this space?',
      'cannotDeleteDefaultSpace': 'Cannot delete the default space',
      'defaultSpaceName': 'Default Space',
      'uncategorized': 'Uncategorized',
      'spaceName': 'Space Name',
      'spaceNameHint': 'e.g. Home, Office',
      'locations': 'Locations',
      'noLocations': 'No locations yet',
      'addLocation': 'Add Location',
      'editLocation': 'Edit Location',
      'deleteLocation': 'Delete Location',
      'deleteLocationConfirm': 'Delete this location and all its contents?',
      'locationName': 'Name',
      'locationNameHint': 'e.g. Bedroom, Cabinet',
      'parentLocation': 'Parent Location',
      'noParent': 'None (root)',
      'photo': 'Photo',
      'takePhoto': 'Take Photo',
      'chooseFromGallery': 'Choose from Gallery',
      'items': 'Items',
      'noItems': 'No items yet',
      'addItem': 'Add Item',
      'editItem': 'Edit Item',
      'deleteItem': 'Delete Item',
      'deleteItemConfirm': 'Delete this item?',
      'itemName': 'Name',
      'itemNameHint': 'e.g. Screwdriver, T-shirt',
      'quantity': 'Quantity',
      'note': 'Note',
      'noteHint': 'Additional notes...',
      'tags': 'Tags',
      'expiryDate': 'Expiry Date',
      'setExpiryDate': 'Set Expiry Date',
      'isFrequent': 'Frequently Used',
      'moveItem': 'Move Item',
      'moveToLocation': 'Move to Location',
      'selectLocation': 'Select Location',
      'search': 'Search',
      'searchHint': 'Search items, locations...',
      'filter': 'Filter',
      'filterByTag': 'By Tag',
      'filterBySpace': 'By Space',
      'filterByExpiry': 'Expiry Status',
      'expired': 'Expired',
      'expiringSoon': 'Expiring Soon',
      'allItems': 'All Items',
      'itemDetail': 'Item Detail',
      'locationPath': 'Location',
      'belongsToSuites': 'Belongs to Suites',
      'noSuites': 'Not in any suite',
      'tagsManagement': 'Tags',
      'addTag': 'Add Tag',
      'editTag': 'Edit Tag',
      'deleteTag': 'Delete Tag',
      'deleteTagConfirm': 'Delete this tag?',
      'tagName': 'Tag Name',
      'tagNameHint': 'e.g. Electronics, Clothing',
      'tagColor': 'Color',
      'suites': 'Suites',
      'noSuitesHint': 'Tap + to create a suite',
      'addSuite': 'Create Suite',
      'editSuite': 'Edit Suite',
      'deleteSuite': 'Delete Suite',
      'deleteSuiteConfirm': 'Delete this suite?',
      'suiteName': 'Suite Name',
      'suiteNameHint': 'e.g. Tea Set, Suit Set',
      'suiteMembers': 'Members',
      'addMembers': 'Add Members',
      'coverItem': 'Cover Item',
      'missingItems': 'Missing Items',
      'allPresent': 'All items present',
      'missingAt': 'Missing at',
      'moveSuite': 'Move All to...',
      'moveSuiteConfirm': 'Move all suite members?',
      'moveSuiteSuccess': 'All members moved',
      'reminders': 'Reminders',
      'noReminders': 'No reminders',
      'addReminder': 'Add Reminder',
      'reminderTitle': 'Title',
      'reminderNote': 'Note',
      'remindAt': 'Remind At',
      'customReminder': 'Custom Reminder',
      'itemReminder': 'Item Expiry Reminder',
      'completed': 'Completed',
      'markCompleted': 'Mark Completed',
      'backup': 'Backup & Restore',
      'exportData': 'Export Data',
      'importData': 'Import Data',
      'exportSuccess': 'Export successful',
      'importSuccess': 'Import successful',
      'exportFailed': 'Export failed',
      'importFailed': 'Import failed',
      'settings': 'Settings',
      'theme': 'Theme',
      'themeSystem': 'Follow System',
      'themeLight': 'Light',
      'themeDark': 'Dark',
      'language': 'Language',
      'about': 'About',
      'version': 'Version',
      'cancel': 'Cancel',
      'save': 'Save',
      'delete': 'Delete',
      'move': 'Move',
      'confirm': 'Confirm',
      'done': 'Done',
      'noResults': 'No results found',
      'totalItems': 'Total Items',
      'removePhoto': 'Remove Photo',
      'selectIcon': 'Select Icon',
      'selectColor': 'Select Color',
      'close': 'Close',
      'back': 'Back',
      'sortBy': 'Sort by',
      'sortByName': 'Name',
      'sortByDate': 'Date',
      'sortByQuantity': 'Quantity',
      'recentlyUsed': 'Recently Used',
      'lastUsedLocation': 'Last Used Location',
      'noLastUsed': 'None',
      'batchMove': 'Batch Move',
      'selectItems': 'Select Items',
      'itemsCount': '{count} items',
      'selectedCount': '{count} selected',
      'identities': 'Identities',
      'identitiesHint': 'e.g. Me, Dad, Mom (comma separated)',
    },
    'zh': {
      'appTitle': 'Orangze',
      'tabHome': '首页',
      'tabItems': '物品',
      'tabProfile': '我的',
      'spacesTitle': '空间',
      'noSpaces': '暂无空间',
      'noSpacesHint': '点击 + 创建第一个收纳空间',
      'addSpace': '添加空间',
      'editSpace': '编辑空间',
      'deleteSpace': '删除空间',
      'deleteSpaceConfirm': '物品不会被删除。确定删除此空间？',
      'cannotDeleteDefaultSpace': '无法删除默认空间',
      'defaultSpaceName': '默认空间',
      'uncategorized': '未归类',
      'spaceName': '空间名称',
      'spaceNameHint': '如：家、办公室',
      'locations': '收纳位置',
      'noLocations': '暂无位置',
      'addLocation': '添加位置',
      'editLocation': '编辑位置',
      'deleteLocation': '删除位置',
      'deleteLocationConfirm': '确定删除此位置及其所有内容？',
      'locationName': '名称',
      'locationNameHint': '如：卧室、柜子',
      'parentLocation': '父级位置',
      'noParent': '无（根位置）',
      'photo': '照片',
      'takePhoto': '拍照',
      'chooseFromGallery': '从相册选择',
      'items': '物品',
      'noItems': '暂无物品',
      'addItem': '添加物品',
      'editItem': '编辑物品',
      'deleteItem': '删除物品',
      'deleteItemConfirm': '确定删除此物品？',
      'itemName': '名称',
      'itemNameHint': '如：螺丝刀、T恤',
      'quantity': '数量',
      'note': '备注',
      'noteHint': '补充说明...',
      'tags': '标签',
      'expiryDate': '到期日期',
      'setExpiryDate': '设置到期日期',
      'isFrequent': '常用物品',
      'moveItem': '移动物品',
      'moveToLocation': '移动到',
      'selectLocation': '选择位置',
      'search': '搜索',
      'searchHint': '搜索物品、位置...',
      'filter': '筛选',
      'filterByTag': '按标签',
      'filterBySpace': '按空间',
      'filterByExpiry': '到期状态',
      'expired': '已过期',
      'expiringSoon': '即将过期',
      'allItems': '全部物品',
      'itemDetail': '物品详情',
      'locationPath': '所在位置',
      'belongsToSuites': '所属套装',
      'noSuites': '未加入任何套装',
      'tagsManagement': '标签管理',
      'addTag': '添加标签',
      'editTag': '编辑标签',
      'deleteTag': '删除标签',
      'deleteTagConfirm': '确定删除此标签？',
      'tagName': '标签名称',
      'tagNameHint': '如：电子、衣物',
      'tagColor': '颜色',
      'suites': '套装管理',
      'noSuitesHint': '点击 + 创建套装',
      'addSuite': '创建套装',
      'editSuite': '编辑套装',
      'deleteSuite': '删除套装',
      'deleteSuiteConfirm': '确定删除此套装？',
      'suiteName': '套装名称',
      'suiteNameHint': '如：茶具套装、西服套装',
      'suiteMembers': '成员物品',
      'addMembers': '添加成员',
      'coverItem': '封面物品',
      'missingItems': '缺失物品',
      'allPresent': '所有物品齐全',
      'missingAt': '缺失位置',
      'moveSuite': '整体移动...',
      'moveSuiteConfirm': '将套装所有成员移动到此位置？',
      'moveSuiteSuccess': '所有成员已移动',
      'reminders': '提醒',
      'noReminders': '暂无提醒',
      'addReminder': '添加提醒',
      'reminderTitle': '标题',
      'reminderNote': '备注',
      'remindAt': '提醒时间',
      'customReminder': '自定义提醒',
      'itemReminder': '物品到期提醒',
      'completed': '已完成',
      'markCompleted': '标记完成',
      'backup': '备份与恢复',
      'exportData': '导出数据',
      'importData': '导入数据',
      'exportSuccess': '导出成功',
      'importSuccess': '导入成功',
      'exportFailed': '导出失败',
      'importFailed': '导入失败',
      'settings': '设置',
      'theme': '主题',
      'themeSystem': '跟随系统',
      'themeLight': '浅色',
      'themeDark': '深色',
      'language': '语言',
      'about': '关于',
      'version': '版本',
      'cancel': '取消',
      'save': '保存',
      'delete': '删除',
      'move': '移动',
      'confirm': '确定',
      'done': '完成',
      'noResults': '未找到结果',
      'totalItems': '物品总数',
      'removePhoto': '移除照片',
      'selectIcon': '选择图标',
      'selectColor': '选择颜色',
      'close': '关闭',
      'back': '返回',
      'sortBy': '排序方式',
      'sortByName': '按名称',
      'sortByDate': '按日期',
      'sortByQuantity': '按数量',
      'recentlyUsed': '最近使用',
      'lastUsedLocation': '上次使用位置',
      'noLastUsed': '无',
      'batchMove': '批量移动',
      'selectItems': '选择物品',
      'itemsCount': '{count} 件物品',
      'selectedCount': '已选 {count} 件',
      'identities': '身份管理',
      'identitiesHint': '如：我, 爸爸, 妈妈（逗号分隔）',
    },
  };

  String _get(String key) {
    final langValues = _localizedValues[locale.languageCode] ??
        _localizedValues['en']!;
    return langValues[key] ?? key;
  }

  // Direct getters for common strings
  String get appTitle => _get('appTitle');
  String get tabHome => _get('tabHome');
  String get tabItems => _get('tabItems');
  String get tabProfile => _get('tabProfile');
  String get spacesTitle => _get('spacesTitle');
  String get noSpaces => _get('noSpaces');
  String get noSpacesHint => _get('noSpacesHint');
  String get addSpace => _get('addSpace');
  String get editSpace => _get('editSpace');
  String get deleteSpace => _get('deleteSpace');
  String get deleteSpaceConfirm => _get('deleteSpaceConfirm');
  String get cannotDeleteDefaultSpace => _get('cannotDeleteDefaultSpace');
  String get defaultSpaceName => _get('defaultSpaceName');
  String get uncategorized => _get('uncategorized');
  String get spaceName => _get('spaceName');
  String get spaceNameHint => _get('spaceNameHint');
  String get locations => _get('locations');
  String get noLocations => _get('noLocations');
  String get addLocation => _get('addLocation');
  String get editLocation => _get('editLocation');
  String get deleteLocation => _get('deleteLocation');
  String get deleteLocationConfirm => _get('deleteLocationConfirm');
  String get locationName => _get('locationName');
  String get locationNameHint => _get('locationNameHint');
  String get parentLocation => _get('parentLocation');
  String get noParent => _get('noParent');
  String get photo => _get('photo');
  String get takePhoto => _get('takePhoto');
  String get chooseFromGallery => _get('chooseFromGallery');
  String get items => _get('items');
  String get noItems => _get('noItems');
  String get addItem => _get('addItem');
  String get editItem => _get('editItem');
  String get deleteItem => _get('deleteItem');
  String get deleteItemConfirm => _get('deleteItemConfirm');
  String get itemName => _get('itemName');
  String get itemNameHint => _get('itemNameHint');
  String get quantity => _get('quantity');
  String get note => _get('note');
  String get noteHint => _get('noteHint');
  String get tags => _get('tags');
  String get expiryDate => _get('expiryDate');
  String get setExpiryDate => _get('setExpiryDate');
  String get isFrequent => _get('isFrequent');
  String get moveItem => _get('moveItem');
  String get moveToLocation => _get('moveToLocation');
  String get selectLocation => _get('selectLocation');
  String get search => _get('search');
  String get searchHint => _get('searchHint');
  String get filter => _get('filter');
  String get filterByTag => _get('filterByTag');
  String get filterBySpace => _get('filterBySpace');
  String get filterByExpiry => _get('filterByExpiry');
  String get expired => _get('expired');
  String get expiringSoon => _get('expiringSoon');
  String get allItems => _get('allItems');
  String get itemDetail => _get('itemDetail');
  String get locationPath => _get('locationPath');
  String get belongsToSuites => _get('belongsToSuites');
  String get noSuites => _get('noSuites');
  String get tagsManagement => _get('tagsManagement');
  String get addTag => _get('addTag');
  String get editTag => _get('editTag');
  String get deleteTag => _get('deleteTag');
  String get deleteTagConfirm => _get('deleteTagConfirm');
  String get tagName => _get('tagName');
  String get tagNameHint => _get('tagNameHint');
  String get tagColor => _get('tagColor');
  String get suites => _get('suites');
  String get noSuitesHint => _get('noSuitesHint');
  String get addSuite => _get('addSuite');
  String get editSuite => _get('editSuite');
  String get deleteSuite => _get('deleteSuite');
  String get deleteSuiteConfirm => _get('deleteSuiteConfirm');
  String get suiteName => _get('suiteName');
  String get suiteNameHint => _get('suiteNameHint');
  String get suiteMembers => _get('suiteMembers');
  String get addMembers => _get('addMembers');
  String get coverItem => _get('coverItem');
  String get missingItems => _get('missingItems');
  String get allPresent => _get('allPresent');
  String get missingAt => _get('missingAt');
  String get moveSuite => _get('moveSuite');
  String get moveSuiteConfirm => _get('moveSuiteConfirm');
  String get moveSuiteSuccess => _get('moveSuiteSuccess');
  String get reminders => _get('reminders');
  String get noReminders => _get('noReminders');
  String get addReminder => _get('addReminder');
  String get reminderTitle => _get('reminderTitle');
  String get reminderNote => _get('reminderNote');
  String get remindAt => _get('remindAt');
  String get customReminder => _get('customReminder');
  String get itemReminder => _get('itemReminder');
  String get completed => _get('completed');
  String get markCompleted => _get('markCompleted');
  String get backup => _get('backup');
  String get exportData => _get('exportData');
  String get importData => _get('importData');
  String get exportSuccess => _get('exportSuccess');
  String get importSuccess => _get('importSuccess');
  String get exportFailed => _get('exportFailed');
  String get importFailed => _get('importFailed');
  String get settings => _get('settings');
  String get theme => _get('theme');
  String get themeSystem => _get('themeSystem');
  String get themeLight => _get('themeLight');
  String get themeDark => _get('themeDark');
  String get language => _get('language');
  String get about => _get('about');
  String get version => _get('version');
  String get cancel => _get('cancel');
  String get save => _get('save');
  String get delete => _get('delete');
  String get move => _get('move');
  String get confirm => _get('confirm');
  String get done => _get('done');
  String get noResults => _get('noResults');
  String get totalItems => _get('totalItems');
  String get removePhoto => _get('removePhoto');
  String get selectIcon => _get('selectIcon');
  String get selectColor => _get('selectColor');
  String get close => _get('close');
  String get back => _get('back');
  String get sortBy => _get('sortBy');
  String get sortByName => _get('sortByName');
  String get sortByDate => _get('sortByDate');
  String get sortByQuantity => _get('sortByQuantity');
  String get recentlyUsed => _get('recentlyUsed');
  String get lastUsedLocation => _get('lastUsedLocation');
  String get noLastUsed => _get('noLastUsed');
  String get batchMove => _get('batchMove');
  String get selectItems => _get('selectItems');
  String get identities => _get('identities');
  String get identitiesHint => _get('identitiesHint');

  String itemsCount(int count) {
    final template = _get('itemsCount');
    return template.replaceAll('{count}', count.toString());
  }

  String selectedCount(int count) {
    final template = _get('selectedCount');
    return template.replaceAll('{count}', count.toString());
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales.contains(locale);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}
