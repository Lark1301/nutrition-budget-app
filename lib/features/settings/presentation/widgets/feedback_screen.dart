import 'package:opennutritracker/core/l10n/ui_text.dart';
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
  bug('功能问题', '功能問題', 'Algo no funciona', 'Something is broken'),
  dataError('数据错误', '資料錯誤', 'Datos incorrectos', 'Wrong data'),
  suggestion('建议', '建議', 'Sugerencia', 'Suggestion'),
  other('其他', '其他', 'Otro', 'Other');

  final String labelZh;
  final String labelHant;
  final String labelEs;
  final String labelEn;
  const FeedbackCategory(
    this.labelZh,
    this.labelHant,
    this.labelEs,
    this.labelEn,
  );

  String label(Locale locale) =>
      uiText(locale, zh: labelZh, hant: labelHant, es: labelEs, en: labelEn);
}

/// Builds the mailto URI. Pure and unit-tested: subject carries the
/// category, body carries version/page so support can reproduce.
Uri buildFeedbackMailto({
  required FeedbackCategory category,
  required String message,
  required String appVersion,
  required String fromPage,
  required Locale locale,
}) {
  final subject = uiText(
    locale,
    zh: 'NutriTier 反馈：${category.labelZh}',
    hant: 'NutriTier 回饋：${category.labelHant}',
    es: 'NutriTier comentarios: ${category.labelEs}',
    en: 'NutriTier feedback: ${category.labelEn}',
  );
  final body = StringBuffer()
    ..writeln(message.trim())
    ..writeln()
    ..writeln('---')
    ..writeln(
      uiText(
        locale,
        zh: '分类：${category.labelZh}',
        hant: '分類：${category.labelHant}',
        es: 'Categoría: ${category.labelEs}',
        en: 'Category: ${category.labelEn}',
      ),
    )
    ..writeln(
      uiText(
        locale,
        zh: '版本：$appVersion',
        hant: '版本：$appVersion',
        es: 'Versión: $appVersion',
        en: 'Version: $appVersion',
      ),
    )
    ..writeln(
      uiText(
        locale,
        zh: '页面：$fromPage',
        hant: '頁面：$fromPage',
        es: 'Página: $fromPage',
        en: 'Page: $fromPage',
      ),
    );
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
  final String questionEs;
  final String answerEs;
  final String questionHant;
  final String answerHant;
  const FaqEntry(
    this.questionZh,
    this.answerZh,
    this.questionEn,
    this.answerEn, {
    required this.questionEs,
    required this.answerEs,
    required this.questionHant,
    required this.answerHant,
  });

  String question(Locale locale) => uiText(
    locale,
    zh: questionZh,
    hant: questionHant,
    es: questionEs,
    en: questionEn,
  );

  String answer(Locale locale) => uiText(
    locale,
    zh: answerZh,
    hant: answerHant,
    es: answerEs,
    en: answerEn,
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
    questionEs:
        'No se encuentra el código de barras / este alimento, ¿qué hago?',
    answerEs:
        'Busca primero por nombre (chino, español o inglés). Si sigue sin aparecer, pega el texto de la etiqueta del envase para importarlo, o crea un alimento personalizado con valores por 100 g. La base de códigos de barras es pública e incompleta; que falte un código no impide registrar.',
    questionHant: '掃不到條碼 / 找不到這個食物怎麼辦？',
    answerHant:
        '先按名稱搜（中/西/英都可以）。還找不到時，可以貼上包裝標籤文字匯入，或在新增頁自建食物、填每 100g 的營養數值。條碼庫來自公開資料庫，缺失不代表食物不能記。',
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
    questionEs: 'Un número estimado está mal, ¿cómo lo corrijo?',
    answerEs:
        'Abre el registro en el diario para cambiar la porción. Si los valores nutricionales están mal, bórralo y vuelve a añadirlo, usando «añadir información nutricional» en la página del alimento para introducir los valores de la etiqueta. Las cantidades marcadas como estimadas no entran en el juicio medido; los valores de etiqueta cuentan como medidos.',
    questionHant: '估算的數字不對，怎麼改？',
    answerHant:
        '在日記裡點開這條記錄可以改份量；營養數值本身不對時，刪掉重加，並在食物詳情裡用「補充營養資訊」按包裝標籤填實測值。帶「估算」標註的量不進實測判定，改成標籤值後按實測算。',
  ),
  FaqEntry(
    '守线数字是怎么来的？为什么和别处不一样？',
    '守线按 EFSA 参考值优先，没有 EFSA 值的用 IOM / WHO / DRI，'
        '每行都标注来源；还会按你的年龄、性别、体重和活动量换算。'
        '没有官方参考值的营养素只显示量、不给判定，相关位置会留空——'
        '这是口径说明，不是功能宣传。点任意一行可看计算说明。',
    'Where do the limit numbers come from?',
    'Limits use EFSA reference values first, then IOM / WHO / DRI, '
        'with the source labelled on each row, adjusted for your age, '
        'sex, weight, and activity. Nutrients without an official '
        'reference show an amount only, with no verdict, and those '
        'spots are left blank — that is a methodology note, not a '
        'feature claim. Tap any row for the calculation notes.',
    questionEs:
        '¿De dónde salen los números de límites? ¿Por qué difieren de otros sitios?',
    answerEs:
        'Los límites usan primero valores de referencia de la EFSA; sin valor EFSA, IOM / WHO / DRI, con la fuente indicada en cada fila, ajustados por tu edad, sexo, peso y actividad. Los nutrientes sin referencia oficial solo muestran la cantidad, sin juicio, y esos huecos quedan en blanco: es una nota de método, no una afirmación comercial. Toca cualquier fila para ver las notas de cálculo.',
    questionHant: '守線數字是怎麼來的？為什麼和別處不一樣？',
    answerHant:
        '守線按 EFSA 參考值優先，沒有 EFSA 值的用 IOM / WHO / DRI，每行都標註來源；還會按你的年齡、性別、體重和活動量換算。沒有官方參考值的營養素只顯示量、不給判定，相關位置會留空——這是口徑說明，不是功能宣傳。點任意一行可看計算說明。',
  ),
  FaqEntry(
    '没记录的日子（空日）在报告里算不算？',
    '趋势图里空日显示为空柱、不按 0 摄入画点。周守线按整周算：'
        '空日没有记录就按 0 计入周总量，分母仍是整周——'
        '所以漏记会让周判定偏低，补记后会自动重算。',
    'Do empty (unlogged) days count in reports?',
    'In trend charts an empty day is a blank bar, not a zero point. '
        'Weekly limits cover the full week: an unlogged day adds 0 to '
        'the weekly total while the denominator stays a full week, so '
        'missed logging lowers the weekly verdict until you backfill.',
    questionEs: '¿Los días sin registro (vacíos) cuentan en los informes?',
    answerEs:
        'En los gráficos de tendencia un día vacío es una barra en blanco, no un cero. Los límites semanales cubren la semana completa: un día sin registro suma 0 al total semanal y el denominador sigue siendo la semana entera, así que olvidar registrar baja el juicio semanal hasta que lo completes.',
    questionHant: '沒記錄的日子（空日）在報告裡算不算？',
    answerHant:
        '趨勢圖裡空日顯示為空柱、不按 0 攝入畫點。週守線按整週算：空日沒有記錄就按 0 計入週總量，分母仍是整週——所以漏記會讓週判定偏低，補記後會自動重算。',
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
    questionEs: 'Cambié de teléfono, ¿cómo muevo mis datos?',
    answerEs:
        'No hay cuenta ni nube. En el teléfono antiguo usa Ajustes → Exportar / importar todos los datos para guardar el archivo JSON de copia, e impórtalo desde el mismo sitio en el teléfono nuevo. Exporta antes de desinstalar o cambiar: los datos locales no se pueden recuperar después.',
    questionHant: '換手機了，資料怎麼搬？',
    answerHant:
        '本應用沒有帳號、不上雲。舊手機在「設定 → 匯出 / 匯入全部資料」匯出 JSON 備份檔，新手機裝好後在同一入口匯入即可。解除安裝或換機前務必先匯出，刪掉應用後本機資料無法找回。',
  ),
];

class FeedbackScreen extends StatefulWidget {
  /// Where the user opened feedback from; included in the email.
  final String fromPage;

  const FeedbackScreen({super.key, this.fromPage = 'Settings'});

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

  Future<void> _send(Locale locale) async {
    final uri = buildFeedbackMailto(
      category: _category,
      message: _messageController.text,
      appVersion: _appVersion,
      fromPage: widget.fromPage,
      locale: locale,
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
            '---\n${uiText(locale, zh: '版本', hant: '版本', es: 'Versión', en: 'Version')}: $_appVersion\n'
            '${uiText(locale, zh: '页面', hant: '頁面', es: 'Página', en: 'Page')}: ${widget.fromPage}',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          uiText(
            locale,
            zh: '打不开邮件应用，已复制反馈内容，请发到 $feedbackSupportEmail',
            hant: '打不開郵件應用，已複製回饋內容，請寄到 $feedbackSupportEmail',
            es: 'No se abrió ninguna app de correo. Comentarios copiados: envíalos a $feedbackSupportEmail',
            en: 'No mail app opened. Feedback copied — please send it to $feedbackSupportEmail',
          ),
        ),
        duration: const Duration(seconds: 6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          uiText(
            locale,
            zh: '反馈与帮助',
            hant: '回饋與幫助',
            es: 'Comentarios y ayuda',
            en: 'Feedback & help',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(
            uiText(
              locale,
              zh: '反馈分类',
              hant: '回饋分類',
              es: 'Categoría',
              en: 'Category',
            ),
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
                    label: Text(c.label(locale)),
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
                labelText: uiText(
                  locale,
                  zh: '描述一下（可选）',
                  hant: '描述一下（可選）',
                  es: 'Descríbelo (opcional)',
                  en: 'Describe it (optional)',
                ),
                hintText: uiText(
                  locale,
                  zh: '比如：扫某个条码没结果；某食物钠含量不对…',
                  hant: '比如：掃某個條碼沒結果；某食物鈉含量不對…',
                  es: 'p. ej., un código de barras sin resultado; un valor de sodio incorrecto…',
                  en: 'e.g. a barcode with no result; wrong sodium value…',
                ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            uiText(
              locale,
              zh: '发送时会自动带上：分类、版本 $_appVersion、页面「${widget.fromPage}」。',
              hant: '傳送時會自動帶上：分類、版本 $_appVersion、頁面「${widget.fromPage}」。',
              es: 'El correo incluye automáticamente la categoría, la versión $_appVersion y la página «${widget.fromPage}».',
              en: 'The email automatically includes the category, version $_appVersion, and page "${widget.fromPage}".',
            ),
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
                uiText(
                  locale,
                  zh: '发邮件到 $feedbackSupportEmail',
                  hant: '寄郵件到 $feedbackSupportEmail',
                  es: 'Enviar correo a $feedbackSupportEmail',
                  en: 'Email $feedbackSupportEmail',
                ),
              ),
              onPressed: () => _send(locale),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            uiText(
              locale,
              zh: '常见问题',
              hant: '常見問題',
              es: 'Preguntas frecuentes',
              en: 'FAQ',
            ),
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
                  faq.question(locale),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      faq.answer(locale),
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
