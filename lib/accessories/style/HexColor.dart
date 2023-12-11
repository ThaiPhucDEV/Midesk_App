import 'package:flutter/material.dart';

extension ColorExtension on String {
  HexToColor() {
    var hexString = this;
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }
}

class ColorHex {
  static const String kAppBar = '#69BC86';
  static const String kColorTheme = '#69BC86';
  static const String kName = '#69BC86';
  static const String kBorderComment = '#B9B9B9';
  static const String kColorCommentPublic = '#FFFAED';
  static const String kBackgroundNote = '#FFFAED';
  static const String kTitle = '#000000';
  static const String kSubtitle = '#818181';
  static const String kName_customer = '#69BC86';
  static const String kChanel_zalo = '#03A9F4';
  static const String kStatus = '#FFC122';
  static const String kPriority = '#FF3C3C';
  static const String kComment = '#100F0F';
  static const String kColorBorderLine = '#E4E4E4';
  static const String kBackgroundChat = '#E2E9F1';
}

// import 'package:flutter/material.dart';

/// - Color(`0xFF1768B2`)

const Color kAppBar = Color(0xFF69BC86);
const Color kThemeApp = Color(0xFF69BC86);
const Color kSnackbar = Color.fromARGB(255, 150, 149, 149);
const Color kThemeApp1 = Color(0x555555);

const Color kColorCommentPublic = Color(0xFFFFFAED);
const Color kBorderComment = Color(0xFFB9B9B9);
const Color kDateTime = Color(0xFF9E9E9E);
const Color kBackGroundItemMerge = Color(0xFFC1C000);

const Color kSearchResult = Color.fromARGB(255, 148, 148, 147);

const Color kNewStatus = Color(0xFFB9B811);
const Color kOpenStatus = Color(0xFFC80000);
const Color kPendingStatus = Color(0xFF15BDE9);
const Color kSolvedStatus = Colors.grey;

const Color kUrgentPriority = Color(0xFFF83636);
const Color kHighPriority = Color(0xFFC8342A);
const Color kNormalPriority = Color(0xFF65CC14);
const Color kLowPriority = Color(0xFF9715E7);

const Color Kfacebook = Color(0xFF15BDE9);
const Color KZalo = Color(0xFF03A9F4);
const Color KVoice = Color(0xFF65CC14);
const Color KWeb = Color(0xFF78B569);
const Color KEmail = Color(0xFFC27BA0);
const Color KAPI = Color(0xFFDAC3F7);
const Color KOther = Color.fromARGB(255, 78, 123, 206);

const Color kMideskTag = Color(0xFFBCF2C5);
const Color kMiCXMTag = Color(0xFFB85BEA);
const Color kMiPBXTag = Color(0xFF239574);
const Color kMisscallTag = Color(0xFFBE25B6);

const Color kF4F4F4 = Color(0xFFF4F4F4);
const Color kF0F0F0 = Color(0xFFF0F0F0);
const Color kF3F3F3 = Color(0xFFF3F3F3);
const Color kCFCFCF = Color(0xFFCFCFCF);
const Color kE7E7E7 = Color(0xFFE7E7E7);
const Color kEFEFEF = Color(0xFFEFEFEF);
const Color k242424 = Color(0xFF242424);
const Color k009C50 = Color(0xFF009C50);
const Color k9E9E9E = Color(0xFF9E9E9E);
const Color k03A9F4 = Color(0xFF03A9F4);
const Color k3FFF3C = Color(0xFF3FFF3C);
const Color kD9D9D9 = Color(0xFFD9D9D9);
const Color kEBEBEB = Color(0xFFEBEBEB);
const Color kC3C3C3 = Color(0xFFC3C3C3);
const Color kF6F6F6 = Color(0xFFF6F6F6);

const Color kBackGroundItemLink = Color(0xFFD0D0D0);
const Color kBackGroundParentChild = Color(0xFFF4F4F4);
const Color kColorBorderLine = Color(0xFFE4E4E4);

/// - Color(`0xFF6FC859`)
const kGreenColor = Color(0xFF6FC859);

const kYellowColor = Color(0xFFFFD600);

const kSecondYellowColor = Color(0xFFFFE350);

const kThirdYellowColor = Color(0xFFFFEC86);

const kJoinedButtonColor = Color(0xFFBCE64B);

const kTagColor = Color(0xFF5BD8DE);

const kBlueBellColor = Color(0xFFA09ABC);

const kTagNormal = Color(0xFFF5F3F5);

const kTagLavender = Color(0xFFD5CFE1);

const kBtnOrange = Color(0xFFFF6600);

const kBlackColor = Color(0xFF000000);

const kTextColor = Color(0xFF000000);

const kUpRankColor = Color(0xFF78B569);

const kDownRankColor = Color(0xFFFF698D);

const kGreyTextColor = Color(0xFF747474);

/// - Color(`0xFFACACAC`)
const kTextDisableColor = Color(0xFFACACAC);

const kAnnouncementCardColor = Color(0xFF5785CA);

/// - Color(`0xFFD0D0D0`)
const kGreyLineColor = Color(0xFFD0D0D0);

const kUnreadNotiColor = Color(0xFFDEEDFF);

/// - Color(`0xFFF1F1F1`)
const kBackgroundColor = Color(0xFFF1F1F1);

/// - Color(`0xFFFFFFFF`)
const kWhiteColor = Color(0xFFFFFFFF);

const kMenuItemColor = Color(0xFF737373);

const kHeavyGreenColor = Color(0xFF2F8980);

const kBlueColor = Color(0xFF0084C6);

const kDarkTurquoiseColor = Color(0xFF5BD8DE);

const kBlueBellText = Color(0xFFA09ABC);

const kHeavyBlueColor = Color(0xFF45818E);

const kPurpleColor = Color(0xFFC27BA0);

const kQuickReplyColor = Color(0xFFa6e7ff);

const kGreenActiveColor = Color(0xFF0DDD3B);

const kRedColor = Color(0xFFEE2A2A);

const kErrorColor = Color(0xFFDA5F4F);

const kredAccent = Color(0xFFFF5252);

const kCaseManagementColor = Color(0xFFC7DEEC);

const kAppleBlackColor = Color(0xFF1C1C1C);

const kGoogleRedColor = Color(0xFFDA5F4F);

const kIndicatorColor = Color(0xFF963FDA);

const kIndicatorLightColor = Color(0xFFA65CE0);

const kFacebookRedColor = Color(0xFF37528C);

const kFacebookBlueColor = Color(0xFF37528C);

// const kFacebookRedColor = const Color(0xFF37528C);

const kLinkedInColor = Color(0xFF0577B5);

const kEndGradient = Color(0xFF40DCED);

const kStartGradient = Color(0xFF177BD7);

const kCaseQueueStatus = Color(0xFFDA5F4F);

const kCaseUnreadStatus = Color(0xFFDA5F4F);

const kGreyText = Color(0xFF747474);

const kCaseActiveStatus = Color(0xFFF4DD65);

const kBlueSuperLight = Color(0xFFECF7FE);

// const kLightBlue = const Color(0xFF389e89);

// const kLightBlueTab = const Color(0xFF31B9E5);

const kRedButtonColor = Color(0xFFF37D7F);

const kDisableButtonColor = Color(0xFFaeaeae);

const kShadowGreyColor = Color(0xFFd3d3d3);

const kGreyLightMiaColor = Color(0xFFF7F7F7);

const kSuperBlueLight = Color(0xFFF5F6FF);

const kInspectorSlotLight = Color(0xFFDAC3F7);

const kLightInspectorSlotPercent = Color(0xFFEEEFF8);

const kPlaceColor = Color(0xFF747474);

const kFullScreenBgColor = Color(0xFF343434);

const kTitleDialog = Color(0xFFFFFFFF);

const kUserName = Color(0xFFEC5E57);

const kThemeGreen = Color(0xFFBCE64B);

const kThemeRed = Color(0xFFEE5E3F);

const kThemeTabRed = Color(0xFFEE5E3F);

const kThemeTabDisable = Color(0xFFB3B3B3);

const kThemeBlack = Color(0xFF000000);

const klOrange = Color(0xFFEC7257);

const kBronzeColor = Color(0xFFCD7f32);

const kGoldColor = Color(0xFFffd700);

const kPlatColor = Color(0xFFe5e4e2);

const kGradientPurple = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [Color(0xFFCC2B5E), Color(0xFF753A88)]);

const kGradientPink = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [Color(0xFFEE515D), Color(0xFFEF98A5)]);

const kGradientYellow = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [Color(0xFFF9DB6A), Color(0xFFF3A65D)]);

const kGradientGrey = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [Color(0xFFEBEBEB), Color(0xFFEBEBEB)]);

const kGradientBlue = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [Color(0xFF1C70F0), Color(0xFF57A9F7)]);

const kGradientDeepBlue = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [Color(0xFF2B32B2), Color(0xFF1488CC)]);

const kShimmerDarkColor = LinearGradient(
  colors: [
    Color(0xFF656871),
    Color(0xFF888b94),
    Color(0xFF656871),
    // Color(0xFF242424),
    Color(0xFF656871),
  ],
  stops: [
    0.0,
    0.2,
    0.4,
    1,
  ],
  begin: Alignment(-2.4, -0.2),
  end: Alignment(2.4, 0.2),
  tileMode: TileMode.clamp,
);
