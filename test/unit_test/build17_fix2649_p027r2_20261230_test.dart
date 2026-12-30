import 'dart:io' show File;
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/l10n/hant_convert.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';

/// Row27 residual 2 (fix26.49): supervision full-branch check
/// found the Traditional sodium row reading 「嚴格小于」 — the
/// glyph table converted 严 but had no 于→於. Same-class audit
/// over every string layer feeding toTraditionalGlyphs (engine
/// notes, adapter headline/detail phrases, nutrient official
/// info, food-library matched names) plus the zh_TW arb.
void main() {
  group('fix26.49 traditional glyph residuals', () {
    test('sodium strict bound reads 嚴格小於 in Traditional', () {
      expect(toTraditionalGlyphs('严格小于'), '嚴格小於');
      expect(
        budgetHeadlineText(const Locale('zh', 'TW'), '上限 <2000mg（严格小于）'),
        contains('嚴格小於'),
      );
      expect(
        budgetEngineNoteText(
          const Locale('zh', 'TW'),
          '周表按有效日均对<2000mg/天（严格小于）显示并列最高日',
        ),
        contains('嚴格小於'),
      );
    });

    test('same-class missing glyphs all convert', () {
      const pairs = {
        '丝瓜': '絲瓜',
        '两倍': '兩倍',
        '亚硝酸盐': '亞硝酸鹽',
        '黑加仑': '黑加侖',
        '佝偻病': '佝僂病',
        '凤梨': '鳳梨',
        '剑鱼': '劍魚',
        '农家奶酪': '農家奶酪',
        '冷冻': '冷凍',
        '开启': '開啟',
        '牧场': '牧場',
        '审查': '審查',
        '放宽': '放寬',
        '传导': '傳導',
        '卡门贝尔': '卡門貝爾',
        '汇总': '彙總',
        '汉堡': '漢堡',
        '浓缩': '濃縮',
        '炼乳': '煉乳',
        '热狗': '熱狗',
        '纳豆': '納豆',
        '释迦': '釋迦',
        '马铃薯': '馬鈴薯',
        '可颂': '可頌',
        '痉挛': '痙攣',
        '竹笋': '竹筍',
        '腊肉': '臘肉',
        '芜菁': '蕪菁',
        '芦笋': '蘆筍',
        '茎': '莖',
        '苏打': '蘇打',
        '荞麦': '蕎麥',
        '荠菜': '薺菜',
        '莲子': '蓮子',
        '莴笋': '萵筍',
        '披萨': '披薩',
        '洋葱': '洋蔥',
        '蓟': '薊',
        '蚕豆': '蠶豆',
        '承诺': '承諾',
        '锁': '鎖',
        '饺子': '餃子',
        '馒头': '饅頭',
        '龙虾': '龍蝦',
        '咸鳕鱼干': '鹹鱈魚乾',
        '干扰': '干擾',
        '冲突': '衝突',
        '鱿鱼': '魷魚',
        '鲈鱼': '鱸魚',
        '鲱鱼': '鯡魚',
        '鲶鱼': '鯰魚',
        '鲷鱼': '鯛魚',
        '鳕鱼': '鱈魚',
        '鳗鱼': '鰻魚',
        '鳟鱼': '鱒魚',
        '鸭肉': '鴨肉',
        '鹅肉': '鵝肉',
        '鹰嘴豆': '鷹嘴豆',
        '杨梅': '楊梅',
        '红枣': '紅棗',
        '枫糖': '楓糖',
        '树莓': '樹莓',
        '樱桃': '櫻桃',
        '机器': '機器',
        '玛': '瑪',
      };
      for (final e in pairs.entries) {
        expect(toTraditionalGlyphs(e.key), e.value, reason: e.key);
      }
    });

    test('ambiguous 制/杆 contexts do not over-convert', () {
      // 控制/限制 keep 制; 预制/奶制品 take 製.
      expect(toTraditionalGlyphs('日常控制'), '日常控制');
      expect(toTraditionalGlyphs('限制高汞鱼'), '限制高汞魚');
      expect(toTraditionalGlyphs('预制维生素A'), '預製維生素A');
      expect(toTraditionalGlyphs('奶制品'), '奶製品');
      expect(toTraditionalGlyphs('肉毒杆菌'), '肉毒桿菌');
    });

    test('zh_TW arb carries no simplified glyph residuals', () {
      final arb = File('lib/l10n/intl_zh_TW.arb').readAsStringSync();
      expect(arb, contains('沒有新的鍛鍊'));
      expect(arb, contains('已匯入 {count} 項鍛鍊'));
      expect(arb, contains('other{條}'));
      expect(arb, contains('記錄 1 項'));
      expect(arb, contains('加入 1 項'));
      expect(arb, isNot(contains('没有新的锻炼')));
      expect(arb, isNot(contains('已导入')));
    });

    test('BUILD three places fix26.49', () {
      for (final path in [
        'lib/core/utils/app_const.dart',
        'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
        'web/index.html',
      ]) {
        expect(
          File(path).readAsStringSync(),
          contains('20261227-17.fix26.49'),
          reason: path,
        );
      }
    });
  });
}
