import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:package_info_plus/package_info_plus.dart';

class AppConst {
  static const userAgentAppName = "NutriTier";

  /// Release BUILD stamp shown to users (feedback screen) so a
  /// report names the exact web/native batch, not just the store
  /// version. Mirror of `web/index.html` `var BUILD` and
  /// `panelComputeBuildTag`; bump all three together per release.
  /// The batch stays 20261227-17; the `.fix18` suffix (includes fix16) only marks
  /// the in-batch residual-fix build so feedback/verification can
  /// tell it apart from the first 17 build (audit-20261227-17
  /// residual item 6). Display/cache stamp only — no version,
  /// storage or record-format change rides on it.
  static const buildTag = "20261227-17.fix26.76";
  static const platformNameAndroid = "Android";
  static const platformNameIOS = "iOS";
  static const reportErrorEmail = "zgy2544@gmail.com";
  static const sourceCodeUrl =
      "https://github.com/Lark1301/nutrition-budget-app";

  // Support page links (#1536). Every one opens outside the app.
  static const appStoreUrl = "https://apps.apple.com/app/id6851386628";

  /// The App Store's write-a-review form. iOS only: Play has no documented
  /// review-form link, so Android opens [playStoreUrl] instead (#1531).
  static const appStoreReviewUrl = "$appStoreUrl?action=write-review";
  static const playStoreUrl =
      "https://play.google.com/store/apps/details?id=io.github.lark1301.nutritier";
  static const translateUrl =
      "https://github.com/Lark1301/nutrition-budget-app";
  static const newIssueUrl = "$sourceCodeUrl/issues/new/choose";
  static const contributingUrl = "$sourceCodeUrl/blob/main/CONTRIBUTING.md";

  static Future<String> getVersionNumber() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }

  static String getPlatformName() {
    if (kIsWeb) {
      return "Web";
    } else if (Platform.isAndroid) {
      return platformNameAndroid;
    } else if (Platform.isIOS) {
      return platformNameIOS;
    } else {
      return "";
    }
  }

  static Future<String> getUserAgentString() async {
    final versionNumber = await getVersionNumber();
    final platformVersion = getPlatformName();
    return '$userAgentAppName - $platformVersion - Version $versionNumber - $sourceCodeUrl';
  }
}
