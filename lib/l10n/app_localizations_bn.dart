// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'আইএসপি স্টাফ';

  @override
  String get loading => 'লোড হচ্ছে…';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get cancel => 'বাতিল';

  @override
  String get back => 'পেছনে';

  @override
  String get languageToggle => 'English';

  @override
  String get notConfigured =>
      'এই অ্যাপে লগইন চালু নেই। অফিস থেকে সঠিক অ্যাপ নিন।';

  @override
  String get serverLabel => 'ERP ঠিকানা';

  @override
  String get serverHint => 'bill.example.com';

  @override
  String get serverHelp =>
      'আপনার কোম্পানির ERP-র ওয়েব ঠিকানা। না জানলে অফিসে জিজ্ঞেস করুন।';

  @override
  String get serverInvalid => 'https ওয়েব ঠিকানা দিন, যেমন bill.example.com';

  @override
  String get serverNotErp =>
      'এই ঠিকানায় ERP পাওয়া যায়নি। ঠিকানা দেখে আবার চেষ্টা করুন।';

  @override
  String get serverChange => 'বদলান';

  @override
  String get offlineBanner => 'ইন্টারনেট সংযোগ নেই';

  @override
  String get errNetwork =>
      'ERP-তে পৌঁছানো যাচ্ছে না। ইন্টারনেট দেখে আবার চেষ্টা করুন।';

  @override
  String get errGeneric => 'কিছু একটা ভুল হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get fieldRequired => 'দরকার';

  @override
  String get loginTitle => 'স্টাফ লগইন';

  @override
  String get loginIdentifier => 'ইমেইল বা মোবাইল নম্বর';

  @override
  String get loginIdentifierInvalid =>
      'ERP ইমেইল দিন, অথবা 01711000001-এর মতো মোবাইল।';

  @override
  String get loginEmailInvalid => 'ERP-এর ইমেইল দিন।';

  @override
  String get loginPassword => 'পাসওয়ার্ড';

  @override
  String get loginButton => 'লগইন';

  @override
  String get loginWrong => 'ইমেইল বা পাসওয়ার্ড সঠিক নয়।';

  @override
  String get loginHelp =>
      'পাসওয়ার্ড ভুলে গেছেন? অ্যাডমিনকে নতুন পাসওয়ার্ড দিতে বলুন।';

  @override
  String get showPassword => 'পাসওয়ার্ড দেখুন';

  @override
  String get twoFactorTitle => 'যাচাই কোড';

  @override
  String get twoFactorCode => '৬ সংখ্যার কোড';

  @override
  String get twoFactorButton => 'যাচাই করুন';

  @override
  String get twoFactorWrong => 'কোড ভুল বা মেয়াদ শেষ।';

  @override
  String get twoFactorSms => 'SMS-এ কোড পাঠানো হয়েছে।';

  @override
  String get twoFactorTelegram => 'Telegram-এ কোড পাঠানো হয়েছে।';

  @override
  String get twoFactorTotp => 'Authenticator অ্যাপ খুলে তার কোড দিন।';

  @override
  String get tabHome => 'হোম';

  @override
  String hello(String name) {
    return 'স্বাগতম, $name';
  }

  @override
  String get staffCode => 'স্টাফ কোড';

  @override
  String get designation => 'পদ';

  @override
  String get roles => 'রোল';

  @override
  String get noStaffProfile =>
      'এই লগইনের সাথে HR-এ কোনো স্টাফ প্রোফাইল যুক্ত নেই। অ্যাডমিনকে যুক্ত করতে বলুন।';

  @override
  String get homeLoadFailed => 'আপনার তথ্য আনা গেল না।';

  @override
  String get yourWork => 'আপনার কাজ';

  @override
  String get featureCollection => 'কালেকশন';

  @override
  String get featureDueList => 'বকেয়া কালেকশন';

  @override
  String get featureApprovals => 'অনুমোদন';

  @override
  String get featureTickets => 'সাপোর্ট টিকেট';

  @override
  String get featureClients => 'সব ক্লায়েন্ট';

  @override
  String get featureChat => 'সাপোর্ট চ্যাট';

  @override
  String get featureHr => 'আমার অগ্রিম / ছুটি';

  @override
  String get comingSoon => 'পরের আপডেটে আসছে';

  @override
  String get noFeatures =>
      'আপনার রোলে এখনো অ্যাপের কোনো কাজ নেই। ERP ওয়েবসাইট ব্যবহার করুন।';

  @override
  String get accountTitle => 'অ্যাকাউন্ট';

  @override
  String get email => 'ইমেইল';

  @override
  String get mobile => 'মোবাইল';

  @override
  String get language => 'ভাষা';

  @override
  String get appLock => 'অ্যাপ লক';

  @override
  String get appLockHint => 'অ্যাপ খুললে আঙুলের ছাপ, ফেস বা স্ক্রিন লক চাইবে।';

  @override
  String get appLockUnsupported =>
      'এই ফোনে আঙুলের ছাপ, ফেস বা স্ক্রিন লক চালু নেই।';

  @override
  String get logout => 'লগআউট';

  @override
  String get logoutConfirm => 'এই ফোন থেকে লগআউট করবেন?';

  @override
  String get lockTitle => 'আইএসপি স্টাফ লক করা';

  @override
  String get lockReason => 'আইএসপি স্টাফ আনলক করুন';

  @override
  String get unlock => 'আনলক';

  @override
  String get sessionEnded => 'আপনাকে লগআউট করা হয়েছে। আবার লগইন করুন।';

  @override
  String get featureDuty => 'ডিউটি';

  @override
  String get dutyStatus => 'ডিউটি';

  @override
  String get dutyOn => 'ডিউটিতে';

  @override
  String get dutyOff => 'ডিউটি বন্ধ';

  @override
  String get dutyStart => 'ডিউটি শুরু';

  @override
  String get dutyEnd => 'ডিউটি শেষ';

  @override
  String get dutyHours => 'ডিউটির সময়';

  @override
  String get dutyTimezone => 'সময় অঞ্চল';

  @override
  String get dutyDistance => 'আজকের দূরত্ব';

  @override
  String dutyMeters(int meters) {
    return '$meters মি';
  }

  @override
  String get dutyOutsideHours =>
      'ডিউটি শুধু ডিউটির সময়ের মধ্যে শুরু করা যায়।';

  @override
  String get dutyStopped => 'ডিউটি শেষ। লোকেশন বন্ধ হয়েছে।';

  @override
  String get dutyNotificationTitle => 'স্টাফ অ্যাপ: লোকেশন চালু';

  @override
  String get dutyNotificationBody => 'লোকেশন শুধু ডিউটিতে থাকাকালীন যায়।';

  @override
  String get featureOffers => 'কাজের অফার';

  @override
  String get featureAssign => 'টেকনিশিয়ান দিন';

  @override
  String get offersEmpty => 'কোনো অফার নেই।';

  @override
  String get offerAccept => 'নেব';

  @override
  String get offerReject => 'না';

  @override
  String offerSeconds(int seconds) {
    return 'আর $seconds সেকেন্ড';
  }

  @override
  String offerDistance(int meters) {
    return '$meters মিটার দূরে';
  }

  @override
  String offerTicket(int id) {
    return 'টিকেট #$id';
  }

  @override
  String offerAccepted(int id) {
    return 'আপনি টিকেট #$id নিয়েছেন।';
  }

  @override
  String get assignNoTickets => 'দেওয়ার মতো খোলা টিকেট নেই।';

  @override
  String get assignTicketId => 'টিকেট নম্বর';

  @override
  String get assignLookup => 'কাছের জন দেখুন';

  @override
  String assignForTicket(int id) {
    return 'টিকেট #$id-এর কাছের জন';
  }

  @override
  String get assignNobody => 'ডিউটিতে কাছে কেউ নেই।';

  @override
  String assignScore(String score) {
    return 'নম্বর $score';
  }

  @override
  String assignEta(int minutes) {
    return '$minutes মিনিট';
  }

  @override
  String get assignBusy => 'ব্যস্ত';

  @override
  String get assignSameArea => 'একই এলাকা';

  @override
  String get assignButton => 'দিন';

  @override
  String assignDone(String name) {
    return '$name-কে দেওয়া হয়েছে।';
  }

  @override
  String get assignOffer => 'কাছের জনকে অফার';

  @override
  String offerStarted(String name) {
    return '$name-কে অফার করা হয়েছে।';
  }

  @override
  String get offerNobody => 'আর কাউকে অফার করার নেই। অফিসকে জানানো হয়েছে।';

  @override
  String get ticketsSearch => 'নাম, আইডি বা ফোন';

  @override
  String get ticketsActive => 'খোলা';

  @override
  String get ticketsDone => 'শেষ';

  @override
  String get ticketsAny => 'সব স্ট্যাটাস';

  @override
  String get ticketsMine => 'আমার টিকেট';

  @override
  String get ticketsAll => 'সবার টিকেট';

  @override
  String get ticketsEmpty => 'এখানে কোনো টিকেট নেই।';

  @override
  String get loadMore => 'আরও দেখুন';

  @override
  String get overdue => 'সময় পার';

  @override
  String get ticketStatus => 'স্ট্যাটাস';

  @override
  String get statusOpen => 'খোলা';

  @override
  String get statusAssigned => 'দেওয়া হয়েছে';

  @override
  String get statusScheduled => 'সময় ধার্য';

  @override
  String get statusOnTheWay => 'রাস্তায়';

  @override
  String get statusInProgress => 'কাজ চলছে';

  @override
  String get statusResolved => 'সমাধান';

  @override
  String get statusReopened => 'আবার খোলা';

  @override
  String get statusClosed => 'বন্ধ';

  @override
  String get priorityLow => 'কম';

  @override
  String get priorityMedium => 'মাঝারি';

  @override
  String get priorityHigh => 'বেশি';

  @override
  String get priorityUrgent => 'জরুরি';

  @override
  String get pushPriority => 'অগ্রাধিকার';

  @override
  String pushTicketTitle(int id) {
    return 'টিকেট #$id';
  }

  @override
  String get outcomeDone => 'হয়ে গেছে';

  @override
  String get outcomeNoIssue => 'সমস্যা ছিল না';

  @override
  String get outcomeDuplicate => 'ডুপ্লিকেট';

  @override
  String get outcomeCancelled => 'বাতিল';

  @override
  String get roleMain => 'মূল দায়িত্ব';

  @override
  String get roleHelper => 'সহকারী';

  @override
  String get ticketDescription => 'বিবরণ';

  @override
  String get ticketComments => 'নোট';

  @override
  String get ticketNoComments => 'এখনো কোনো নোট নেই।';

  @override
  String get ticketNote => 'নোট';

  @override
  String get ticketSend => 'সেভ';

  @override
  String get ticketNewConnectionHint =>
      'নতুন লাইন বন্ধ করতে নোটে ক্লায়েন্টের PPPoE আইডি লাগবে।';

  @override
  String get ticketAwayTitle => 'বাসা থেকে দূরে';

  @override
  String get ticketAwayHint => 'এখান থেকে শেষ করছেন কেন? (কমপক্ষে ৫ অক্ষর)';

  @override
  String get ticketFinishDistance => 'বাসা থেকে দূরত্ব';

  @override
  String ticketMeters(int meters) {
    return '$meters মি';
  }

  @override
  String get clientCode => 'ক্লায়েন্ট আইডি';

  @override
  String get clientAddress => 'ঠিকানা';

  @override
  String get clientPppoe => 'PPPoE';

  @override
  String get onuSn => 'ONU সিরিয়াল';

  @override
  String get onuMac => 'ONU MAC';

  @override
  String get onuPort => 'PON পোর্ট';

  @override
  String get ticketCall => 'কল';

  @override
  String get ticketMap => 'ম্যাপ';

  @override
  String get ticketLocation => 'বাসার GPS সেভ';

  @override
  String get ticketSaveLocation =>
      'এই জায়গাটা ক্লায়েন্টের বাসা হিসেবে সেভ করবেন?';

  @override
  String get ticketLocationSaved => 'বাসার লোকেশন সেভ হয়েছে।';

  @override
  String get ticketLocationDenied =>
      'লোকেশন বন্ধ আছে। চালু করে আবার চেষ্টা করুন।';

  @override
  String get ticketLocationMock =>
      'এটা নকল GPS মনে হচ্ছে। বাসা সেভ করার আগে বন্ধ করুন।';

  @override
  String get ticketDbm => 'dBm দেখুন';

  @override
  String get ticketDbmRx => 'RX dBm';

  @override
  String get ticketDbmTx => 'TX dBm';

  @override
  String get ticketDbmLevel => 'লেভেল';

  @override
  String get ticketTakePhoto => 'ক্যামেরা';

  @override
  String get ticketAddPhoto => 'গ্যালারি';

  @override
  String ticketPhotoCount(int count) {
    return '$countটা ছবি';
  }

  @override
  String get ticketPhotoLimit => 'একটা নোটে সর্বোচ্চ ৫টা ছবি।';

  @override
  String get ticketPhotoTooBig => 'ছবিটা ৫ MB-এর বেশি।';

  @override
  String get ticketCommentKept =>
      'ইন্টারনেট নেই। নোটটা ফোনে থাকবে, পরে পাঠানো হবে।';

  @override
  String get pushNotice => 'নতুন নোটিফিকেশন';

  @override
  String get pushOpen => 'খুলুন';

  @override
  String get pushTicketAssigned => 'এই টিকেট আপনাকে দেওয়া হয়েছে।';

  @override
  String get pushTicketHelper => 'আপনাকে এই টিকেটের সহকারী করা হয়েছে।';

  @override
  String get pushTicketUnassigned =>
      'কেউ এই টিকেট নেয়নি। এটি অফিসের কাছে ফিরে গেছে।';

  @override
  String get pushOfferTitle => 'টিকেট অফার';

  @override
  String get pushOfferBody => 'কাছের একটি টিকেট আপনাকে দেওয়া হয়েছে।';

  @override
  String get pushFromNotification => 'নোটিফিকেশন থেকে খোলা হয়েছে।';

  @override
  String get devicesTitle => 'আমার ফোন';

  @override
  String get devicesEmpty => 'কোনো ফোন লগইন নেই।';

  @override
  String get devicesUnnamed => 'ফোন';

  @override
  String get devicesThisPhone => 'এই ফোন';

  @override
  String get devicesSignOut => 'সাইন আউট';

  @override
  String get devicesSignOutThis =>
      'এই ফোন থেকে সাইন আউট করবেন? আবার লগইন করতে হবে।';

  @override
  String get devicesSignOutOther =>
      'ওই ফোন থেকে সাইন আউট করবেন? সেখানে স্টাফ নোটিফিকেশন বন্ধ হবে।';

  @override
  String get clientsSearch => 'নাম, আইডি, ফোন, PPPoE বা ONU';

  @override
  String get clientsEmpty => 'কোনো ক্লায়েন্ট নেই।';

  @override
  String get clientsMore => 'আরও';

  @override
  String get clientsCode => 'আইডি';

  @override
  String get clientsAddress => 'ঠিকানা';

  @override
  String get clientsStatus => 'অবস্থা';

  @override
  String get clientsPackage => 'প্যাকেজ';

  @override
  String get clientsPrice => 'দাম';

  @override
  String get clientsExpiry => 'মেয়াদ';

  @override
  String get clientsDue => 'বকেয়া';

  @override
  String get clientsAdvance => 'অগ্রিম';

  @override
  String get clientsBalance => 'ব্যালান্স';

  @override
  String get clientsPppoe => 'PPPoE';

  @override
  String get clientsNid => 'এনআইডি';

  @override
  String get clientsPop => 'পপ';

  @override
  String get clientsRouter => 'রাউটার';

  @override
  String get clientsOnu => 'ONU';

  @override
  String get clientsRx => 'শেষ RX dBm';

  @override
  String get clientsConnection => 'লাইন স্ট্যাটাস';

  @override
  String get clientsOnline => 'লাইন অনলাইন।';

  @override
  String get clientsOffline => 'লাইন অফলাইন।';

  @override
  String clientsDisconnects(int count) {
    return '২৪ ঘণ্টায় $count বার সংযোগ ছিঁড়েছে';
  }

  @override
  String get clientsOpenTickets => 'খোলা টিকেট';

  @override
  String get clientsPayments => 'সাম্প্রতিক পেমেন্ট';

  @override
  String get chatsSearch => 'ক্লায়েন্টের নাম, আইডি বা ফোন';

  @override
  String get chatsEmpty => 'কোনো কথোপকথন নেই।';

  @override
  String chatsUnread(int count) {
    return '$count নতুন';
  }

  @override
  String get chatsReply => 'উত্তর';

  @override
  String get collectionToday => 'আজকের কালেকশন';

  @override
  String get collectionInHand => 'হাতে নগদ';

  @override
  String get collectionNotHanded => 'এখনো জমা হয়নি';

  @override
  String get collectionExpenseLeft => 'খরচের জন্য বাকি';

  @override
  String get collectionHold => 'আর টাকা নেওয়ার আগে নগদ জমা দিন।';

  @override
  String get collectionCash => 'নগদ নিন';

  @override
  String get collectionExpense => 'খরচ';

  @override
  String get collectionHandover => 'জমা দিন';

  @override
  String get collectionCashOwner => 'নগদের মালিক';

  @override
  String get collectionDigitalOwner => 'ডিজিটালের মালিক';

  @override
  String get collectionGateway => 'বিকাশ / নগদ';

  @override
  String get collectionSearch => 'নাম, আইডি, ফোন বা PPPoE';

  @override
  String get collectionMore => 'আরও';

  @override
  String get collectionAmount => 'টাকা';

  @override
  String get collectionNote => 'নোট';

  @override
  String get collectionTxn => 'TrxID';

  @override
  String get collectionSave => 'সেভ';

  @override
  String get collectionReceipt => 'রসিদ';

  @override
  String get collectionApproval => 'অনুমোদন';

  @override
  String get collectionPaidSms => 'পেইড SMS';

  @override
  String get collectionSmsLater => 'অফিস অনুমোদনের পর ক্লায়েন্টকে জানানো হবে।';

  @override
  String get dueEmpty => 'বকেয়া তালিকায় কেউ নেই।';

  @override
  String get approvalsEmpty => 'আপনার জন্য কিছু অপেক্ষা করছে না।';

  @override
  String get approvalsApprove => 'অনুমোদন';

  @override
  String get featureDashboard => 'ড্যাশবোর্ড';

  @override
  String get featureExpiring => 'মেয়াদ শেষ হচ্ছে';

  @override
  String get featureSales => 'বিক্রি / স্ক্যান';

  @override
  String get featureWallet => 'আমার ওয়ালেট';

  @override
  String get workAdjustment => 'প্যাকেজ বদলের হিসাব';

  @override
  String get workAdvances => 'অগ্রিম';

  @override
  String get workAmount => 'টাকা';

  @override
  String get workAskAdvance => 'অগ্রিম চাই';

  @override
  String get workAskLeave => 'ছুটি চাই';

  @override
  String get workAttendance => 'হাজিরা';

  @override
  String get workAvailable => 'খরচ করা যাবে';

  @override
  String get workAwaitingClient => 'ক্লায়েন্ট আইডি বাকি';

  @override
  String get workCableMetres => 'ক্যাবল (মিটার)';

  @override
  String get workCannotInstall =>
      'এই টিকেটে এখন install তথ্য দেওয়া যাবে না (শুধু দায়িত্বপ্রাপ্ত technician, ক্লায়েন্ট pending থাকা অবস্থায়)।';

  @override
  String get workClientSearch => 'নাম, আইডি, ফোন বা PPPoE';

  @override
  String get workClientsAdvance => 'গ্রাহকের অগ্রিম হাতে';

  @override
  String get workCodeHint => 'সিরিয়াল, বারকোড বা SKU';

  @override
  String workConfirmRecharge(String amount, int months) {
    return '$months মাসের রিচার্জ, ৳ $amount?';
  }

  @override
  String get workCreditAlert => 'আপনার ক্রেডিট প্রায় শেষ।';

  @override
  String get workCreditLimit => 'ক্রেডিট লিমিট';

  @override
  String get workCreditUsed => 'ক্রেডিট ব্যবহার';

  @override
  String workDaysLeft(int days) {
    return '$days দিন বাকি';
  }

  @override
  String get workEnterQuantity => 'অন্তত একটা মালের পরিমাণ দিন।';

  @override
  String get workFillAll => 'দরকারি সব ঘর পূরণ করুন।';

  @override
  String get workForNewConnection => 'নতুন সংযোগের জন্য (আইডি পরে)';

  @override
  String get workGiveClientId => 'আইডি দিন';

  @override
  String get workInStock => 'স্টকে';

  @override
  String get workInstall => 'নতুন লাইনের install';

  @override
  String get workInstallHint => 'সেভ করলে লাইন চালু হবে আর টিকেট resolved হবে।';

  @override
  String get workInstallSaved => 'Install সেভ হয়েছে।';

  @override
  String get workLateMinutes => 'দেরি (মিনিট)';

  @override
  String get workLeaves => 'ছুটি';

  @override
  String get workMaterials => 'ব্যবহৃত মাল';

  @override
  String get workMethod => 'মাধ্যম';

  @override
  String get workMonths => 'মাস';

  @override
  String get workNewExpiry => 'নতুন মেয়াদ';

  @override
  String get dashboardHelp =>
      'ERP-র ড্যাশবোর্ডের একই সংখ্যা। নিচে টেনে নতুন করুন।';

  @override
  String get workNoDashboard => 'আপনার লগইনে ড্যাশবোর্ডের কোনো বক্স নেই।';

  @override
  String get workNoExpiring => 'কারো মেয়াদ শেষ হচ্ছে না।';

  @override
  String get workNoMaterials => 'এই টিকেটে এখনো কোনো মাল ব্যবহার হয়নি।';

  @override
  String get workNoSales => 'এখনো বিক্রি নেই।';

  @override
  String get workNoteOptional => 'নোট (ইচ্ছা হলে)';

  @override
  String get workOk => 'ঠিক আছে';

  @override
  String get workOldExpiry => 'পুরনো মেয়াদ';

  @override
  String get workPayBank => 'ব্যাংক';

  @override
  String get workPayCash => 'ক্যাশ';

  @override
  String get workPayDigital => 'ডিজিটাল';

  @override
  String get workPayDue => 'বাকি';

  @override
  String get workPayTotal => 'মোট দিতে হবে';

  @override
  String get workPickClient => 'ক্লায়েন্ট বাছুন';

  @override
  String get workPonPort => 'PON পোর্ট';

  @override
  String get workPrice => 'দাম';

  @override
  String get workPurpose => 'কাজের ধরন';

  @override
  String get workPurposeLineWork => 'লাইনের কাজ';

  @override
  String get workPurposeNewConnection => 'নতুন সংযোগ';

  @override
  String get workPurposeOther => 'অন্যান্য';

  @override
  String get workPurposeRepair => 'মেরামত';

  @override
  String get workPurposeShift => 'স্থানান্তর';

  @override
  String get workQuantity => 'পরিমাণ';

  @override
  String get workReason => 'কারণ';

  @override
  String get workReceiptAdded => 'রসিদের ছবি দেওয়া হয়েছে';

  @override
  String get workReceiptPhoto => 'রসিদের ছবি';

  @override
  String get workRecentSales => 'আমার শেষ বিক্রি';

  @override
  String get workRecharge => 'রিচার্জ';

  @override
  String workRechargeDone(String expiry) {
    return 'রিচার্জ হয়েছে। নতুন মেয়াদ: $expiry';
  }

  @override
  String get workRechargePending =>
      'এই ক্লায়েন্টের তথ্য আগে ওয়েবসাইটে পূরণ করতে হবে।';

  @override
  String get workRequestSent => 'আবেদন পাঠানো হয়েছে।';

  @override
  String get workSave => 'সেভ';

  @override
  String get workSaved => 'সেভ হয়েছে।';

  @override
  String get workScan => 'কোড স্ক্যান / লিখুন';

  @override
  String get workSell => 'বিক্রি';

  @override
  String get workSold => 'বিক্রি হয়েছে।';

  @override
  String get workSoldCash => 'বিক্রি হয়েছে। টাকা দিন শেষের জমায় যাবে।';

  @override
  String get workTransactions => 'লেনদেন';

  @override
  String get workUseParts => 'মাল ব্যবহার';

  @override
  String get workWalletAfter => 'পরে ওয়ালেটে থাকবে';

  @override
  String get workWalletBalance => 'ওয়ালেট ব্যালান্স';

  @override
  String get workWalletCharge => 'ওয়ালেট থেকে কাটবে';

  @override
  String workWithinDays(int days) {
    return '$days দিন';
  }

  @override
  String get approvalsAcceptAmount => 'কত টাকা নেবেন (সব বা কিছু অংশ)';

  @override
  String get approvalsExpenses => 'খরচ';

  @override
  String get approvalsHandovers => 'জমা';

  @override
  String get approvalsReject => 'বাতিল';

  @override
  String get approvalsRejectNote => 'কেন? (দরকার)';

  @override
  String collectionMetres(int metres) {
    return '$metres মিটার দূরে';
  }

  @override
  String get collectionNearMe => 'কাছের বকেয়া ক্লায়েন্ট';

  @override
  String get collectionNoLocation => 'Location বন্ধ বা অনুমতি নেই।';

  @override
  String get supportCategory => 'ধরন';

  @override
  String get supportClient => 'ক্লায়েন্ট';

  @override
  String get supportClientSaved => 'ক্লায়েন্ট সেভ হয়েছে।';

  @override
  String get supportDetailsOptional => 'বিস্তারিত (ইচ্ছা হলে)';

  @override
  String get supportNameOptional => 'নাম (ইচ্ছা হলে)';

  @override
  String get supportNewClient => 'নতুন ক্লায়েন্ট';

  @override
  String get supportNewClientHint =>
      'POP ছাড়া ক্লায়েন্ট pending থাকবে; POP দিলে লাইন এখনই চালু হবে।';

  @override
  String get supportNewTicket => 'নতুন টিকেট';

  @override
  String get supportPhoneOptional => 'মোবাইল (ইচ্ছা হলে)';

  @override
  String get supportPopOptional => 'POP (ইচ্ছা হলে)';

  @override
  String get supportPppoePassword => 'PPPoE পাসওয়ার্ড';

  @override
  String get supportPppoeUser => 'PPPoE ইউজার';

  @override
  String get supportSubject => 'বিষয়';

  @override
  String get supportTicketOpened => 'টিকেট খোলা হয়েছে।';

  @override
  String get scanTitle => 'কোড স্ক্যান';

  @override
  String get scanTorch => 'টর্চ';

  @override
  String get scanCameraOff => 'ক্যামেরা বন্ধ বা অনুমতি নেই। কোড হাতে লিখুন।';

  @override
  String get collectionShareReceipt => 'রসিদ শেয়ার';

  @override
  String get payslipTitle => 'আমার বেতনের স্লিপ';

  @override
  String get payslipNone =>
      'এখনো কোনো স্লিপ নেই। মাসের payroll অনুমোদনের পরে দেখাবে।';

  @override
  String get payslipEarnings => 'আয়';

  @override
  String get payslipDeductions => 'কাটা';

  @override
  String get payslipNet => 'মোট বেতন';

  @override
  String get payslipPayment => 'পরিশোধ';

  @override
  String get payslipPaidOn => 'পরিশোধের তারিখ';

  @override
  String get payslipDays => 'দিন';

  @override
  String get payslipSharePdf => 'PDF শেয়ার';

  @override
  String get payslipBasic => 'মূল বেতন';

  @override
  String get payslipAllowance => 'ভাতা';

  @override
  String get payslipBonus => 'বোনাস';

  @override
  String get payslipAttendanceBonus => 'হাজিরা বোনাস';

  @override
  String get payslipOvertime => 'ওভারটাইম';

  @override
  String get payslipLate => 'দেরির জরিমানা';

  @override
  String get payslipAbsent => 'অনুপস্থিতির কাটা';

  @override
  String get payslipOther => 'অন্যান্য কাটা';

  @override
  String get payslipAdvance => 'অগ্রিম সমন্বয়';

  @override
  String get payslipWorkingDays => 'কর্মদিবস';

  @override
  String get payslipPresentDays => 'উপস্থিত';

  @override
  String get payslipAbsentDays => 'অনুপস্থিত';

  @override
  String get payslipLateDays => 'দেরি';

  @override
  String get payslipOvertimeMinutes => 'ওভারটাইম (মিনিট)';

  @override
  String get collectionPickClient => 'আগে ক্লায়েন্ট বাছাই করুন।';

  @override
  String get collectionEnterAmount => 'টাকার পরিমাণ লিখুন।';

  @override
  String get collectionEnterTxn => 'TrxID লিখুন।';

  @override
  String get collectionEnterNote => 'কিসের খরচ, নোটে লিখুন।';

  @override
  String get collectionSaving => 'সেভ হচ্ছে…';

  @override
  String get collectionSaved => 'সেভ হয়েছে। টাকা নেওয়া হয়েছে।';

  @override
  String get collectionAlreadySaved => 'এটা আগেই সেভ হয়েছিল, দুইবার হয়নি।';

  @override
  String get collectionAnother => 'আরেকটা নিন';

  @override
  String get collectionDone => 'শেষ';

  @override
  String get collectionNoClients => 'কোনো ক্লায়েন্ট পাওয়া যায়নি।';

  @override
  String get collectionChange => 'বদলান';

  @override
  String get collectionDue => 'বকেয়া';

  @override
  String get collectionFind => 'খুঁজুন';

  @override
  String get collectionStatusPending => 'অফিসের অনুমোদনের অপেক্ষায়';

  @override
  String get collectionStatusApproved => 'অনুমোদিত';

  @override
  String get collectionExpenseSaved => 'খরচ সেভ হয়েছে, অনুমোদনের জন্য গেছে।';

  @override
  String get collectionHandoverSaved =>
      'জমা পাঠানো হয়েছে, মালিকের গ্রহণের অপেক্ষায়।';

  @override
  String get clientsFilter => 'ফিল্টার';

  @override
  String get clientsAny => 'যেকোনো';

  @override
  String get clientsClear => 'মুছুন';

  @override
  String get clientsApply => 'দেখান';

  @override
  String get clientsFilterStatus => 'অবস্থা';

  @override
  String get clientsFilterZone => 'জোন';

  @override
  String get clientsFilterRouter => 'রাউটার';

  @override
  String get clientsFilterPackage => 'প্যাকেজ';

  @override
  String get clientsFilterReseller => 'রিসেলার';

  @override
  String get clientsFilterPolicy => 'বিলিং নিয়ম';

  @override
  String get clientsFilterType => 'ক্লায়েন্টের ধরন';

  @override
  String get clientsSort => 'সাজানো';

  @override
  String get clientsSortOrder => 'ক্রম';

  @override
  String get clientsSortDesc => 'বড় থেকে ছোট / নতুন আগে';

  @override
  String get clientsSortAsc => 'ছোট থেকে বড় / ক থেকে';

  @override
  String get clientsSortNewest => 'নতুন';

  @override
  String get clientsSortName => 'নাম';

  @override
  String get clientsSortClientId => 'ক্লায়েন্ট আইডি';

  @override
  String get clientsSortPackage => 'প্যাকেজ';

  @override
  String get clientsSortExpiry => 'মেয়াদ';

  @override
  String get clientsSortStatus => 'অবস্থা';

  @override
  String clientsTotal(int count) {
    return '$count জন ক্লায়েন্ট';
  }

  @override
  String get featureStaffMap => 'স্টাফ ম্যাপ';

  @override
  String get mapIntro =>
      'স্টাফ অ্যাপে ডিউটি চালু থাকলেই শুধু এখানে দেখা যায়। ডিউটির সময়ের বাইরে কিছু রেকর্ড হয় না। ম্যাপ প্রতি ৩০ সেকেন্ডে নতুন হয়।';

  @override
  String get mapFree => 'ফ্রি';

  @override
  String get mapBusy => 'টিকেটে আছে';

  @override
  String get mapStale => 'সিগন্যাল নেই';

  @override
  String get mapLegendTicket => 'খোলা টিকেট';

  @override
  String mapOnDuty(int count) {
    return 'ডিউটিতে ($count)';
  }

  @override
  String get mapNobody => 'এখন কেউ ডিউটিতে নেই।';

  @override
  String mapSeenAgo(int minutes) {
    return '$minutes মিনিট আগে';
  }

  @override
  String get mapNoPoint => 'এখনো লোকেশন আসেনি';

  @override
  String get mapDistance => 'এই ডিউটিতে চলেছেন';

  @override
  String get mapClosedToday => 'আজ শেষ করা টিকেট';

  @override
  String get mapOnDutySince => 'ডিউটি শুরু';

  @override
  String get mapBattery => 'ব্যাটারি';

  @override
  String mapSuspicious(int count) {
    return 'আজ $countটা লোকেশন ভুয়া বা ভুল মনে হয়েছে (ভুয়া GPS, খারাপ নির্ভুলতা বা অসম্ভব লাফ)। এগুলো হিসাবে ধরা হয় না।';
  }

  @override
  String get mapTicket => 'টিকেট';

  @override
  String get mapLoadFailed => 'ম্যাপ আনা গেল না।';

  @override
  String get mapShowAll => 'সবাইকে দেখুন';

  @override
  String get featureStock => 'ইনভেন্টরি';

  @override
  String get stockHelp =>
      'ERP-র স্টকের একই তালিকা। এখানে শুধু দেখা যায়; মাল দেওয়া-নেওয়া টিকেট, স্ক্যান আর বিক্রি থেকে।';

  @override
  String get stockTabMine => 'আমার কাছে';

  @override
  String get stockTabAll => 'সব স্টক';

  @override
  String get stockInHand => 'আমার হাতে';

  @override
  String get stockNothingInHand => 'আপনার হাতে এখন কোনো মাল নেই।';

  @override
  String get stockOfficeParts => 'অফিসে আছে (পার্টস)';

  @override
  String get stockNoOfficeParts => 'অফিসে এখন কোনো পার্টস নেই।';

  @override
  String stockLowAlerts(int count) {
    return '$countটা জিনিস কমে গেছে (সীমার নিচে)।';
  }

  @override
  String get stockSearch => 'সিরিয়াল, MAC, মডেল বা ক্লায়েন্ট খুঁজুন';

  @override
  String get stockAllCategories => 'সব ক্যাটাগরি';

  @override
  String stockItems(int count) {
    return 'মাল ($count)';
  }

  @override
  String stockParts(int count) {
    return 'পার্টস ($count)';
  }

  @override
  String get stockNoItems => 'কিছু পাওয়া যায়নি।';

  @override
  String get stockMore => 'আরও দেখুন';

  @override
  String get stockLow => 'কম';

  @override
  String get stockUseOnly => 'শুধু ব্যবহার';

  @override
  String get stockLoadFailed => 'স্টক আনা গেল না।';

  @override
  String get stockAllStatuses => 'সব';

  @override
  String get featureOlt => 'ওএলটি মনিটর';

  @override
  String get oltHelp => 'ERP-র OLT পেজের একই তথ্য। এখান থেকে শুধু দেখা যায়।';

  @override
  String get oltOnus => 'ONU';

  @override
  String get oltOnline => 'অনলাইন';

  @override
  String get oltOffline => 'অফলাইন';

  @override
  String get oltWeak => 'দুর্বল Rx';

  @override
  String get oltUnreachable => 'পৌঁছানো যাচ্ছে না';

  @override
  String get oltInactive => 'বন্ধ';

  @override
  String get oltAlerts => 'সাম্প্রতিক সতর্কতা';

  @override
  String oltUnmatched(int count) {
    return 'মিল নেই এমন ONU ($count)';
  }

  @override
  String get oltNone => 'কোনো OLT নেই।';

  @override
  String get oltPorts => 'PON পোর্ট';

  @override
  String get oltPortDead => 'পুরো পোর্ট বন্ধ';

  @override
  String get oltFilterAll => 'সব ONU';

  @override
  String get oltFilterGood => 'ভালো';

  @override
  String get oltFilterWarning => 'সতর্কতা';

  @override
  String get oltFilterCritical => 'খারাপ';

  @override
  String get oltFilterDown => 'বন্ধ';

  @override
  String get oltFilterWeak => 'দুর্বল Rx';

  @override
  String get oltSort => 'সাজানো';

  @override
  String get oltSortPon => 'পোর্ট';

  @override
  String get oltSortRx => 'Rx';

  @override
  String get oltSortDistance => 'দূরত্ব';

  @override
  String get oltSortUptime => 'চালু সময়';

  @override
  String get oltSortStatus => 'অবস্থা';

  @override
  String oltAvgRx(String rx) {
    return 'গড় Rx: $rx dBm';
  }

  @override
  String get oltNoOnus => 'কোনো ONU পাওয়া যায়নি।';

  @override
  String get oltMore => 'আরও দেখুন';

  @override
  String get oltSearchOnu => 'সিরিয়াল, MAC, পোর্ট বা বিবরণ';

  @override
  String get oltLoadFailed => 'OLT-এর তথ্য আনা গেল না।';

  @override
  String get oltNoClient => 'ক্লায়েন্ট নেই';

  @override
  String get featureFiber => 'ফাইবার ও GIS';

  @override
  String get fiberHelp =>
      'ERP-র Fiber & GIS ম্যাপের একই তথ্য। এখান থেকে শুধু দেখা যায়; যোগ বা বদল ওয়েবে।';

  @override
  String get fiberPole => 'পোল';

  @override
  String get fiberJoint => 'জয়েন্ট';

  @override
  String get fiberSplitter => 'স্প্লিটার';

  @override
  String get fiberClient => 'ক্লায়েন্ট';

  @override
  String get fiberCut => 'কাট';

  @override
  String get fiberRoute => 'রুট';

  @override
  String fiberOpenCuts(int count) {
    return 'খোলা কাট ($count)';
  }

  @override
  String get fiberNoCuts => 'এখন কোনো খোলা কাট নেই।';

  @override
  String fiberClientsLimit(int shown, int total) {
    return 'ম্যাপে $shown জন ক্লায়েন্ট দেখানো হচ্ছে, মোট $total জন।';
  }

  @override
  String get fiberLoadFailed => 'ফাইবার ম্যাপ আনা গেল না।';

  @override
  String get fiberOpenTicket => 'টিকেট খুলুন';

  @override
  String get fiberShowOnMap => 'ম্যাপে দেখুন';

  @override
  String get fiberName => 'নাম';

  @override
  String get fiberStatus => 'অবস্থা';

  @override
  String get fiberRatio => 'রেশিও';

  @override
  String get fiberOlt => 'OLT';

  @override
  String get fiberPon => 'PON';

  @override
  String get fiberPorts => 'পোর্ট (ব্যবহৃত/মোট)';

  @override
  String get fiberFrom => 'যেখান থেকে';

  @override
  String get fiberTo => 'যেখানে';

  @override
  String get fiberLength => 'দৈর্ঘ্য';

  @override
  String get fiberReported => 'জানানো হয়েছে';

  @override
  String get fiberPppoe => 'PPPoE';

  @override
  String get fiberActive => 'চালু';

  @override
  String get fiberInactive => 'বন্ধ';

  @override
  String get fiberPlanned => 'পরিকল্পনায়';

  @override
  String get featureFund => 'ফান্ড';

  @override
  String get fundNew => 'নতুন';

  @override
  String get fundTabMine => 'আমার অপেক্ষায়';

  @override
  String get fundTabSent => 'আগের সব';

  @override
  String get fundEmpty => 'কিছু নেই।';

  @override
  String get fundMore => 'আরও দেখুন';

  @override
  String get fundAsk => 'টাকা চাই';

  @override
  String get fundSend => 'টাকা পাঠাই';

  @override
  String get fundPerson => 'মানুষ বাছুন';

  @override
  String get fundAmount => 'টাকা';

  @override
  String get fundNote => 'নোট (কিসের জন্য)';

  @override
  String get fundSubmit => 'অনুমোদনে পাঠান';

  @override
  String get fundHelp => 'ওই মানুষ গ্রহণ না করা পর্যন্ত টাকা নড়বে না।';

  @override
  String get fundSaved => 'পাঠানো হয়েছে। তাঁর উত্তরের অপেক্ষায়।';

  @override
  String get fundAccept => 'গ্রহণ';

  @override
  String get fundTakeBack => 'ফিরিয়ে নিন';

  @override
  String get fundReason => 'তাঁর নোট';

  @override
  String get fundLedgerFrom => 'কোথা থেকে দেবেন';

  @override
  String get fundLedgerInto => 'কোথায় নেবেন';

  @override
  String get fundNeedPerson => 'আগে মানুষ বাছুন।';

  @override
  String get fundNeedAmount => 'কত টাকা লিখুন।';

  @override
  String get fundNeedLedger => 'লেজার বাছুন।';

  @override
  String get fundPending => 'অপেক্ষায়';

  @override
  String get fundApproved => 'গ্রহণ হয়েছে';

  @override
  String get fundRejected => 'বাতিল';

  @override
  String get fundCancelled => 'ফিরিয়ে নেওয়া';

  @override
  String fundPartial(String amount) {
    return 'আংশিক গ্রহণ: ৳$amount';
  }

  @override
  String fundAsksYou(String amount, String name) {
    return '$name আপনার কাছে ৳$amount চেয়েছেন';
  }

  @override
  String fundSendsYou(String amount, String name) {
    return '$name আপনাকে ৳$amount পাঠাচ্ছেন';
  }

  @override
  String fundYouAsked(String amount, String name) {
    return 'আপনি $name-এর কাছে ৳$amount চেয়েছেন';
  }

  @override
  String fundYouSent(String amount, String name) {
    return 'আপনি $name-কে ৳$amount পাঠিয়েছেন';
  }

  @override
  String get ticketLine => 'লাইনের তথ্য';

  @override
  String get clientActive => 'চালু';

  @override
  String get clientExpired => 'মেয়াদ শেষ';

  @override
  String get clientPartialPaid => 'আংশিক দেওয়া';

  @override
  String get clientDisabled => 'বন্ধ';

  @override
  String get clientGraced => 'বাড়তি সময়';

  @override
  String get clientLeft => 'ছেড়ে গেছেন';

  @override
  String get clientPending => 'অপেক্ষায়';

  @override
  String get walletMine => 'আমার ওয়ালেট';

  @override
  String get walletBalance => 'ওয়ালেটে মোট';

  @override
  String get walletOfficeOwes => 'অফিসের কাছে পাওনা';

  @override
  String get walletStaffTotal => 'সব স্টাফের কাছে মোট';

  @override
  String get walletCash => 'হাতে নগদ';

  @override
  String get walletFund => 'ফান্ড';

  @override
  String get walletFundButton => 'ফান্ড চাই / পাঠাই';

  @override
  String get walletLines => 'শেষ লেনদেন';

  @override
  String get walletNoLines => 'এখনো কোনো লেনদেন নেই।';

  @override
  String get walletSearch => 'নাম বা রোল';

  @override
  String get walletNone => 'কোনো ওয়ালেট নেই।';

  @override
  String get clientPackage => 'প্যাকেজ বদল';

  @override
  String get clientNewPackage => 'নতুন প্যাকেজ';

  @override
  String get clientPackageUp => 'বকেয়ায় যোগ হবে';

  @override
  String get clientPackageDown => 'অগ্রিমে জমা হবে';

  @override
  String get clientDaysLeft => 'বাকি দিন';

  @override
  String get clientPackageFree => 'এই বদলে কোনো টাকা লাগবে না।';

  @override
  String get clientNoDowngrade => 'কম দামের প্যাকেজে যাওয়া বন্ধ আছে।';

  @override
  String get clientDiscount => 'ডিসকাউন্ট';

  @override
  String get clientDiscountHelp =>
      'প্রতি বিলে এই টাকা কম ধরা হবে। বন্ধ করতে 0 লিখুন।';

  @override
  String get clientNote => 'নোট';

  @override
  String get noteKind => 'ধরন';

  @override
  String get noteInformation => 'তথ্য';

  @override
  String get notePromise => 'টাকা দেওয়ার তারিখ';

  @override
  String get noteComplain => 'অভিযোগ';

  @override
  String get noteFeedback => 'মতামত';

  @override
  String get noteOnu => 'ONU ফেরত';

  @override
  String get noteOther => 'অন্যান্য';

  @override
  String get clientNeedNote => 'নোট লিখুন।';

  @override
  String get clientNeedDay => 'তারিখ বাছুন।';

  @override
  String get clientSms => 'SMS';

  @override
  String get clientSmsText => 'কী পাঠাবেন';

  @override
  String get clientSmsSend => 'SMS পাঠান';

  @override
  String get clientHistory => 'ইতিহাস';

  @override
  String get historyAccount => 'বিল ও পেমেন্ট';

  @override
  String get historyActivity => 'কী বদলেছে';

  @override
  String get historyEmpty => 'এখনো কিছু নেই।';

  @override
  String clientChangesLeft(String count) {
    return 'এই মাসে আর $count বার বদলানো যাবে';
  }

  @override
  String get navSearch => 'মেনুতে খুঁজুন…';

  @override
  String get navSearchNone => 'মেনুতে মিল নেই।';

  @override
  String get navOpen => 'মেনু';

  @override
  String get navClose => 'মেনু বন্ধ';

  @override
  String get navWallets => 'ওয়ালেট';

  @override
  String get secOverview => 'ওভারভিউ';

  @override
  String get secApprovals => 'অনুমোদন';

  @override
  String get secCustomers => 'গ্রাহক';

  @override
  String get secBilling => 'বিলিং';

  @override
  String get secResellers => 'রিসেলার';

  @override
  String get secAccounts => 'হিসাব';

  @override
  String get secHr => 'এইচআর ম্যানেজমেন্ট';

  @override
  String get secTickets => 'টিকেট';

  @override
  String get secNetwork => 'নেটওয়ার্ক';

  @override
  String get secOltFiber => 'OLT ও ফাইবার';

  @override
  String get secSms => 'এসএমএস';

  @override
  String get secInventory => 'ইনভেন্টরি';

  @override
  String get secSystem => 'সিস্টেম';

  @override
  String get headerSearch => 'ক্লায়েন্ট খুঁজুন';

  @override
  String get headerSearchHint =>
      'নাম, আইডি, ফোন বা PPPoE-র অন্তত ২ অক্ষর লিখুন।';

  @override
  String get headerProfile => 'প্রোফাইল';

  @override
  String get pendingTitle => 'আপনার অপেক্ষায়';

  @override
  String get pendingNone => 'কিছু অপেক্ষায় নেই।';

  @override
  String get helpClients => 'খুঁজুন, পপ, প্যাকেজ বা অবস্থা দিয়ে ছাঁকুন।';

  @override
  String get helpDue => 'কে কত টাকা বাকি রেখেছে, পপ অনুযায়ী।';

  @override
  String get helpApprovals => 'অনুমোদনের অপেক্ষায় থাকা ক্যাশ জমা আর খরচ।';

  @override
  String get helpCollection =>
      'ক্লায়েন্ট রিচার্জ ও ক্যাশ এখানে লিখুন। মাঠের ক্যাশ হ্যান্ডওভার পর্যন্ত হাতে থাকে।';

  @override
  String get helpResellerWallet => 'আপনার ব্যালান্স আর রিচার্জ।';

  @override
  String get helpExpiring =>
      'যাদের মেয়াদ শেষ হয়ে আসছে। এখান থেকেই রিচার্জ করুন।';

  @override
  String get helpFund => 'টাকা চান বা পাঠান; যার নাম দেওয়া, তিনি অনুমোদন দেন।';

  @override
  String get helpWallets => 'কার কাছে কত ফান্ড আর হাতে কত ক্যাশ।';

  @override
  String get helpStaffMap => 'ডিউটিতে থাকা স্টাফ আর খোলা টিকেট ম্যাপে।';

  @override
  String get helpHr => 'অগ্রিম বা ছুটি চান, আর আগেরগুলো দেখুন।';

  @override
  String get helpDuty =>
      'ডিউটি শুরু আর শেষ করুন। শুধু ডিউটির সময় লোকেশন যায়।';

  @override
  String get helpTickets => 'সব সাপোর্ট টিকেট, অবস্থা আর কে দেখছেন।';

  @override
  String get helpOffers =>
      'আপনার কাছের কাজ। সময় শেষ হওয়ার আগে নিন বা না বলুন।';

  @override
  String get helpAssign => 'টিকেট বেছে কাছের টেকনিশিয়ানকে দিন।';

  @override
  String get helpChat =>
      'অ্যাপ আর পোর্টাল থেকে গ্রাহকের মেসেজ। এখানে উত্তর দিন, তারা সাথে সাথে দেখবেন।';

  @override
  String get helpSales => 'জিনিস স্ক্যান করুন, ক্লায়েন্ট বাছুন, টাকা নিন।';

  @override
  String get dashThisMonth => 'এ মাস';

  @override
  String get dashThisMonthHint => 'কালেকশন আর আয়, সাথে গত মাসের কালেকশন';

  @override
  String get dashCollection => 'কালেকশন';

  @override
  String get dashIncome => 'আয়';

  @override
  String get dashLastMonth => 'গত মাস (কালেকশন)';

  @override
  String get dashTotal => 'মোট';

  @override
  String get dashDaily => 'দৈনিক';

  @override
  String dashDay(int day) {
    return 'তারিখ $day';
  }

  @override
  String get dashByStatus => 'অবস্থা অনুযায়ী গ্রাহক';

  @override
  String get dashAttention => 'নজর দিতে হবে';

  @override
  String get dashAllClear => 'এখন কিছু দেখার নেই।';

  @override
  String get dashAdmin => 'অ্যাডমিন';

  @override
  String get dashReseller => 'রিসেলার';

  @override
  String get homeShortcuts => 'আজকের কাজ';

  @override
  String get clientProfile => 'প্রোফাইল';

  @override
  String get clientContact => 'যোগাযোগ';

  @override
  String get clientDevice => 'ONU / ডিভাইস';

  @override
  String get clientLineCheck => 'নেট নেই? চেক করুন';

  @override
  String get clientLineHint => 'লাইন এখন চালু কিনা দেখুন';

  @override
  String get clientLineTitle => 'লাইন চেক';

  @override
  String get clientGroupBilling => 'বিলিং';

  @override
  String get clientGroupSupport => 'সাপোর্ট';

  @override
  String get clientChange => 'বদলান';

  @override
  String get languageShortEn => 'EN';

  @override
  String get languageShortBn => 'বাং';

  @override
  String get navTagline => 'আইএসপি অপারেশন';

  @override
  String get refresh => 'রিফ্রেশ';

  @override
  String get webOffline => 'ERP খোলা যায়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।';

  @override
  String get webFailed => 'ERP-র পেজটি খোলা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get webFileFailed => 'ফাইলটি খোলা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get webNoPrint => 'এই পেজটি কম্পিউটার থেকে প্রিন্ট করুন।';

  @override
  String get webCopied => 'কপি হয়েছে';

  @override
  String get webCannotOpen => 'এই লিংক খোলার মতো অ্যাপ এই ফোনে নেই।';

  @override
  String get webChooseFile => 'ফাইল';

  @override
  String get webApp => 'অ্যাপ';

  @override
  String get dialogYes => 'হ্যাঁ';

  @override
  String get dialogOk => 'ঠিক আছে';

  @override
  String get dutyNoLocation =>
      'ডিউটি চলছে, কিন্তু ফোন লোকেশন দিচ্ছে না। GPS চালু করুন আর এই অ্যাপকে লোকেশনের অনুমতি দিন।';

  @override
  String get dutyOpenSettings => 'ফোনের সেটিংস খুলুন';

  @override
  String get barOnDuty => 'ডিউটি চলছে';

  @override
  String get barNoLocation => 'লোকেশন নেই';
}
