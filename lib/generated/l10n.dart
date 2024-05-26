// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(_current != null,
        'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.');
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(instance != null,
        'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?');
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `HairBe`
  String get title {
    return Intl.message(
      'HairBe',
      name: 'title',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get cancelButton {
    return Intl.message(
      'Cancel',
      name: 'cancelButton',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get settingsButton {
    return Intl.message(
      'Settings',
      name: 'settingsButton',
      desc: '',
      args: [],
    );
  }

  /// `OK`
  String get confirmButton {
    return Intl.message(
      'OK',
      name: 'confirmButton',
      desc: '',
      args: [],
    );
  }

  /// `No,Thanks`
  String get updateLaterButton {
    return Intl.message(
      'No,Thanks',
      name: 'updateLaterButton',
      desc: '',
      args: [],
    );
  }

  /// `Update`
  String get getUpdateButton {
    return Intl.message(
      'Update',
      name: 'getUpdateButton',
      desc: '',
      args: [],
    );
  }

  /// `Go back`
  String get goBackButton {
    return Intl.message(
      'Go back',
      name: 'goBackButton',
      desc: '',
      args: [],
    );
  }

  /// `Save`
  String get saveButton {
    return Intl.message(
      'Save',
      name: 'saveButton',
      desc: '',
      args: [],
    );
  }

  /// `Share`
  String get shareButton {
    return Intl.message(
      'Share',
      name: 'shareButton',
      desc: '',
      args: [],
    );
  }

  /// `Yes`
  String get yesButton {
    return Intl.message(
      'Yes',
      name: 'yesButton',
      desc: '',
      args: [],
    );
  }

  /// `No`
  String get noButton {
    return Intl.message(
      'No',
      name: 'noButton',
      desc: '',
      args: [],
    );
  }

  /// `Next`
  String get nextButton {
    return Intl.message(
      'Next',
      name: 'nextButton',
      desc: '',
      args: [],
    );
  }

  /// `Close`
  String get closeButton {
    return Intl.message(
      'Close',
      name: 'closeButton',
      desc: '',
      args: [],
    );
  }

  /// `Go back home screen`
  String get homeButton {
    return Intl.message(
      'Go back home screen',
      name: 'homeButton',
      desc: '',
      args: [],
    );
  }

  /// `Contact Us with KakaoTalk`
  String get contactUsButton {
    return Intl.message(
      'Contact Us with KakaoTalk',
      name: 'contactUsButton',
      desc: '',
      args: [],
    );
  }

  /// `Ignore and create a new one`
  String get ignorePastImgButton {
    return Intl.message(
      'Ignore and create a new one',
      name: 'ignorePastImgButton',
      desc: '',
      args: [],
    );
  }

  /// `Don't show up for a week`
  String get weekNoShowMsg {
    return Intl.message(
      'Don\'t show up for a week',
      name: 'weekNoShowMsg',
      desc: '',
      args: [],
    );
  }

  /// `an error has occurred`
  String get errorMsg {
    return Intl.message(
      'an error has occurred',
      name: 'errorMsg',
      desc: '',
      args: [],
    );
  }

  /// `An error occurred while initializing the app`
  String get errorMsgInitializeApp {
    return Intl.message(
      'An error occurred while initializing the app',
      name: 'errorMsgInitializeApp',
      desc: '',
      args: [],
    );
  }

  /// `An error has occurred in the server`
  String get errorMsgServerDefault {
    return Intl.message(
      'An error has occurred in the server',
      name: 'errorMsgServerDefault',
      desc: '',
      args: [],
    );
  }

  /// `issue with the privacy policy page`
  String get errorMsgPrivacy {
    return Intl.message(
      'issue with the privacy policy page',
      name: 'errorMsgPrivacy',
      desc: '',
      args: [],
    );
  }

  /// `error occurred\nwhile going to the Kakao Talk channel.`
  String get errorMsgKakaoTalk {
    return Intl.message(
      'error occurred\nwhile going to the Kakao Talk channel.',
      name: 'errorMsgKakaoTalk',
      desc: '',
      args: [],
    );
  }

  /// `error occurred\nduring the user verification.`
  String get errorMsgLogin {
    return Intl.message(
      'error occurred\nduring the user verification.',
      name: 'errorMsgLogin',
      desc: '',
      args: [],
    );
  }

  /// `There is an error\nin the user information.`
  String get errorMsgUser {
    return Intl.message(
      'There is an error\nin the user information.',
      name: 'errorMsgUser',
      desc: '',
      args: [],
    );
  }

  /// `issue with the storage space`
  String get errorMsgStorage {
    return Intl.message(
      'issue with the storage space',
      name: 'errorMsgStorage',
      desc: '',
      args: [],
    );
  }

  /// `Image loading has failed`
  String get errorMsgImageLoading {
    return Intl.message(
      'Image loading has failed',
      name: 'errorMsgImageLoading',
      desc: '',
      args: [],
    );
  }

  /// `An error occurred during image processing`
  String get errorMsgImageProcess {
    return Intl.message(
      'An error occurred during image processing',
      name: 'errorMsgImageProcess',
      desc: '',
      args: [],
    );
  }

  /// `We couldn't load the image\ndue to a server error.\nPlease regenerate the image`
  String get errorMsgImageServer {
    return Intl.message(
      'We couldn\'t load the image\ndue to a server error.\nPlease regenerate the image',
      name: 'errorMsgImageServer',
      desc: '',
      args: [],
    );
  }

  /// `An error occurred during image cropping.`
  String get errorMsgImageCrop {
    return Intl.message(
      'An error occurred during image cropping.',
      name: 'errorMsgImageCrop',
      desc: '',
      args: [],
    );
  }

  /// `There is no camera available`
  String get errorMsgCamera {
    return Intl.message(
      'There is no camera available',
      name: 'errorMsgCamera',
      desc: '',
      args: [],
    );
  }

  /// `An error occurred while taking photo`
  String get errorMsgTakePhoto {
    return Intl.message(
      'An error occurred while taking photo',
      name: 'errorMsgTakePhoto',
      desc: '',
      args: [],
    );
  }

  /// `An issue occurred\nwhile fetching the editor image`
  String get errorMsgEditorServer {
    return Intl.message(
      'An issue occurred\nwhile fetching the editor image',
      name: 'errorMsgEditorServer',
      desc: '',
      args: [],
    );
  }

  /// `Image generation failed.`
  String get errorMsgWaitRankServer {
    return Intl.message(
      'Image generation failed.',
      name: 'errorMsgWaitRankServer',
      desc: '',
      args: [],
    );
  }

  /// `An error occurred while selecting cheek`
  String get errorMsgCheekSelect {
    return Intl.message(
      'An error occurred while selecting cheek',
      name: 'errorMsgCheekSelect',
      desc: '',
      args: [],
    );
  }

  /// `There was an issue during the face shape information input process.\nPlease try again from the beginning.`
  String get errorMsgReportUserInfo {
    return Intl.message(
      'There was an issue during the face shape information input process.\nPlease try again from the beginning.',
      name: 'errorMsgReportUserInfo',
      desc: '',
      args: [],
    );
  }

  /// `The photo shoot was wrong.\nPlease try again from the beginning.`
  String get errorMsgReportCamera {
    return Intl.message(
      'The photo shoot was wrong.\nPlease try again from the beginning.',
      name: 'errorMsgReportCamera',
      desc: '',
      args: [],
    );
  }

  /// `Invalid image.`
  String get errorMsgFace {
    return Intl.message(
      'Invalid image.',
      name: 'errorMsgFace',
      desc: '',
      args: [],
    );
  }

  /// `에디터 서버에\n문제가 발생하였습니다.`
  String get errorMsgAiEditor {
    return Intl.message(
      '에디터 서버에\n문제가 발생하였습니다.',
      name: 'errorMsgAiEditor',
      desc: '',
      args: [],
    );
  }

  /// `Please grant access\nto take photos.`
  String get cameraAccessRightsDesc {
    return Intl.message(
      'Please grant access\nto take photos.',
      name: 'cameraAccessRightsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please grant access\nto the album`
  String get albumAccessRightsDesc {
    return Intl.message(
      'Please grant access\nto the album',
      name: 'albumAccessRightsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please grant access\nto take photos.`
  String get photoSaveAccessRightsDesc {
    return Intl.message(
      'Please grant access\nto take photos.',
      name: 'photoSaveAccessRightsDesc',
      desc: '',
      args: [],
    );
  }

  /// `You need to grant access to storage.`
  String get storageRightsDesc {
    return Intl.message(
      'You need to grant access to storage.',
      name: 'storageRightsDesc',
      desc: '',
      args: [],
    );
  }

  /// `New Version Update`
  String get minUpdateDialogTitle {
    return Intl.message(
      'New Version Update',
      name: 'minUpdateDialogTitle',
      desc: '',
      args: [],
    );
  }

  /// `New Version Available`
  String get latestUpdateDialogTitle {
    return Intl.message(
      'New Version Available',
      name: 'latestUpdateDialogTitle',
      desc: '',
      args: [],
    );
  }

  /// `Something went wrong`
  String get errorDialogTitle {
    return Intl.message(
      'Something went wrong',
      name: 'errorDialogTitle',
      desc: '',
      args: [],
    );
  }

  /// `Due to significant changes, you need to update the app in order to use it.`
  String get minUpdateDialogDesc {
    return Intl.message(
      'Due to significant changes, you need to update the app in order to use it.',
      name: 'minUpdateDialogDesc',
      desc: '',
      args: [],
    );
  }

  /// `Update and discover new features.`
  String get latestUpdateDialogDesc {
    return Intl.message(
      'Update and discover new features.',
      name: 'latestUpdateDialogDesc',
      desc: '',
      args: [],
    );
  }

  /// `Agree to All.`
  String get agreementAllCheck {
    return Intl.message(
      'Agree to All.',
      name: 'agreementAllCheck',
      desc: '',
      args: [],
    );
  }

  /// `Server under maintenance`
  String get serverRepairScreenTitle {
    return Intl.message(
      'Server under maintenance',
      name: 'serverRepairScreenTitle',
      desc: '',
      args: [],
    );
  }

  /// `[Optional] Marketing Push Notification`
  String get marketingAgreementTitle {
    return Intl.message(
      '[Optional] Marketing Push Notification',
      name: 'marketingAgreementTitle',
      desc: '',
      args: [],
    );
  }

  /// `[Required] Privacy Agreement`
  String get privateAgreementTitle {
    return Intl.message(
      '[Required] Privacy Agreement',
      name: 'privateAgreementTitle',
      desc: '',
      args: [],
    );
  }

  /// `AI Hair Editor`
  String get aiHairEditor {
    return Intl.message(
      'AI Hair Editor',
      name: 'aiHairEditor',
      desc: '',
      args: [],
    );
  }

  /// `Through the AI hairstyle editor,\nfind a style that works for you!`
  String get aiHairEditorDescription {
    return Intl.message(
      'Through the AI hairstyle editor,\nfind a style that works for you!',
      name: 'aiHairEditorDescription',
      desc: '',
      args: [],
    );
  }

  /// `Create My Face Report`
  String get faceReportButton {
    return Intl.message(
      'Create My Face Report',
      name: 'faceReportButton',
      desc: '',
      args: [],
    );
  }

  /// `Check Previous Reports`
  String get faceReportHistoryButton {
    return Intl.message(
      'Check Previous Reports',
      name: 'faceReportHistoryButton',
      desc: '',
      args: [],
    );
  }

  /// `Send user opinion through Kakao Talk.`
  String get reviewButton {
    return Intl.message(
      'Send user opinion through Kakao Talk.',
      name: 'reviewButton',
      desc: '',
      args: [],
    );
  }

  /// `Privacy Policy`
  String get privacyButton {
    return Intl.message(
      'Privacy Policy',
      name: 'privacyButton',
      desc: '',
      args: [],
    );
  }

  /// `Terms of Service`
  String get termsButton {
    return Intl.message(
      'Terms of Service',
      name: 'termsButton',
      desc: '',
      args: [],
    );
  }

  /// `⚡️ Check out your recent styling records!`
  String get getAIImageFromEditorSelect {
    return Intl.message(
      '⚡️ Check out your recent styling records!',
      name: 'getAIImageFromEditorSelect',
      desc: '',
      args: [],
    );
  }

  /// `AI Bangs Generator`
  String get bangCreateButtonTitle {
    return Intl.message(
      'AI Bangs Generator',
      name: 'bangCreateButtonTitle',
      desc: '',
      args: [],
    );
  }

  /// `Full-bangs? Side-bangs? Check out HairBe's AI bangs styling to see which bangs will look good on me!`
  String get bangCreateButtonDesc {
    return Intl.message(
      'Full-bangs? Side-bangs? Check out HairBe\'s AI bangs styling to see which bangs will look good on me!',
      name: 'bangCreateButtonDesc',
      desc: '',
      args: [],
    );
  }

  /// `AI Men's hair Generator`
  String get manCreateButtonTitle {
    return Intl.message(
      'AI Men\'s hair Generator',
      name: 'manCreateButtonTitle',
      desc: '',
      args: [],
    );
  }

  /// `Try a new style through the various Korean men's hair styles offered by HairBe!`
  String get manCreateButtonDesc {
    return Intl.message(
      'Try a new style through the various Korean men\'s hair styles offered by HairBe!',
      name: 'manCreateButtonDesc',
      desc: '',
      args: [],
    );
  }

  /// `AI Women's hair Generator`
  String get lengthCreateButtonTitle {
    return Intl.message(
      'AI Women\'s hair Generator',
      name: 'lengthCreateButtonTitle',
      desc: '',
      args: [],
    );
  }

  /// `Try a new style through the various Korean women's hair styles offered by HairBe!`
  String get lengthCreateButtonDesc {
    return Intl.message(
      'Try a new style through the various Korean women\'s hair styles offered by HairBe!',
      name: 'lengthCreateButtonDesc',
      desc: '',
      args: [],
    );
  }

  /// `Coming Soon`
  String get editorSelectScreenFooterTitle {
    return Intl.message(
      'Coming Soon',
      name: 'editorSelectScreenFooterTitle',
      desc: '',
      args: [],
    );
  }

  /// `We are preparing for a variety of styling experiences, including layered, perms, and coloring!`
  String get editorSelectScreenFooterDesc {
    return Intl.message(
      'We are preparing for a variety of styling experiences, including layered, perms, and coloring!',
      name: 'editorSelectScreenFooterDesc',
      desc: '',
      args: [],
    );
  }

  /// `Release scheduled`
  String get editorSelectorCloseButton {
    return Intl.message(
      'Release scheduled',
      name: 'editorSelectorCloseButton',
      desc: '',
      args: [],
    );
  }

  /// `Camera`
  String get takePhotoButton {
    return Intl.message(
      'Camera',
      name: 'takePhotoButton',
      desc: '',
      args: [],
    );
  }

  /// `Select a photo`
  String get openAlbumButton {
    return Intl.message(
      'Select a photo',
      name: 'openAlbumButton',
      desc: '',
      args: [],
    );
  }

  /// `Crop`
  String get cropScreenTitle {
    return Intl.message(
      'Crop',
      name: 'cropScreenTitle',
      desc: '',
      args: [],
    );
  }

  /// `Crop the photo\nin a 1:1 ratio!`
  String get cropScreenDesc {
    return Intl.message(
      'Crop the photo\nin a 1:1 ratio!',
      name: 'cropScreenDesc',
      desc: '',
      args: [],
    );
  }

  /// `Full`
  String get bangTypeFull {
    return Intl.message(
      'Full',
      name: 'bangTypeFull',
      desc: '',
      args: [],
    );
  }

  /// `See-Through`
  String get bangTypeSeeThrough {
    return Intl.message(
      'See-Through',
      name: 'bangTypeSeeThrough',
      desc: '',
      args: [],
    );
  }

  /// `Side`
  String get bangTypeSide {
    return Intl.message(
      'Side',
      name: 'bangTypeSide',
      desc: '',
      args: [],
    );
  }

  /// `Dandy`
  String get manTypeDandy {
    return Intl.message(
      'Dandy',
      name: 'manTypeDandy',
      desc: '',
      args: [],
    );
  }

  /// `Drop`
  String get manTypeDrop {
    return Intl.message(
      'Drop',
      name: 'manTypeDrop',
      desc: '',
      args: [],
    );
  }

  /// `Pomade`
  String get manTypeFormad {
    return Intl.message(
      'Pomade',
      name: 'manTypeFormad',
      desc: '',
      args: [],
    );
  }

  /// `Guile`
  String get manTypeGuile {
    return Intl.message(
      'Guile',
      name: 'manTypeGuile',
      desc: '',
      args: [],
    );
  }

  /// `Leaf`
  String get manTypeLeaf {
    return Intl.message(
      'Leaf',
      name: 'manTypeLeaf',
      desc: '',
      args: [],
    );
  }

  /// `Long`
  String get manTypeLong {
    return Intl.message(
      'Long',
      name: 'manTypeLong',
      desc: '',
      args: [],
    );
  }

  /// `Swallow-Perm`
  String get manTypeSwallowPerm {
    return Intl.message(
      'Swallow-Perm',
      name: 'manTypeSwallowPerm',
      desc: '',
      args: [],
    );
  }

  /// `Others`
  String get manTypeOther {
    return Intl.message(
      'Others',
      name: 'manTypeOther',
      desc: '',
      args: [],
    );
  }

  /// `A bald head is being created.\nYou cannot leave the page\nwhile it is being created.`
  String get editorScreenBaldLoading {
    return Intl.message(
      'A bald head is being created.\nYou cannot leave the page\nwhile it is being created.',
      name: 'editorScreenBaldLoading',
      desc: '',
      args: [],
    );
  }

  /// `Image loading may take about 15 seconds\nright after installing the app!`
  String get editorScreenFirstLoading {
    return Intl.message(
      'Image loading may take about 15 seconds\nright after installing the app!',
      name: 'editorScreenFirstLoading',
      desc: '',
      args: [],
    );
  }

  /// `Image processing in progress.`
  String get editorScreenLastLoading {
    return Intl.message(
      'Image processing in progress.',
      name: 'editorScreenLastLoading',
      desc: '',
      args: [],
    );
  }

  /// `Image generation in progress.`
  String get imageGenerateLoading {
    return Intl.message(
      'Image generation in progress.',
      name: 'imageGenerateLoading',
      desc: '',
      args: [],
    );
  }

  /// `Almost done!`
  String get imageSaveLoading {
    return Intl.message(
      'Almost done!',
      name: 'imageSaveLoading',
      desc: '',
      args: [],
    );
  }

  /// `BALD`
  String get deleteHairButton {
    return Intl.message(
      'BALD',
      name: 'deleteHairButton',
      desc: '',
      args: [],
    );
  }

  /// `Generate Hair with AI`
  String get editorAIImageButton {
    return Intl.message(
      'Generate Hair with AI',
      name: 'editorAIImageButton',
      desc: '',
      args: [],
    );
  }

  /// `Saved in the album`
  String get saveCompleteMsg {
    return Intl.message(
      'Saved in the album',
      name: 'saveCompleteMsg',
      desc: '',
      args: [],
    );
  }

  /// `Cannot create another image\nwhile creating an image.`
  String get hasProcessingImgMsg {
    return Intl.message(
      'Cannot create another image\nwhile creating an image.',
      name: 'hasProcessingImgMsg',
      desc: '',
      args: [],
    );
  }

  /// `Face Report List`
  String get faceReportHistoryTitle {
    return Intl.message(
      'Face Report List',
      name: 'faceReportHistoryTitle',
      desc: '',
      args: [],
    );
  }

  /// `There is no analysis records 😢\nAnalyze your face shape and\nfind a hair style that suits you!`
  String get faceReportHistoryEmptyDesc {
    return Intl.message(
      'There is no analysis records 😢\nAnalyze your face shape and\nfind a hair style that suits you!',
      name: 'faceReportHistoryEmptyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Do you think your cheekbones\nare usually prominent?`
  String get cheekboneQuestion {
    return Intl.message(
      'Do you think your cheekbones\nare usually prominent?',
      name: 'cheekboneQuestion',
      desc: '',
      args: [],
    );
  }

  /// `OVAL`
  String get chinTypeOval {
    return Intl.message(
      'OVAL',
      name: 'chinTypeOval',
      desc: '',
      args: [],
    );
  }

  /// `ROUND`
  String get chinTypeRound {
    return Intl.message(
      'ROUND',
      name: 'chinTypeRound',
      desc: '',
      args: [],
    );
  }

  /// `TRIANGLE`
  String get chinTypeTriangle {
    return Intl.message(
      'TRIANGLE',
      name: 'chinTypeTriangle',
      desc: '',
      args: [],
    );
  }

  /// `SQUARE`
  String get chinTypeSquare {
    return Intl.message(
      'SQUARE',
      name: 'chinTypeSquare',
      desc: '',
      args: [],
    );
  }

  /// `DIAMOND`
  String get chinTypeDiamond {
    return Intl.message(
      'DIAMOND',
      name: 'chinTypeDiamond',
      desc: '',
      args: [],
    );
  }

  /// `Please choose the chin\nthat most closely resembles your shape.`
  String get chinQuestion {
    return Intl.message(
      'Please choose the chin\nthat most closely resembles your shape.',
      name: 'chinQuestion',
      desc: '',
      args: [],
    );
  }

  /// `Get Face Shape Report`
  String get getReportButton {
    return Intl.message(
      'Get Face Shape Report',
      name: 'getReportButton',
      desc: '',
      args: [],
    );
  }

  /// `Show analyzed face photos`
  String get reportShowAIPhotoButton {
    return Intl.message(
      'Show analyzed face photos',
      name: 'reportShowAIPhotoButton',
      desc: '',
      args: [],
    );
  }

  /// `Share my report`
  String get reportShareReportButton {
    return Intl.message(
      'Share my report',
      name: 'reportShareReportButton',
      desc: '',
      args: [],
    );
  }

  /// `Check Reasons`
  String get reportRecommendReasonButton {
    return Intl.message(
      'Check Reasons',
      name: 'reportRecommendReasonButton',
      desc: '',
      args: [],
    );
  }

  /// `Check Reasons`
  String get reportAvoidReasonButton {
    return Intl.message(
      'Check Reasons',
      name: 'reportAvoidReasonButton',
      desc: '',
      args: [],
    );
  }

  /// `Try recommended hair with AI`
  String get reportGoEditorButton {
    return Intl.message(
      'Try recommended hair with AI',
      name: 'reportGoEditorButton',
      desc: '',
      args: [],
    );
  }

  /// `HairBe's `
  String get reportTitlePrefix {
    return Intl.message(
      'HairBe\'s ',
      name: 'reportTitlePrefix',
      desc: '',
      args: [],
    );
  }

  /// `LENGTH`
  String get reportStyleLength {
    return Intl.message(
      'LENGTH',
      name: 'reportStyleLength',
      desc: '',
      args: [],
    );
  }

  /// `BANGS`
  String get reportStyleBangs {
    return Intl.message(
      'BANGS',
      name: 'reportStyleBangs',
      desc: '',
      args: [],
    );
  }

  /// `LAYERED`
  String get reportStyleLayered {
    return Intl.message(
      'LAYERED',
      name: 'reportStyleLayered',
      desc: '',
      args: [],
    );
  }

  /// `PERM`
  String get reportStylePerm {
    return Intl.message(
      'PERM',
      name: 'reportStylePerm',
      desc: '',
      args: [],
    );
  }

  /// `HairBe's result photo`
  String get reportPhotoDialogTitle {
    return Intl.message(
      'HairBe\'s result photo',
      name: 'reportPhotoDialogTitle',
      desc: '',
      args: [],
    );
  }

  /// `Man's face shape report\nis still in preparation.\nShould we continue?`
  String get reportInitDialogTitle {
    return Intl.message(
      'Man\'s face shape report\nis still in preparation.\nShould we continue?',
      name: 'reportInitDialogTitle',
      desc: '',
      args: [],
    );
  }

  /// `You can remove existing hair\nthrough the button\non the left.`
  String get editorDialogFirst {
    return Intl.message(
      'You can remove existing hair\nthrough the button\non the left.',
      name: 'editorDialogFirst',
      desc: '',
      args: [],
    );
  }

  /// `The cleaner the background,\nthe more neatly it will be removed.`
  String get editorDialogSecond {
    return Intl.message(
      'The cleaner the background,\nthe more neatly it will be removed.',
      name: 'editorDialogSecond',
      desc: '',
      args: [],
    );
  }

  /// `Hair coming down below the eyes\nmay not be erased.`
  String get editorDialogThird {
    return Intl.message(
      'Hair coming down below the eyes\nmay not be erased.',
      name: 'editorDialogThird',
      desc: '',
      args: [],
    );
  }

  /// `change photo`
  String get changePhotoButton {
    return Intl.message(
      'change photo',
      name: 'changePhotoButton',
      desc: '',
      args: [],
    );
  }

  /// `📣 Choose the hair style you want`
  String get getStyleGuide {
    return Intl.message(
      '📣 Choose the hair style you want',
      name: 'getStyleGuide',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ko'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
