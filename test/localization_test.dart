import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orangze/l10n/l10n.dart';

void main() {
  test('core workflow labels are available in English and Chinese', () {
    final english = AppLocalizations(const Locale('en'));
    final chinese = AppLocalizations(const Locale('zh'));

    expect(english.addFromSuites, 'Add from suites');
    expect(chinese.addFromSuites, '从套装添加');
    expect(english.searchItemsAndNotes, 'Search item names or notes');
    expect(chinese.searchItemsAndNotes, '搜索物品名称或备注');
    expect(english.deleteCategoryMessage('Tools'), contains('Tools'));
    expect(chinese.deleteCategoryMessage('工具'), contains('工具'));
    expect(english.confirmItemSelection(2), 'Confirm 2 items');
    expect(chinese.confirmItemSelection(2), '确认选择 2 件物品');
    expect(english.photoSavedToGallery, 'Photo saved to gallery');
    expect(chinese.photoSavedToGallery, '图片已保存到相册');
    expect(english.savePhotoToGallery, 'Save photo to gallery');
    expect(chinese.savePhotoToGallery, '保存图片到相册');
    expect(english.photoSaveToGalleryFailed('denied'), contains('denied'));
    expect(chinese.photoSaveToGalleryFailed('已拒绝'), contains('已拒绝'));
  });
}
