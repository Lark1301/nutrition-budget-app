import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:opennutritracker/core/utils/safe_url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Feedback + FAQ (GY 2026-12-26 batch B). One-tap mailto to the
/// support mailbox with category, app version, and originating page
/// prefilled; if no mail app opens, the address + text are copied so
/// nothing the user typed is lost.
const feedbackSupportEmail = 'nutritier.support@gmail.com';

enum FeedbackCategory {
  bug('功能问题', 'Something is broken'),
  dataError('数据错误', 'Wrong data'),
  suggestion('建议', 'Suggestion'),
  other('其他', 'Other');

  final String labelZh;
  final String labelEn;
  const FeedbackCategory(this.labelZh, this.labelEn);
}

/// Builds the mailto URI. Pure and unit-tested: subject carries the
/// category, body carries version/page so support can reproduce.
Uri buildFeedbackMailto({
  required FeedbackCategory category,
  required String message,
  required String appVersion,
  required String fromPage,
  required bool isZh,
}) {
  final subject = isZh
      ? 'NutriTier 反馈：${category.labelZh}'
      : 'NutriTier feedback: ${category.labelEn}';
  final body = StringBuffer()
    ..writeln(message.trim())
    ..writeln()
    ..writeln('---')
    ..writeln(isZh ? '分类：${category.labelZh}' : 'Category: ${category.labelEn}')
    ..writeln(isZh ? '版本：$appVersion' : 'Version: $appVersion')
    ..writeln(isZh ? '页面：$fromPage' : 'Page: $fromPage');
  return Uri(
    scheme: 'mailto',
    path: feedbackSupportEmail,
    queryParameters: {'subject': subject, 'body': body.toString()},
  );
}

class FaqEntry {
  final String questionZh;
  final String answerZh;
  final String questionEn;
  final String answerEn;
  const FaqEntry(
    this.questionZh,
    this.answerZh,
    this.questionEn,
    this.answerEn,
  );
}

/// The five support FAQs. Blank-value wording is explanation only,
/// never a selling point (GY copy rule 2026-12-25).
const feedbackFaqs = <FaqEntry>[
  FaqEntry(
    '条码扫不到 / 找不到这个食物怎么办？',
    '先按名称搜（中/西/英都可以）。还找不到时，可以粘贴包装标签文本导入，'
        '或在添加页自建食物、填每 100g 的营养数值。条码库来自公开数据库，'
        '缺失不代表食物不能记。',
    'Barcode not found — what now?',
    'Search by name first (Chinese, Spanish, or English). If it is still '
        'missing, paste the package label text to import it, or create a '
        'custom food with per-100g values. The barcode database is public '
        'and incomplete; a missing barcode does not block logging.',
  ),
  FaqEntry(
    '估算的数字不对，怎么改？',
    '在日记里点开这条记录可以改份量；营养数值本身不对时，删掉重加，'
        '并在食物详情里用「补充营养信息」按包装标签填实测值。'
        '带「估算」标注的量不进实测判定，改成标签值后按实测算。',
    'An estimated number is wrong. How do I fix it?',
    'Open the entry in Diary to change the portion. If the nutrient '
        'values themselves are wrong, delete and re-add it, using '
        '"add nutrition info" on the food page to enter label values. '
        'Amounts labelled as estimates stay out of measured verdicts; '
        'label values count as measured.',
  ),
  FaqEntry(
    '预算数字是怎么来的？为什么和别处不一样？',
    '预算按 EFSA 参考值优先，没有 EFSA 值的用 IOM / WHO / DRI，'
        '每行都标注来源；还会按你的年龄、性别、体重和活动量换算。'
        '没有官方参考值的营养素只显示量、不给判定，相关位置会留空——'
        '这是口径说明，不是功能宣传。点任意一行可看计算说明。',
    'Where do the budget numbers come from?',
    'Budgets use EFSA reference values first, then IOM / WHO / DRI, '
        'with the source labelled on each row, adjusted for your age, '
        'sex, weight, and activity. Nutrients without an official '
        'reference show an amount only, with no verdict, and those '
        'spots are left blank — that is a methodology note, not a '
        'feature claim. Tap any row for the calculation notes.',
  ),
  FaqEntry(
    '没记录的日子（空日）在报告里算不算？',
    '趋势图里空日显示为空柱、不按 0 摄入画点。周预算按整周算：'
        '空日没有记录就按 0 计入周总量，分母仍是整周——'
        '所以漏记会让周判定偏低，补记后会自动重算。',
    'Do empty (unlogged) days count in reports?',
    'In trend charts an empty day is a blank bar, not a zero point. '
        'Weekly budgets cover the full week: an unlogged day adds 0 to '
        'the weekly total while the denominator stays a full week, so '
        'missed logging lowers the weekly verdict until you backfill.',
  ),
  FaqEntry(
    '换手机了，数据怎么搬？',
    '本应用没有账号、不上云。旧手机在「设置 → 导出 / 导入全部数据」'
        '导出 JSON 备份文件，新手机装好后在同一入口导入即可。'
        '卸载或换机前务必先导出，删掉应用后本机数据无法找回。',
    'How do I move to a new phone?',
    'There is no account and no cloud sync. On the old phone use '
        'Settings → Export / import all data to save the JSON backup, '
        'then import it from the same place on the new phone. Export '
        'before uninstalling or switching — local data cannot be '
        'recovered afterwards.',
  ),
];

class FeedbackScreen extends StatefulWidget {
  /// Where the user opened feedback from; included in the email.
  final String fromPage;

  const FeedbackScreen({super.key, this.fromPage = '设置'});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  FeedbackCategory _category = FeedbackCategory.bug;
  final _messageController = TextEditingController();
  String _appVersion = 'unknown';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform().timeout(
        const Duration(seconds: 3),
      );
      if (!mounted) return;
      setState(
        () => _appVersion =
            'BUILD ${AppConst.buildTag} (${info.version}+${info.buildNumber})',
      );
    } catch (_) {
      // Version is a nice-to-have in the email, never a blocker.
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _send(bool isZh) async {
    final uri = buildFeedbackMailto(
      category: _category,
      message: _messageController.text,
      appVersion: _appVersion,
      fromPage: widget.fromPage,
      isZh: isZh,
    );
    final opened = await tryLaunchExternalUrl(
      uri.toString(),
      mode: LaunchMode.platformDefault,
    );
    if (opened || !mounted) return;
    // No mail app: copy everything so the feedback is not lost.
    await Clipboard.setData(
      ClipboardData(
        text:
            '$feedbackSupportEmail\n\n${_messageController.text.trim()}\n'
            '---\n${isZh ? '版本' : 'Version'}: $_appVersion\n'
            '${isZh ? '页面' : 'Page'}: ${widget.fromPage}',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isZh
              ? '打不开邮件应用，已复制反馈内容，请发到 $feedbackSupportEmail'
              : 'No mail app opened. Feedback copied — please send it to '
                    '$feedbackSupportEmail',
        ),
        duration: const Duration(seconds: 6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(isZh ? '反馈与帮助' : 'Feedback & help')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(
            isZh ? '反馈分类' : 'Category',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            identifier: 'feedback-category',
            child: Wrap(
              spacing: 8,
              children: [
                for (final c in FeedbackCategory.values)
                  ChoiceChip(
                    label: Text(isZh ? c.labelZh : c.labelEn),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Semantics(
            identifier: 'feedback-message',
            child: TextField(
              controller: _messageController,
              minLines: 4,
              maxLines: 8,
              decoration: InputDecoration(
                labelText: isZh ? '描述一下（可选）' : 'Describe it (optional)',
                hintText: isZh
                    ? '比如：扫某个条码没结果；某食物钠含量不对…'
                    : 'e.g. a barcode with no result; wrong sodium value…',
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isZh
                ? '发送时会自动带上：分类、版本 $_appVersion、页面「${widget.fromPage}」。'
                : 'The email automatically includes the category, version '
                      '$_appVersion, and page "${widget.fromPage}".',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Semantics(
            identifier: 'feedback-send-email',
            child: FilledButton.icon(
              icon: const Icon(Icons.mail_rounded),
              label: Text(
                isZh
                    ? '发邮件到 $feedbackSupportEmail'
                    : 'Email $feedbackSupportEmail',
              ),
              onPressed: () => _send(isZh),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            isZh ? '常见问题' : 'FAQ',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          for (final faq in feedbackFaqs)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                title: Text(
                  isZh ? faq.questionZh : faq.questionEn,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      isZh ? faq.answerZh : faq.answerEn,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
