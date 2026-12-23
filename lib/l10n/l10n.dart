import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [Locale('en'), Locale('zh')];

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'appTitle': 'Orangze',
      'tabHome': 'Home',
      'tabItems': 'Items',
      'tabSearch': 'Search',
      'searchItemsHint': 'Search items, locations, spaces, suites...',
      'itemResults': 'Items',
      'locationResults': 'Locations',
      'spaceResults': 'Spaces',
      'suiteResults': 'Suites',
      'clearSearch': 'Clear search',
      'listView': 'List view',
      'gridView': 'Grid view',
      'filterAndSort': 'Filter and sort',
      'cancelSelection': 'Cancel selection',
      'selectAll': 'Select all',
      'allLocations': 'All locations',
      'locationFilter': 'Filter locations',
      'manageLocations': 'Manage locations',
      'noItemsInCategory': 'No items in this category',
      'noItemsAtLocation': 'No items at this location',
      'retry': 'Retry',
      'allCategories': 'All categories',
      'allInCategory': 'All in this category',
      'categorize': 'Categorize',
      'moveToCategory': 'Move to category',
      'recentlyUpdated': 'Recently updated',
      'clear': 'Clear',
      'apply': 'Apply',
      'deleteItemsTitle': 'Delete {count} items?',
      'deleteItemsMessage':
          'Photos will be deleted. Suite and daily-plan references will be removed. Linked reminders will be kept without an item link.',
      'tabProfile': 'Profile',
      'tabSuites': 'Suites',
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
      'deleteLocationConfirm':
          'Delete this location? Its items will be moved to the default space.',
      'locationName': 'Name',
      'locationNameHint': 'e.g. Bedroom, Cabinet',
      'photo': 'Photo',
      'takePhoto': 'Take Photo',
      'chooseFromGallery': 'Choose from Gallery',
      'photoSavedToGallery': 'Photo saved to gallery',
      'savePhotoToGallery': 'Save photo to gallery',
      'photoSaveToGalleryFailed': 'Could not save photo to gallery: {error}',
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
      'allTags': 'All tags',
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
      'noTags': 'No tags yet',
      'noTagsHint': 'Create tags to organize items',
      'addTag': 'Add Tag',
      'editTag': 'Edit Tag',
      'deleteTag': 'Delete Tag',
      'deleteTagConfirm': 'Delete this tag?',
      'tagName': 'Tag Name',
      'tagNameHint': 'e.g. Electronics, Clothing',
      'tagColor': 'Color',
      'createCategory': 'Create category',
      'categoryName': 'Category name',
      'parentCategory': 'Parent category',
      'rootCategory': 'None (top-level category)',
      'appearanceMode': 'Appearance mode',
      'appearanceModeHint':
          'Choose how the app follows your device appearance.',
      'colorPalette': 'Color palette',
      'colorPaletteHint':
          'Each identity can use its own color palette. Changes apply immediately.',
      'themeForIdentity': 'Adjusting the theme for this identity',
      'defaultIdentity': 'Default identity',
      'aboutDescription':
          'A personal inventory organizer for managing everyday items by space, location, and category.',
      'createTagFailed': 'Could not create tag: {error}',
      'createCategoryFailed': 'Could not create category: {error}',
      'suites': 'Suites',
      'categories': 'Categories',
      'noCategories': 'No categories yet',
      'noCategoriesHint': 'Create categories to classify items',
      'addCategory': 'Add Category',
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
      'pending': 'Pending',
      'tomorrow': 'Tomorrow',
      'markCompleted': 'Mark Completed',
      'backup': 'Backup & Restore',
      'backupOverview': 'Data overview',
      'backupContents':
          'This backup includes your storage data and saved photos.',
      'exportBackupDescription':
          'Save your current data as a backup for migration or safekeeping.',
      'importBackupDescription':
          'Restore data from a backup file. This replaces the current device data.',
      'preparingBackup': 'Preparing...',
      'importingBackup': 'Importing...',
      'backupExportedAt': 'Exported',
      'backupImages': 'Images',
      'backupFileSize': 'File size',
      'replaceCurrentDataWarning': 'This will replace all current data.',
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
      'deletedItems': 'Deleted {count} items',
      'movedItems': 'Moved {count} items',
      'categorizedItems': 'Categorized {count} items',
      'selectedCount': '{count} selected',
      'identities': 'Identities',
      'identitiesHint': 'e.g. Me, Dad, Mom (comma separated)',
      'enterSpaceName': 'Enter a space name',
      'enterLocationName': 'Enter a location name',
      'enterItemName': 'Enter an item name',
      'enterSuiteName': 'Enter a suite name',
      'quantityAtLeastOne': 'Quantity must be at least 1',
      'selectLocationRequired': 'Select a location',
      'saving': 'Saving...',
      'dailyPlan': 'Daily Plan',
      'suiteLibrary': 'Suite Library',
      'scheduleSuites': 'Schedule Suites',
      'noSuitesScheduled': 'No suites are scheduled for this day',
      'today': 'Today',
      'selectDate': 'Select Date',
      'scheduledItemsCount': '{count} scheduled items',
      'currentIdentity': 'Current identity: {name}',
      'identityInUse': 'Active',
      'identityTapToSwitch': 'Tap to switch to this identity',
      'createIdentity': 'Create Identity',
      'editIdentity': 'Edit Identity',
      'deleteIdentity': 'Delete Identity',
      'identityName': 'Identity Name',
      'removeAvatar': 'Remove Avatar',
      'identityNameInvalid': 'Enter a unique identity name',
      'deleteIdentityMessage': '{name} has {count} items. Move them to:',
      'moveAndDelete': 'Move and Delete',
      'noLocationsInSpace': 'No locations in this space',
      'searchItemsAndNotes': 'Search item names or notes',
      'noMatchingItems': 'No matching items',
      'selectedOnly': 'Selected only',
      'clearFilters': 'Clear filters',
      'confirmItemSelection': 'Confirm {count} items',
      'doneSelection': 'Done ({count})',
      'addSubcategory': 'Add subcategory',
      'newRootCategory': 'New top-level category',
      'newSubcategory': 'New subcategory',
      'editCategory': 'Edit category',
      'deleteCategoryMessage':
          'Delete "{name}"? Its subcategories will also be deleted.',
      'chooseSuiteItems': 'Choose suite items',
      'editSelectedItems': 'Edit {count} selected items',
      'itemsSelected': '{count} items selected',
      'addFromSuites': 'Add from suites',
      'addDailyItems': 'Add daily items',
      'dailyBagEmpty': 'This day\'s bag is empty',
      'dailyBagItemsCount': '{count} items in bag',
      'removeFromDailyBag': 'Remove from bag',
      'itemNotFound': 'Item not found',
      'suiteNotFound': 'Suite not found',
      'photoSaveFailed': 'Could not save photos: {error}',
      'selectCategory': 'Select category',
      'moreOptions': 'More options',
      'cameraOrLibraryUnavailable': 'Unable to use the camera or photo library',
      'spaceSummary': '{locations} locations · {items} items',
      'outOfStock': 'Out of stock',
      'quickFilterFrequent': 'Frequent',
      'quickFilterExpiringSoon': 'Expiring',
      'quickFilterExpired': 'Expired',
      'quickFilterOutOfStock': 'Out of stock',
      'quickFilterNoPhoto': 'No photo',
      'todayBag': 'Today\'s bag',
      'expiryAlert': 'Expiry alert',
      'frequentItems': 'Frequent items',
      'viewAll': 'View all',
      'mySpaces': 'My spaces',
      'expiredAndExpiring': '{expired} expired · {expiring} soon',
      'expiredCount': '{count} expired',
      'expiringCount': '{count} expiring soon',
      'viewByCategory': 'By category',
      'viewByLocation': 'By location',
      'locationsCount': '{count} locations',
      'quantityAtLeastZero': 'Quantity must be 0 or more',
      'saveAndContinue': 'Save & add another',
      'itemSavedContinue': 'Saved "{name}". Ready for the next item.',
      'setReminder': 'Set reminder',
      'reminderAdded': 'Reminder added',
      'addToTodayBag': 'Add to today\'s bag',
      'addedToTodayBag': 'Added to today\'s bag',
      'alreadyInTodayBag': 'Already in today\'s bag',
      'duplicateItem': 'Duplicate item',
      'itemDuplicated': 'Item duplicated',
      'copySuffix': 'Copy',
      'linkedReminders': 'Reminders',
      'decreaseQuantity': 'Decrease quantity',
      'increaseQuantity': 'Increase quantity',
      'packedProgress': 'Packed {packed}/{total}',
      'allPacked': 'All packed',
      'resetChecks': 'Reset checks',
      'copyYesterday': 'Copy yesterday',
      'copyYesterdayCount': 'Copy yesterday ({count})',
      'viewDetails': 'View details',
    },
    'zh': {
      'appTitle': 'Orangze',
      'tabHome': '首页',
      'tabItems': '物品',
      'tabSearch': '搜索',
      'searchItemsHint': '搜索物品、位置、空间、套装…',
      'itemResults': '物品',
      'locationResults': '位置',
      'spaceResults': '空间',
      'suiteResults': '套装',
      'clearSearch': '清除搜索',
      'listView': '列表视图',
      'gridView': '网格视图',
      'filterAndSort': '筛选与排序',
      'cancelSelection': '取消选择',
      'selectAll': '全选',
      'allLocations': '全部位置',
      'locationFilter': '筛选地点',
      'manageLocations': '管理地点',
      'noItemsInCategory': '此分类下暂无物品',
      'noItemsAtLocation': '此地点暂无物品',
      'retry': '重试',
      'allCategories': '全部分类',
      'allInCategory': '此类全部',
      'categorize': '归类',
      'moveToCategory': '移动到分类',
      'recentlyUpdated': '最近更新',
      'clear': '清除',
      'apply': '应用',
      'deleteItemsTitle': '删除 {count} 件物品？',
      'deleteItemsMessage': '图片将被删除；套装和每日安排中的引用会移除；关联提醒会保留，但不再关联物品。',
      'tabProfile': '我的',
      'tabSuites': '套装',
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
      'deleteLocationConfirm': '确定删除此位置？其中的物品将移至默认空间。',
      'locationName': '名称',
      'locationNameHint': '如：卧室、柜子',
      'photo': '照片',
      'takePhoto': '拍照',
      'chooseFromGallery': '从相册选择',
      'photoSavedToGallery': '图片已保存到相册',
      'savePhotoToGallery': '保存图片到相册',
      'photoSaveToGalleryFailed': '保存图片到相册失败：{error}',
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
      'allTags': '全部标签',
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
      'noTags': '暂无标签',
      'noTagsHint': '创建标签来整理物品',
      'addTag': '添加标签',
      'editTag': '编辑标签',
      'deleteTag': '删除标签',
      'deleteTagConfirm': '确定删除此标签？',
      'tagName': '标签名称',
      'tagNameHint': '如：电子、衣物',
      'tagColor': '颜色',
      'createCategory': '新建分类',
      'categoryName': '分类名称',
      'parentCategory': '父分类',
      'rootCategory': '无（一级分类）',
      'appearanceMode': '显示模式',
      'appearanceModeHint': '选择应用如何跟随设备外观。',
      'colorPalette': '主题配色',
      'colorPaletteHint': '每个身份可使用自己的配色，选择后即时生效。',
      'themeForIdentity': '正在调整此身份的主题配色',
      'defaultIdentity': '默认身份',
      'aboutDescription': '个人物品收纳与定位助手，帮助你按空间、位置和分类管理日常物品。',
      'createTagFailed': '无法创建标签：{error}',
      'createCategoryFailed': '无法创建分类：{error}',
      'suites': '套装管理',
      'categories': '分类管理',
      'noCategories': '暂无分类',
      'noCategoriesHint': '创建分类来归档物品',
      'addCategory': '添加分类',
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
      'pending': '待处理',
      'tomorrow': '明天',
      'markCompleted': '标记完成',
      'backup': '备份与恢复',
      'backupOverview': '数据概览',
      'backupContents': '本次备份会包含你的收纳数据和已保存的图片。',
      'exportBackupDescription': '将当前数据保存为一个备份文件，可用于迁移或留存。',
      'importBackupDescription': '从备份文件恢复数据。恢复会替换当前设备上的内容。',
      'preparingBackup': '正在准备...',
      'importingBackup': '正在导入...',
      'backupExportedAt': '导出时间',
      'backupImages': '图片',
      'backupFileSize': '文件大小',
      'replaceCurrentDataWarning': '这会替换当前所有数据。',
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
      'deletedItems': '已删除 {count} 件物品',
      'movedItems': '已移动 {count} 件物品',
      'categorizedItems': '已归类 {count} 件物品',
      'selectedCount': '已选 {count} 件',
      'identities': '身份管理',
      'identitiesHint': '如：我, 爸爸, 妈妈（逗号分隔）',
      'enterSpaceName': '请输入空间名称',
      'enterLocationName': '请输入位置名称',
      'enterItemName': '请输入物品名称',
      'enterSuiteName': '请输入套装名称',
      'quantityAtLeastOne': '数量至少为 1',
      'selectLocationRequired': '请选择位置',
      'saving': '保存中...',
      'dailyPlan': '每日安排',
      'suiteLibrary': '套装库',
      'scheduleSuites': '安排套装',
      'noSuitesScheduled': '这一天还没有安排套装',
      'today': '今天',
      'selectDate': '选择日期',
      'scheduledItemsCount': '共 {count} 件物品',
      'currentIdentity': '当前身份：{name}',
      'identityInUse': '当前使用中',
      'identityTapToSwitch': '点击切换到此身份',
      'createIdentity': '新建身份',
      'editIdentity': '编辑身份',
      'deleteIdentity': '删除身份',
      'identityName': '身份名称',
      'removeAvatar': '移除头像',
      'identityNameInvalid': '请输入不重复的身份名称',
      'deleteIdentityMessage': '“{name}” 的 {count} 件物品将迁移到：',
      'moveAndDelete': '迁移并删除',
      'noLocationsInSpace': '此空间暂无位置',
      'searchItemsAndNotes': '搜索物品名称或备注',
      'noMatchingItems': '没有符合条件的物品',
      'selectedOnly': '只看已选',
      'clearFilters': '清除筛选',
      'confirmItemSelection': '确认选择 {count} 件物品',
      'doneSelection': '完成（{count}）',
      'addSubcategory': '添加子类',
      'newRootCategory': '新建大类',
      'newSubcategory': '新建子类',
      'editCategory': '编辑分类',
      'deleteCategoryMessage': '确定删除“{name}”？子类将同时被删除。',
      'chooseSuiteItems': '选择套装物品',
      'editSelectedItems': '编辑已选 {count} 件物品',
      'itemsSelected': '已选 {count} 件物品',
      'addFromSuites': '从套装添加',
      'addDailyItems': '添加每日物品',
      'dailyBagEmpty': '这一天的背包还是空的',
      'dailyBagItemsCount': '背包内共 {count} 件物品',
      'removeFromDailyBag': '从背包移除',
      'itemNotFound': '未找到物品',
      'suiteNotFound': '未找到套装',
      'photoSaveFailed': '保存照片失败：{error}',
      'selectCategory': '选择分类',
      'moreOptions': '更多选项',
      'cameraOrLibraryUnavailable': '无法使用相机或照片图库',
      'spaceSummary': '{locations} 个位置 · {items} 件物品',
      'outOfStock': '缺货',
      'quickFilterFrequent': '常用',
      'quickFilterExpiringSoon': '临期',
      'quickFilterExpired': '已过期',
      'quickFilterOutOfStock': '缺货',
      'quickFilterNoPhoto': '无图',
      'todayBag': '今日携带',
      'expiryAlert': '到期提醒',
      'frequentItems': '常用物品',
      'viewAll': '查看全部',
      'mySpaces': '我的空间',
      'expiredAndExpiring': '{expired} 已过期 · {expiring} 临期',
      'expiredCount': '{count} 件已过期',
      'expiringCount': '{count} 件临期',
      'viewByCategory': '按分类',
      'viewByLocation': '按位置',
      'locationsCount': '{count} 个位置',
      'quantityAtLeastZero': '数量不能为负数',
      'saveAndContinue': '保存并继续',
      'itemSavedContinue': '已保存“{name}”，可继续添加下一件',
      'setReminder': '设提醒',
      'reminderAdded': '已添加提醒',
      'addToTodayBag': '加入今日携带',
      'addedToTodayBag': '已加入今日携带',
      'alreadyInTodayBag': '已在今日携带清单中',
      'duplicateItem': '复制物品',
      'itemDuplicated': '已复制该物品',
      'copySuffix': '副本',
      'linkedReminders': '关联提醒',
      'decreaseQuantity': '减少数量',
      'increaseQuantity': '增加数量',
      'packedProgress': '已装包 {packed}/{total}',
      'allPacked': '已全部装好',
      'resetChecks': '重置勾选',
      'copyYesterday': '复制昨日',
      'copyYesterdayCount': '复制昨日清单（{count} 件）',
      'viewDetails': '查看详情',
    },
  };

  String _get(String key) {
    final langValues =
        _localizedValues[locale.languageCode] ?? _localizedValues['en']!;
    return langValues[key] ?? key;
  }

  // Direct getters for common strings
  String get appTitle => _get('appTitle');
  String get tabHome => _get('tabHome');
  String get tabItems => _get('tabItems');
  String get tabSearch => _get('tabSearch');
  String get searchItemsHint => _get('searchItemsHint');
  String get itemResults => _get('itemResults');
  String get locationResults => _get('locationResults');
  String get spaceResults => _get('spaceResults');
  String get suiteResults => _get('suiteResults');
  String get clearSearch => _get('clearSearch');
  String get listView => _get('listView');
  String get gridView => _get('gridView');
  String get filterAndSort => _get('filterAndSort');
  String get cancelSelection => _get('cancelSelection');
  String get selectAll => _get('selectAll');
  String get allLocations => _get('allLocations');
  String get locationFilter => _get('locationFilter');
  String get manageLocations => _get('manageLocations');
  String get noItemsInCategory => _get('noItemsInCategory');
  String get noItemsAtLocation => _get('noItemsAtLocation');
  String get retry => _get('retry');
  String get allCategories => _get('allCategories');
  String get allInCategory => _get('allInCategory');
  String get categorize => _get('categorize');
  String get moveToCategory => _get('moveToCategory');
  String get recentlyUpdated => _get('recentlyUpdated');
  String get clear => _get('clear');
  String get apply => _get('apply');
  String get tabProfile => _get('tabProfile');
  String get tabSuites => _get('tabSuites');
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
  String get photo => _get('photo');
  String get takePhoto => _get('takePhoto');
  String get chooseFromGallery => _get('chooseFromGallery');
  String get photoSavedToGallery => _get('photoSavedToGallery');
  String get savePhotoToGallery => _get('savePhotoToGallery');
  String photoSaveToGalleryFailed(String error) =>
      _get('photoSaveToGalleryFailed').replaceAll('{error}', error);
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
  String get allTags => _get('allTags');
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
  String get noTags => _get('noTags');
  String get noTagsHint => _get('noTagsHint');
  String get addTag => _get('addTag');
  String get editTag => _get('editTag');
  String get deleteTag => _get('deleteTag');
  String get deleteTagConfirm => _get('deleteTagConfirm');
  String get tagName => _get('tagName');
  String get tagNameHint => _get('tagNameHint');
  String get tagColor => _get('tagColor');
  String get createCategory => _get('createCategory');
  String get categoryName => _get('categoryName');
  String get parentCategory => _get('parentCategory');
  String get rootCategory => _get('rootCategory');
  String get suites => _get('suites');
  String get categories => _get('categories');
  String get noCategories => _get('noCategories');
  String get noCategoriesHint => _get('noCategoriesHint');
  String get addCategory => _get('addCategory');
  String get noSuitesHint => _get('noSuitesHint');
  String get addSuite => _get('addSuite');
  String get editSuite => _get('editSuite');
  String get deleteSuite => _get('deleteSuite');
  String get deleteSuiteConfirm => _get('deleteSuiteConfirm');
  String get suiteName => _get('suiteName');
  String get suiteNameHint => _get('suiteNameHint');
  String get suiteMembers => _get('suiteMembers');
  String get addMembers => _get('addMembers');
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
  String get pending => _get('pending');
  String get tomorrow => _get('tomorrow');
  String get markCompleted => _get('markCompleted');
  String get backup => _get('backup');
  String get backupOverview => _get('backupOverview');
  String get backupContents => _get('backupContents');
  String get exportBackupDescription => _get('exportBackupDescription');
  String get importBackupDescription => _get('importBackupDescription');
  String get preparingBackup => _get('preparingBackup');
  String get importingBackup => _get('importingBackup');
  String get backupExportedAt => _get('backupExportedAt');
  String get backupImages => _get('backupImages');
  String get backupFileSize => _get('backupFileSize');
  String get replaceCurrentDataWarning => _get('replaceCurrentDataWarning');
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
  String get appearanceMode => _get('appearanceMode');
  String get appearanceModeHint => _get('appearanceModeHint');
  String get colorPalette => _get('colorPalette');
  String get colorPaletteHint => _get('colorPaletteHint');
  String get themeForIdentity => _get('themeForIdentity');
  String get defaultIdentity => _get('defaultIdentity');
  String get aboutDescription => _get('aboutDescription');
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
  String get enterSpaceName => _get('enterSpaceName');
  String get enterLocationName => _get('enterLocationName');
  String get enterItemName => _get('enterItemName');
  String get enterSuiteName => _get('enterSuiteName');
  String get quantityAtLeastOne => _get('quantityAtLeastOne');
  String get selectLocationRequired => _get('selectLocationRequired');
  String get saving => _get('saving');
  String get dailyPlan => _get('dailyPlan');
  String get suiteLibrary => _get('suiteLibrary');
  String get scheduleSuites => _get('scheduleSuites');
  String get noSuitesScheduled => _get('noSuitesScheduled');
  String get today => _get('today');
  String get selectDate => _get('selectDate');
  String get identityInUse => _get('identityInUse');
  String get identityTapToSwitch => _get('identityTapToSwitch');
  String get createIdentity => _get('createIdentity');
  String get editIdentity => _get('editIdentity');
  String get deleteIdentity => _get('deleteIdentity');
  String get identityName => _get('identityName');
  String get removeAvatar => _get('removeAvatar');
  String get identityNameInvalid => _get('identityNameInvalid');
  String get moveAndDelete => _get('moveAndDelete');
  String get noLocationsInSpace => _get('noLocationsInSpace');
  String get searchItemsAndNotes => _get('searchItemsAndNotes');
  String get noMatchingItems => _get('noMatchingItems');
  String get selectedOnly => _get('selectedOnly');
  String get clearFilters => _get('clearFilters');
  String confirmItemSelection(int count) =>
      _get('confirmItemSelection').replaceAll('{count}', count.toString());
  String doneSelection(int count) =>
      _get('doneSelection').replaceAll('{count}', count.toString());
  String get addSubcategory => _get('addSubcategory');
  String get newRootCategory => _get('newRootCategory');
  String get newSubcategory => _get('newSubcategory');
  String get editCategory => _get('editCategory');
  String deleteCategoryMessage(String name) =>
      _get('deleteCategoryMessage').replaceAll('{name}', name);
  String get chooseSuiteItems => _get('chooseSuiteItems');
  String editSelectedItems(int count) =>
      _get('editSelectedItems').replaceAll('{count}', count.toString());
  String get coverItem => _get('coverItem');
  String itemsSelected(int count) =>
      _get('itemsSelected').replaceAll('{count}', count.toString());
  String get addFromSuites => _get('addFromSuites');
  String get addDailyItems => _get('addDailyItems');
  String get dailyBagEmpty => _get('dailyBagEmpty');
  String dailyBagItemsCount(int count) =>
      _get('dailyBagItemsCount').replaceAll('{count}', count.toString());
  String get removeFromDailyBag => _get('removeFromDailyBag');
  String get itemNotFound => _get('itemNotFound');
  String get suiteNotFound => _get('suiteNotFound');
  String photoSaveFailed(String error) =>
      _get('photoSaveFailed').replaceAll('{error}', error);
  String get selectCategory => _get('selectCategory');
  String get moreOptions => _get('moreOptions');
  String get cameraOrLibraryUnavailable => _get('cameraOrLibraryUnavailable');
  String spaceSummary(int locations, int items) => _get('spaceSummary')
      .replaceAll('{locations}', locations.toString())
      .replaceAll('{items}', items.toString());

  String currentIdentity(String name) =>
      _get('currentIdentity').replaceAll('{name}', name);

  String deleteIdentityMessage(String name, int count) => _get(
    'deleteIdentityMessage',
  ).replaceAll('{name}', name).replaceAll('{count}', count.toString());

  String createTagFailed(String error) =>
      _get('createTagFailed').replaceAll('{error}', error);

  String createCategoryFailed(String error) =>
      _get('createCategoryFailed').replaceAll('{error}', error);

  String scheduledItemsCount(int count) =>
      _get('scheduledItemsCount').replaceAll('{count}', count.toString());

  String itemsCount(int count) {
    final template = _get('itemsCount');
    return template.replaceAll('{count}', count.toString());
  }

  String deletedItems(int count) =>
      _get('deletedItems').replaceAll('{count}', count.toString());

  String movedItems(int count) =>
      _get('movedItems').replaceAll('{count}', count.toString());

  String categorizedItems(int count) =>
      _get('categorizedItems').replaceAll('{count}', count.toString());

  String selectedCount(int count) {
    final template = _get('selectedCount');
    return template.replaceAll('{count}', count.toString());
  }

  String deleteItemsTitle(int count) =>
      _get('deleteItemsTitle').replaceAll('{count}', count.toString());

  String get deleteItemsMessage => _get('deleteItemsMessage');
  String get outOfStock => _get('outOfStock');
  String get quickFilterFrequent => _get('quickFilterFrequent');
  String get quickFilterExpiringSoon => _get('quickFilterExpiringSoon');
  String get quickFilterExpired => _get('quickFilterExpired');
  String get quickFilterOutOfStock => _get('quickFilterOutOfStock');
  String get quickFilterNoPhoto => _get('quickFilterNoPhoto');
  String get todayBag => _get('todayBag');
  String get expiryAlert => _get('expiryAlert');
  String get frequentItems => _get('frequentItems');
  String get viewAll => _get('viewAll');
  String get mySpaces => _get('mySpaces');

  String expiredAndExpiring(int expired, int expiring) => _get(
    'expiredAndExpiring',
  ).replaceAll('{expired}', '$expired').replaceAll('{expiring}', '$expiring');

  String expiredCount(int count) =>
      _get('expiredCount').replaceAll('{count}', '$count');

  String expiringCount(int count) =>
      _get('expiringCount').replaceAll('{count}', '$count');

  String get viewByCategory => _get('viewByCategory');
  String get viewByLocation => _get('viewByLocation');

  String locationsCount(int count) =>
      _get('locationsCount').replaceAll('{count}', '$count');

  String get quantityAtLeastZero => _get('quantityAtLeastZero');
  String get saveAndContinue => _get('saveAndContinue');
  String itemSavedContinue(String name) =>
      _get('itemSavedContinue').replaceAll('{name}', name);
  String get setReminder => _get('setReminder');
  String get reminderAdded => _get('reminderAdded');
  String get addToTodayBag => _get('addToTodayBag');
  String get addedToTodayBag => _get('addedToTodayBag');
  String get alreadyInTodayBag => _get('alreadyInTodayBag');
  String get duplicateItem => _get('duplicateItem');
  String get itemDuplicated => _get('itemDuplicated');
  String get copySuffix => _get('copySuffix');
  String get linkedReminders => _get('linkedReminders');
  String get decreaseQuantity => _get('decreaseQuantity');
  String get increaseQuantity => _get('increaseQuantity');

  String packedProgress(int packed, int total) => _get(
    'packedProgress',
  ).replaceAll('{packed}', '$packed').replaceAll('{total}', '$total');

  String get allPacked => _get('allPacked');
  String get resetChecks => _get('resetChecks');
  String get copyYesterday => _get('copyYesterday');

  String copyYesterdayCount(int count) =>
      _get('copyYesterdayCount').replaceAll('{count}', '$count');

  String get viewDetails => _get('viewDetails');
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
