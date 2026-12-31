// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ISP Staff';

  @override
  String get loading => 'Loading…';

  @override
  String get retry => 'Try again';

  @override
  String get cancel => 'Cancel';

  @override
  String get back => 'Back';

  @override
  String get languageToggle => 'বাংলা';

  @override
  String get notConfigured =>
      'This app is not set up for sign-in. Ask the office for the right app.';

  @override
  String get serverLabel => 'ERP address';

  @override
  String get serverHint => 'bill.example.com';

  @override
  String get serverHelp =>
      'Your company\'s ERP web address. Ask the office if you don\'t know it.';

  @override
  String get serverInvalid =>
      'Enter an https web address, e.g. bill.example.com';

  @override
  String get serverNotErp =>
      'No ERP found at this address. Check it and try again.';

  @override
  String get serverChange => 'Change';

  @override
  String get offlineBanner => 'No internet connection';

  @override
  String get errNetwork =>
      'Can\'t reach the ERP. Check your connection and try again.';

  @override
  String get errGeneric => 'Something went wrong. Please try again.';

  @override
  String get fieldRequired => 'Required';

  @override
  String get loginTitle => 'Staff sign-in';

  @override
  String get loginIdentifier => 'Email or mobile number';

  @override
  String get loginIdentifierInvalid =>
      'Enter the ERP email, or a mobile like 01711000001.';

  @override
  String get loginEmailInvalid => 'Enter the email address from the ERP.';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginWrong => 'Email or password is incorrect.';

  @override
  String get loginHelp =>
      'Forgot your password? Ask the admin to set a new one.';

  @override
  String get showPassword => 'Show password';

  @override
  String get twoFactorTitle => 'Verification code';

  @override
  String get twoFactorCode => '6-digit code';

  @override
  String get twoFactorButton => 'Verify';

  @override
  String get twoFactorWrong => 'The code is wrong or has expired.';

  @override
  String get twoFactorSms => 'We sent a code by SMS.';

  @override
  String get twoFactorTelegram => 'We sent a code on Telegram.';

  @override
  String get twoFactorTotp => 'Open your authenticator app and enter its code.';

  @override
  String get tabHome => 'Home';

  @override
  String hello(String name) {
    return 'Hello, $name';
  }

  @override
  String get staffCode => 'Staff code';

  @override
  String get designation => 'Designation';

  @override
  String get roles => 'Roles';

  @override
  String get noStaffProfile =>
      'This login has no staff profile in HR. Ask the admin to link one.';

  @override
  String get homeLoadFailed => 'Couldn\'t load your details.';

  @override
  String get yourWork => 'Your work';

  @override
  String get featureCollection => 'Collections';

  @override
  String get featureDueList => 'Due collection';

  @override
  String get featureApprovals => 'Approvals';

  @override
  String get featureTickets => 'Support Tickets';

  @override
  String get featureClients => 'All Clients';

  @override
  String get featureChat => 'Support chat';

  @override
  String get featureHr => 'My advance / leave';

  @override
  String get comingSoon => 'Coming in the next update';

  @override
  String get noFeatures =>
      'Your role has no app features yet. Use the ERP website.';

  @override
  String get accountTitle => 'Account';

  @override
  String get email => 'Email';

  @override
  String get mobile => 'Mobile';

  @override
  String get language => 'Language';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockHint =>
      'Ask for fingerprint, face or screen lock when the app opens.';

  @override
  String get appLockUnsupported =>
      'This phone has no fingerprint, face or screen lock set up.';

  @override
  String get logout => 'Sign out';

  @override
  String get logoutConfirm => 'Sign out of this phone?';

  @override
  String get lockTitle => 'ISP Staff is locked';

  @override
  String get lockReason => 'Unlock ISP Staff';

  @override
  String get unlock => 'Unlock';

  @override
  String get sessionEnded => 'You were signed out. Sign in again.';

  @override
  String get featureDuty => 'Duty';

  @override
  String get dutyStatus => 'Duty';

  @override
  String get dutyOn => 'On duty';

  @override
  String get dutyOff => 'Off duty';

  @override
  String get dutyStart => 'Start duty';

  @override
  String get dutyEnd => 'End duty';

  @override
  String get dutyHours => 'Duty hours';

  @override
  String get dutyTimezone => 'Time zone';

  @override
  String get dutyDistance => 'Distance today';

  @override
  String dutyMeters(int meters) {
    return '$meters m';
  }

  @override
  String get dutyOutsideHours => 'Duty can only start during duty hours.';

  @override
  String get dutyStopped => 'Duty ended. Location has stopped.';

  @override
  String get dutyNotificationTitle => 'Staff app: location on';

  @override
  String get dutyNotificationBody =>
      'Location is shared only while you are on duty.';

  @override
  String get featureOffers => 'Job offers';

  @override
  String get featureAssign => 'Assign a technician';

  @override
  String get offersEmpty => 'No offers waiting.';

  @override
  String get offerAccept => 'Accept';

  @override
  String get offerReject => 'No';

  @override
  String offerSeconds(int seconds) {
    return '${seconds}s left';
  }

  @override
  String offerDistance(int meters) {
    return '$meters m away';
  }

  @override
  String offerTicket(int id) {
    return 'Ticket #$id';
  }

  @override
  String offerAccepted(int id) {
    return 'You took ticket #$id.';
  }

  @override
  String get assignNoTickets => 'No open tickets to assign.';

  @override
  String get assignTicketId => 'Ticket number';

  @override
  String get assignLookup => 'Show nearest';

  @override
  String assignForTicket(int id) {
    return 'Nearest for ticket #$id';
  }

  @override
  String get assignNobody => 'Nobody on duty nearby.';

  @override
  String assignScore(String score) {
    return 'Score $score';
  }

  @override
  String assignEta(int minutes) {
    return '$minutes min';
  }

  @override
  String get assignBusy => 'Busy';

  @override
  String get assignSameArea => 'Same area';

  @override
  String get assignButton => 'Assign';

  @override
  String assignDone(String name) {
    return 'Assigned to $name.';
  }

  @override
  String get assignOffer => 'Offer to the nearest';

  @override
  String offerStarted(String name) {
    return 'Offered to $name.';
  }

  @override
  String get offerNobody => 'Nobody left to offer. The office has been told.';

  @override
  String get ticketsSearch => 'Name, ID or phone';

  @override
  String get ticketsActive => 'Open';

  @override
  String get ticketsDone => 'Finished';

  @override
  String get ticketsAny => 'Any status';

  @override
  String get ticketsMine => 'My tickets';

  @override
  String get ticketsAll => 'Everyone\'s tickets';

  @override
  String get ticketsEmpty => 'No tickets here.';

  @override
  String get loadMore => 'Load more';

  @override
  String get overdue => 'Over SLA';

  @override
  String get ticketStatus => 'Status';

  @override
  String get statusOpen => 'Open';

  @override
  String get statusAssigned => 'Assigned';

  @override
  String get statusScheduled => 'Scheduled';

  @override
  String get statusOnTheWay => 'On the way';

  @override
  String get statusInProgress => 'Working';

  @override
  String get statusResolved => 'Resolved';

  @override
  String get statusReopened => 'Reopened';

  @override
  String get statusClosed => 'Closed';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityUrgent => 'Urgent';

  @override
  String get pushPriority => 'Priority';

  @override
  String pushTicketTitle(int id) {
    return 'Ticket #$id';
  }

  @override
  String get outcomeDone => 'Done';

  @override
  String get outcomeNoIssue => 'No issue';

  @override
  String get outcomeDuplicate => 'Duplicate';

  @override
  String get outcomeCancelled => 'Cancelled';

  @override
  String get roleMain => 'Main';

  @override
  String get roleHelper => 'Helper';

  @override
  String get ticketDescription => 'Details';

  @override
  String get ticketComments => 'Notes';

  @override
  String get ticketNoComments => 'No notes yet.';

  @override
  String get ticketNote => 'Note';

  @override
  String get ticketSend => 'Save';

  @override
  String get ticketNewConnectionHint =>
      'A new connection closes only with the client\'s PPPoE ID in the note.';

  @override
  String get ticketAwayTitle => 'Away from the house';

  @override
  String get ticketAwayHint =>
      'Why are you finishing from here? (at least 5 characters)';

  @override
  String get ticketFinishDistance => 'Distance from the house';

  @override
  String ticketMeters(int meters) {
    return '$meters m';
  }

  @override
  String get clientCode => 'Client ID';

  @override
  String get clientAddress => 'Address';

  @override
  String get clientPppoe => 'PPPoE';

  @override
  String get onuSn => 'ONU serial';

  @override
  String get onuMac => 'ONU MAC';

  @override
  String get onuPort => 'PON port';

  @override
  String get ticketCall => 'Call';

  @override
  String get ticketMap => 'Map';

  @override
  String get ticketLocation => 'Save house GPS';

  @override
  String get ticketSaveLocation => 'Save this spot as the client\'s house?';

  @override
  String get ticketLocationSaved => 'House location saved.';

  @override
  String get ticketLocationDenied =>
      'Location is off. Turn it on and try again.';

  @override
  String get ticketLocationMock =>
      'This looks like a fake GPS. Turn it off before saving the house.';

  @override
  String get ticketDbm => 'Check dBm';

  @override
  String get ticketDbmRx => 'RX dBm';

  @override
  String get ticketDbmTx => 'TX dBm';

  @override
  String get ticketDbmLevel => 'Level';

  @override
  String get ticketTakePhoto => 'Camera';

  @override
  String get ticketAddPhoto => 'Gallery';

  @override
  String ticketPhotoCount(int count) {
    return '$count photo(s)';
  }

  @override
  String get ticketPhotoLimit => 'A note can have up to 5 photos.';

  @override
  String get ticketPhotoTooBig => 'That photo is larger than 5 MB.';

  @override
  String get ticketCommentKept =>
      'No internet. The note stays on this phone and will be sent later.';

  @override
  String get pushNotice => 'New notification';

  @override
  String get pushOpen => 'Open';

  @override
  String get pushTicketAssigned => 'This ticket was assigned to you.';

  @override
  String get pushTicketHelper => 'You were added as a helper on this ticket.';

  @override
  String get pushTicketUnassigned =>
      'Nobody took this ticket. It is back with the office.';

  @override
  String get pushOfferTitle => 'Ticket offer';

  @override
  String get pushOfferBody => 'A nearby ticket was offered to you.';

  @override
  String get pushFromNotification => 'Opened from a notification.';

  @override
  String get devicesTitle => 'My phones';

  @override
  String get devicesEmpty => 'No phones are signed in.';

  @override
  String get devicesUnnamed => 'Phone';

  @override
  String get devicesThisPhone => 'This phone';

  @override
  String get devicesSignOut => 'Sign out';

  @override
  String get devicesSignOutThis =>
      'Sign this phone out? You will need to sign in again.';

  @override
  String get devicesSignOutOther =>
      'Sign that phone out? It will stop receiving staff notifications.';

  @override
  String get clientsSearch => 'Name, ID, phone, PPPoE or ONU';

  @override
  String get clientsEmpty => 'No clients.';

  @override
  String get clientsMore => 'More';

  @override
  String get clientsCode => 'ID';

  @override
  String get clientsAddress => 'Address';

  @override
  String get clientsStatus => 'Status';

  @override
  String get clientsPackage => 'Package';

  @override
  String get clientsPrice => 'Price';

  @override
  String get clientsExpiry => 'Expiry';

  @override
  String get clientsDue => 'Due';

  @override
  String get clientsAdvance => 'Advance';

  @override
  String get clientsBalance => 'Balance';

  @override
  String get clientsPppoe => 'PPPoE';

  @override
  String get clientsNid => 'NID';

  @override
  String get clientsPop => 'POP';

  @override
  String get clientsRouter => 'Router';

  @override
  String get clientsOnu => 'ONU';

  @override
  String get clientsRx => 'Last RX dBm';

  @override
  String get clientsConnection => 'Line status';

  @override
  String get clientsOnline => 'The line is online.';

  @override
  String get clientsOffline => 'The line is offline.';

  @override
  String clientsDisconnects(int count) {
    return '$count disconnects in 24 hours';
  }

  @override
  String get clientsOpenTickets => 'Open tickets';

  @override
  String get clientsPayments => 'Recent payments';

  @override
  String get chatsSearch => 'Client name, ID or phone';

  @override
  String get chatsEmpty => 'No conversations.';

  @override
  String chatsUnread(int count) {
    return '$count new';
  }

  @override
  String get chatsReply => 'Reply';

  @override
  String get collectionToday => 'Collected today';

  @override
  String get collectionInHand => 'Cash in hand';

  @override
  String get collectionNotHanded => 'Not handed over';

  @override
  String get collectionExpenseLeft => 'Left for expenses';

  @override
  String get collectionHold => 'Hand over cash before taking more.';

  @override
  String get collectionCash => 'Take cash';

  @override
  String get collectionExpense => 'Expense';

  @override
  String get collectionHandover => 'Hand over';

  @override
  String get collectionCashOwner => 'Cash owner';

  @override
  String get collectionDigitalOwner => 'Digital owner';

  @override
  String get collectionGateway => 'bKash / Nagad';

  @override
  String get collectionSearch => 'Name, ID, phone or PPPoE';

  @override
  String get collectionMore => 'More';

  @override
  String get collectionAmount => 'Amount';

  @override
  String get collectionNote => 'Note';

  @override
  String get collectionTxn => 'TrxID';

  @override
  String get collectionSave => 'Save';

  @override
  String get collectionReceipt => 'Receipt';

  @override
  String get collectionApproval => 'Approval';

  @override
  String get collectionPaidSms => 'Paid SMS';

  @override
  String get collectionSmsLater =>
      'The client is told after the office approves.';

  @override
  String get dueEmpty => 'Nobody is on the due list.';

  @override
  String get approvalsEmpty => 'Nothing is waiting for you.';

  @override
  String get approvalsApprove => 'Approve';

  @override
  String get featureDashboard => 'Dashboard';

  @override
  String get featureExpiring => 'Expiring clients';

  @override
  String get featureSales => 'Sell / Scan';

  @override
  String get featureWallet => 'My Wallet';

  @override
  String get workAdjustment => 'Package change';

  @override
  String get workAdvances => 'Advances';

  @override
  String get workAmount => 'Amount';

  @override
  String get workAskAdvance => 'Ask for advance';

  @override
  String get workAskLeave => 'Ask for leave';

  @override
  String get workAttendance => 'Attendance';

  @override
  String get workAvailable => 'Can spend';

  @override
  String get workAwaitingClient => 'Waiting for client ID';

  @override
  String get workCableMetres => 'Cable (metres)';

  @override
  String get workCannotInstall =>
      'Install details cannot be given on this ticket now (only the assigned technician, while the client is pending).';

  @override
  String get workClientSearch => 'Name, ID, phone or PPPoE';

  @override
  String get workClientsAdvance => 'Clients\' advance held';

  @override
  String get workCodeHint => 'Serial, barcode or SKU';

  @override
  String workConfirmRecharge(String amount, int months) {
    return 'Recharge for $months month(s), ৳ $amount?';
  }

  @override
  String get workCreditAlert => 'Your credit is nearly used up.';

  @override
  String get workCreditLimit => 'Credit limit';

  @override
  String get workCreditUsed => 'Credit used';

  @override
  String workDaysLeft(int days) {
    return '$days days left';
  }

  @override
  String get workEnterQuantity => 'Enter a quantity for at least one part.';

  @override
  String get workFillAll => 'Fill in everything needed.';

  @override
  String get workForNewConnection => 'For a new connection (client ID later)';

  @override
  String get workGiveClientId => 'Give ID';

  @override
  String get workInStock => 'In stock';

  @override
  String get workInstall => 'New line install';

  @override
  String get workInstallHint =>
      'Saving turns the line on and resolves the ticket.';

  @override
  String get workInstallSaved => 'Install saved.';

  @override
  String get workLateMinutes => 'Late (minutes)';

  @override
  String get workLeaves => 'Leave';

  @override
  String get workMaterials => 'Materials used';

  @override
  String get workMethod => 'Method';

  @override
  String get workMonths => 'Months';

  @override
  String get workNewExpiry => 'New expiry';

  @override
  String get dashboardHelp =>
      'The same numbers as the ERP dashboard. Pull down to refresh.';

  @override
  String get workNoDashboard => 'No dashboard boxes for your login.';

  @override
  String get workNoExpiring => 'No clients expiring.';

  @override
  String get workNoMaterials => 'Nothing used on this ticket yet.';

  @override
  String get workNoSales => 'No sales yet.';

  @override
  String get workNoteOptional => 'Note (optional)';

  @override
  String get workOk => 'OK';

  @override
  String get workOldExpiry => 'Old expiry';

  @override
  String get workPayBank => 'Bank';

  @override
  String get workPayCash => 'Cash';

  @override
  String get workPayDigital => 'Digital';

  @override
  String get workPayDue => 'Due';

  @override
  String get workPayTotal => 'To pay';

  @override
  String get workPickClient => 'Choose client';

  @override
  String get workPonPort => 'PON port';

  @override
  String get workPrice => 'Price';

  @override
  String get workPurpose => 'Purpose';

  @override
  String get workPurposeLineWork => 'Line work';

  @override
  String get workPurposeNewConnection => 'New connection';

  @override
  String get workPurposeOther => 'Other';

  @override
  String get workPurposeRepair => 'Repair';

  @override
  String get workPurposeShift => 'Shifting';

  @override
  String get workQuantity => 'Qty';

  @override
  String get workReason => 'Reason';

  @override
  String get workReceiptAdded => 'Receipt photo added';

  @override
  String get workReceiptPhoto => 'Receipt photo';

  @override
  String get workRecentSales => 'My last sales';

  @override
  String get workRecharge => 'Recharge';

  @override
  String workRechargeDone(String expiry) {
    return 'Recharged. New expiry: $expiry';
  }

  @override
  String get workRechargePending =>
      'This client must be completed on the website first.';

  @override
  String get workRequestSent => 'Request sent.';

  @override
  String get workSave => 'Save';

  @override
  String get workSaved => 'Saved.';

  @override
  String get workScan => 'Scan / type code';

  @override
  String get workSell => 'Sell';

  @override
  String get workSold => 'Sold.';

  @override
  String get workSoldCash => 'Sold. The cash goes into your day-end handover.';

  @override
  String get workTransactions => 'Transactions';

  @override
  String get workUseParts => 'Use parts';

  @override
  String get workWalletAfter => 'Wallet after';

  @override
  String get workWalletBalance => 'Wallet balance';

  @override
  String get workWalletCharge => 'From wallet';

  @override
  String workWithinDays(int days) {
    return '$days d';
  }

  @override
  String get approvalsAcceptAmount => 'Amount to accept (all or part)';

  @override
  String get approvalsExpenses => 'Expenses';

  @override
  String get approvalsHandovers => 'Handovers';

  @override
  String get approvalsReject => 'Reject';

  @override
  String get approvalsRejectNote => 'Why? (required)';

  @override
  String collectionMetres(int metres) {
    return '$metres m away';
  }

  @override
  String get collectionNearMe => 'Near me with due';

  @override
  String get collectionNoLocation => 'Location is off or not allowed.';

  @override
  String get supportCategory => 'Category';

  @override
  String get supportClient => 'Client';

  @override
  String get supportClientSaved => 'Client saved.';

  @override
  String get supportDetailsOptional => 'Details (optional)';

  @override
  String get supportNameOptional => 'Name (optional)';

  @override
  String get supportNewClient => 'New client';

  @override
  String get supportNewClientHint =>
      'Without a POP the client waits as pending; with a POP the line goes on now.';

  @override
  String get supportNewTicket => 'New ticket';

  @override
  String get supportPhoneOptional => 'Mobile (optional)';

  @override
  String get supportPopOptional => 'POP (optional)';

  @override
  String get supportPppoePassword => 'PPPoE password';

  @override
  String get supportPppoeUser => 'PPPoE username';

  @override
  String get supportSubject => 'Subject';

  @override
  String get supportTicketOpened => 'Ticket opened.';

  @override
  String get scanTitle => 'Scan code';

  @override
  String get scanTorch => 'Torch';

  @override
  String get scanCameraOff =>
      'The camera is off or not allowed. Type the code instead.';

  @override
  String get collectionShareReceipt => 'Share receipt';

  @override
  String get payslipTitle => 'My payslips';

  @override
  String get payslipNone =>
      'No payslip yet. It shows once the month\'s payroll is approved.';

  @override
  String get payslipEarnings => 'Earnings';

  @override
  String get payslipDeductions => 'Deductions';

  @override
  String get payslipNet => 'Net salary';

  @override
  String get payslipPayment => 'Payment';

  @override
  String get payslipPaidOn => 'Paid on';

  @override
  String get payslipDays => 'Days';

  @override
  String get payslipSharePdf => 'Share PDF';

  @override
  String get payslipBasic => 'Basic';

  @override
  String get payslipAllowance => 'Allowance';

  @override
  String get payslipBonus => 'Bonus';

  @override
  String get payslipAttendanceBonus => 'Attendance bonus';

  @override
  String get payslipOvertime => 'Overtime';

  @override
  String get payslipLate => 'Late penalty';

  @override
  String get payslipAbsent => 'Absent deduction';

  @override
  String get payslipOther => 'Other deduction';

  @override
  String get payslipAdvance => 'Advance adjusted';

  @override
  String get payslipWorkingDays => 'Working days';

  @override
  String get payslipPresentDays => 'Present';

  @override
  String get payslipAbsentDays => 'Absent';

  @override
  String get payslipLateDays => 'Late';

  @override
  String get payslipOvertimeMinutes => 'Overtime (minutes)';

  @override
  String get collectionPickClient => 'Pick the client first.';

  @override
  String get collectionEnterAmount => 'Enter the amount.';

  @override
  String get collectionEnterTxn => 'Enter the TrxID.';

  @override
  String get collectionEnterNote => 'Write what the expense was for.';

  @override
  String get collectionSaving => 'Saving…';

  @override
  String get collectionSaved => 'Saved. The money is taken.';

  @override
  String get collectionAlreadySaved =>
      'This was already saved before; it was not saved twice.';

  @override
  String get collectionAnother => 'Take another';

  @override
  String get collectionDone => 'Done';

  @override
  String get collectionNoClients => 'No client found.';

  @override
  String get collectionChange => 'Change';

  @override
  String get collectionDue => 'Due';

  @override
  String get collectionFind => 'Search';

  @override
  String get collectionStatusPending => 'Waiting for office approval';

  @override
  String get collectionStatusApproved => 'Approved';

  @override
  String get collectionExpenseSaved => 'Expense saved and sent for approval.';

  @override
  String get collectionHandoverSaved =>
      'Handover sent. Waiting for the owner to accept.';

  @override
  String get clientsFilter => 'Filter';

  @override
  String get clientsAny => 'Any';

  @override
  String get clientsClear => 'Clear';

  @override
  String get clientsApply => 'Show';

  @override
  String get clientsFilterStatus => 'Status';

  @override
  String get clientsFilterZone => 'Zone';

  @override
  String get clientsFilterRouter => 'Router';

  @override
  String get clientsFilterPackage => 'Package';

  @override
  String get clientsFilterReseller => 'Reseller';

  @override
  String get clientsFilterPolicy => 'Billing policy';

  @override
  String get clientsFilterType => 'Client type';

  @override
  String get clientsSort => 'Sort by';

  @override
  String get clientsSortOrder => 'Order';

  @override
  String get clientsSortDesc => 'High to low / newest first';

  @override
  String get clientsSortAsc => 'Low to high / A to Z';

  @override
  String get clientsSortNewest => 'Newest';

  @override
  String get clientsSortName => 'Name';

  @override
  String get clientsSortClientId => 'Client ID';

  @override
  String get clientsSortPackage => 'Package';

  @override
  String get clientsSortExpiry => 'Expiry';

  @override
  String get clientsSortStatus => 'Status';

  @override
  String clientsTotal(int count) {
    return '$count clients';
  }

  @override
  String get featureStaffMap => 'Staff map';

  @override
  String get mapIntro =>
      'Staff appear here only while on duty in the staff app. Outside duty hours nothing is recorded. The map refreshes every 30 seconds.';

  @override
  String get mapFree => 'Free';

  @override
  String get mapBusy => 'On a ticket';

  @override
  String get mapStale => 'No signal';

  @override
  String get mapLegendTicket => 'Open ticket';

  @override
  String mapOnDuty(int count) {
    return 'On duty ($count)';
  }

  @override
  String get mapNobody => 'Nobody is on duty right now.';

  @override
  String mapSeenAgo(int minutes) {
    return '$minutes min ago';
  }

  @override
  String get mapNoPoint => 'no location yet';

  @override
  String get mapDistance => 'Travelled this duty';

  @override
  String get mapClosedToday => 'Tickets finished today';

  @override
  String get mapOnDutySince => 'On duty since';

  @override
  String get mapBattery => 'Battery';

  @override
  String mapSuspicious(int count) {
    return '$count location points today looked fake or wrong (mock GPS, poor accuracy or an impossible jump). They are not used.';
  }

  @override
  String get mapTicket => 'Ticket';

  @override
  String get mapLoadFailed => 'Could not load the map.';

  @override
  String get mapShowAll => 'Show everyone';

  @override
  String get featureStock => 'Inventory';

  @override
  String get stockHelp =>
      'The ERP\'s stock lists. View only; stock moves from tickets, scan and sale.';

  @override
  String get stockTabMine => 'With me';

  @override
  String get stockTabAll => 'All stock';

  @override
  String get stockInHand => 'In my hand';

  @override
  String get stockNothingInHand => 'You hold no stock right now.';

  @override
  String get stockOfficeParts => 'In the office (parts)';

  @override
  String get stockNoOfficeParts => 'No parts in the office right now.';

  @override
  String stockLowAlerts(int count) {
    return '$count things are low (under their limit).';
  }

  @override
  String get stockSearch => 'Search serial, MAC, model or client';

  @override
  String get stockAllCategories => 'All categories';

  @override
  String stockItems(int count) {
    return 'Items ($count)';
  }

  @override
  String stockParts(int count) {
    return 'Parts ($count)';
  }

  @override
  String get stockNoItems => 'Nothing found.';

  @override
  String get stockMore => 'Show more';

  @override
  String get stockLow => 'Low';

  @override
  String get stockUseOnly => 'Use only';

  @override
  String get stockLoadFailed => 'Could not load stock.';

  @override
  String get stockAllStatuses => 'All';

  @override
  String get featureOlt => 'OLT Monitor';

  @override
  String get oltHelp => 'The ERP\'s OLT pages. View only.';

  @override
  String get oltOnus => 'ONUs';

  @override
  String get oltOnline => 'Online';

  @override
  String get oltOffline => 'Offline';

  @override
  String get oltWeak => 'Weak Rx';

  @override
  String get oltUnreachable => 'Unreachable';

  @override
  String get oltInactive => 'Off';

  @override
  String get oltAlerts => 'Recent alerts';

  @override
  String oltUnmatched(int count) {
    return 'Unmatched ONUs ($count)';
  }

  @override
  String get oltNone => 'No OLTs.';

  @override
  String get oltPorts => 'PON ports';

  @override
  String get oltPortDead => 'Whole port down';

  @override
  String get oltFilterAll => 'All ONUs';

  @override
  String get oltFilterGood => 'Good';

  @override
  String get oltFilterWarning => 'Warning';

  @override
  String get oltFilterCritical => 'Critical';

  @override
  String get oltFilterDown => 'Down';

  @override
  String get oltFilterWeak => 'Weak Rx';

  @override
  String get oltSort => 'Sort';

  @override
  String get oltSortPon => 'Port';

  @override
  String get oltSortRx => 'Rx';

  @override
  String get oltSortDistance => 'Distance';

  @override
  String get oltSortUptime => 'Uptime';

  @override
  String get oltSortStatus => 'Status';

  @override
  String oltAvgRx(String rx) {
    return 'Average Rx: $rx dBm';
  }

  @override
  String get oltNoOnus => 'No ONUs found.';

  @override
  String get oltMore => 'Show more';

  @override
  String get oltSearchOnu => 'Serial, MAC, port or description';

  @override
  String get oltLoadFailed => 'Could not load the OLT data.';

  @override
  String get oltNoClient => 'No client';

  @override
  String get featureFiber => 'Fiber & GIS';

  @override
  String get fiberHelp =>
      'The ERP\'s Fiber & GIS map. View only; adding or editing is on the web.';

  @override
  String get fiberPole => 'Pole';

  @override
  String get fiberJoint => 'Joint';

  @override
  String get fiberSplitter => 'Splitter';

  @override
  String get fiberClient => 'Client';

  @override
  String get fiberCut => 'Cut';

  @override
  String get fiberRoute => 'Route';

  @override
  String fiberOpenCuts(int count) {
    return 'Open cuts ($count)';
  }

  @override
  String get fiberNoCuts => 'No open cuts right now.';

  @override
  String fiberClientsLimit(int shown, int total) {
    return 'Showing $shown of $total clients on the map.';
  }

  @override
  String get fiberLoadFailed => 'Could not load the fiber map.';

  @override
  String get fiberOpenTicket => 'Open ticket';

  @override
  String get fiberShowOnMap => 'Show on map';

  @override
  String get fiberName => 'Name';

  @override
  String get fiberStatus => 'Status';

  @override
  String get fiberRatio => 'Ratio';

  @override
  String get fiberOlt => 'OLT';

  @override
  String get fiberPon => 'PON';

  @override
  String get fiberPorts => 'Ports (used/total)';

  @override
  String get fiberFrom => 'From';

  @override
  String get fiberTo => 'To';

  @override
  String get fiberLength => 'Length';

  @override
  String get fiberReported => 'Reported';

  @override
  String get fiberPppoe => 'PPPoE';

  @override
  String get fiberActive => 'Active';

  @override
  String get fiberInactive => 'Inactive';

  @override
  String get fiberPlanned => 'Planned';

  @override
  String get featureFund => 'Fund';

  @override
  String get fundNew => 'New';

  @override
  String get fundTabMine => 'Waiting for me';

  @override
  String get fundTabSent => 'History';

  @override
  String get fundEmpty => 'Nothing here.';

  @override
  String get fundMore => 'Show more';

  @override
  String get fundAsk => 'Ask for money';

  @override
  String get fundSend => 'Send money';

  @override
  String get fundPerson => 'Choose a person';

  @override
  String get fundAmount => 'Amount';

  @override
  String get fundNote => 'Note (what it is for)';

  @override
  String get fundSubmit => 'Send for approval';

  @override
  String get fundHelp => 'Nothing moves until that person accepts.';

  @override
  String get fundSaved => 'Sent. It waits for their answer.';

  @override
  String get fundAccept => 'Accept';

  @override
  String get fundTakeBack => 'Take back';

  @override
  String get fundReason => 'Their note';

  @override
  String get fundLedgerFrom => 'Pay from';

  @override
  String get fundLedgerInto => 'Receive into';

  @override
  String get fundNeedPerson => 'Choose a person first.';

  @override
  String get fundNeedAmount => 'Write the amount.';

  @override
  String get fundNeedLedger => 'Choose the ledger.';

  @override
  String get fundPending => 'Waiting';

  @override
  String get fundApproved => 'Accepted';

  @override
  String get fundRejected => 'Rejected';

  @override
  String get fundCancelled => 'Taken back';

  @override
  String fundPartial(String amount) {
    return 'Partly accepted: ৳$amount';
  }

  @override
  String fundAsksYou(String amount, String name) {
    return '$name asks you for ৳$amount';
  }

  @override
  String fundSendsYou(String amount, String name) {
    return '$name sends you ৳$amount';
  }

  @override
  String fundYouAsked(String amount, String name) {
    return 'You asked $name for ৳$amount';
  }

  @override
  String fundYouSent(String amount, String name) {
    return 'You sent ৳$amount to $name';
  }

  @override
  String get ticketLine => 'Line details';

  @override
  String get clientActive => 'Active';

  @override
  String get clientExpired => 'Expired';

  @override
  String get clientPartialPaid => 'Partly paid';

  @override
  String get clientDisabled => 'Disabled';

  @override
  String get clientGraced => 'Extra time';

  @override
  String get clientLeft => 'Left';

  @override
  String get clientPending => 'Pending';

  @override
  String get walletMine => 'My wallet';

  @override
  String get walletBalance => 'Total in the wallet';

  @override
  String get walletOfficeOwes => 'Office owes';

  @override
  String get walletStaffTotal => 'With all staff';

  @override
  String get walletCash => 'Cash in hand';

  @override
  String get walletFund => 'Fund';

  @override
  String get walletFundButton => 'Ask / send fund';

  @override
  String get walletLines => 'Latest lines';

  @override
  String get walletNoLines => 'No lines yet.';

  @override
  String get walletSearch => 'Name or role';

  @override
  String get walletNone => 'No wallet found.';

  @override
  String get clientPackage => 'Change package';

  @override
  String get clientNewPackage => 'New package';

  @override
  String get clientPackageUp => 'Added to the due';

  @override
  String get clientPackageDown => 'Goes to the advance';

  @override
  String get clientDaysLeft => 'Days left';

  @override
  String get clientPackageFree => 'No money moves for this change.';

  @override
  String get clientNoDowngrade => 'A cheaper package is not allowed.';

  @override
  String get clientDiscount => 'Discount';

  @override
  String get clientDiscountHelp =>
      'Taken off the bill every time. Write 0 to stop it.';

  @override
  String get clientNote => 'Note';

  @override
  String get noteKind => 'Kind';

  @override
  String get noteInformation => 'Information';

  @override
  String get notePromise => 'Will pay on';

  @override
  String get noteComplain => 'Complaint';

  @override
  String get noteFeedback => 'Feedback';

  @override
  String get noteOnu => 'ONU return';

  @override
  String get noteOther => 'Other';

  @override
  String get clientNeedNote => 'Write the note.';

  @override
  String get clientNeedDay => 'Choose the day.';

  @override
  String get clientSms => 'SMS';

  @override
  String get clientSmsText => 'What to send';

  @override
  String get clientSmsSend => 'Send SMS';

  @override
  String get clientHistory => 'History';

  @override
  String get historyAccount => 'Bills and payments';

  @override
  String get historyActivity => 'Changes';

  @override
  String get historyEmpty => 'Nothing here yet.';

  @override
  String clientChangesLeft(String count) {
    return 'Changes left this month: $count';
  }

  @override
  String get navSearch => 'Search menu…';

  @override
  String get navSearchNone => 'Nothing in the menu matches.';

  @override
  String get navOpen => 'Menu';

  @override
  String get navClose => 'Close menu';

  @override
  String get navWallets => 'Wallets';

  @override
  String get secOverview => 'Overview';

  @override
  String get secApprovals => 'Approvals';

  @override
  String get secCustomers => 'Customers';

  @override
  String get secBilling => 'Billing';

  @override
  String get secResellers => 'Resellers';

  @override
  String get secAccounts => 'Accounts';

  @override
  String get secHr => 'HR Management';

  @override
  String get secTickets => 'Tickets';

  @override
  String get secNetwork => 'Network';

  @override
  String get secOltFiber => 'OLT & Fiber';

  @override
  String get secSms => 'SMS';

  @override
  String get secInventory => 'Inventory';

  @override
  String get secSystem => 'System';

  @override
  String get headerSearch => 'Find a client';

  @override
  String get headerSearchHint =>
      'Type at least 2 letters of the name, ID, phone or PPPoE.';

  @override
  String get headerProfile => 'Profile';

  @override
  String get pendingTitle => 'Waiting for you';

  @override
  String get pendingNone => 'Nothing waiting.';

  @override
  String get helpClients => 'Search, filter by POP, package or status.';

  @override
  String get helpDue => 'Who owes money, and how much, by POP.';

  @override
  String get helpApprovals =>
      'Cash handovers and expenses waiting for an approver.';

  @override
  String get helpCollection =>
      'Recharge clients and record cash here. Field cash stays in hand until handover.';

  @override
  String get helpResellerWallet => 'Your balance and recharges.';

  @override
  String get helpExpiring =>
      'Clients about to expire. Recharge them from here.';

  @override
  String get helpFund => 'Ask for money or send it; the named person approves.';

  @override
  String get helpWallets => 'Who holds how much fund and cash.';

  @override
  String get helpStaffMap => 'Staff on duty and open tickets on the map.';

  @override
  String get helpHr => 'Ask for an advance or leave, and see your history.';

  @override
  String get helpDuty =>
      'Start and end your duty. Location is sent only while on duty.';

  @override
  String get helpTickets =>
      'All support tickets, their status and who is on them.';

  @override
  String get helpOffers =>
      'Jobs near you. Accept or decline before the time runs out.';

  @override
  String get helpAssign => 'Pick a ticket and give it to a technician nearby.';

  @override
  String get helpChat =>
      'Messages from clients in the app and portal. Reply here; they see it at once.';

  @override
  String get helpSales => 'Scan an item, pick the client, take payment.';

  @override
  String get dashThisMonth => 'This month';

  @override
  String get dashThisMonthHint =>
      'Collection and income, with last month\'s collection';

  @override
  String get dashCollection => 'Collection';

  @override
  String get dashIncome => 'Income';

  @override
  String get dashLastMonth => 'Last month (collection)';

  @override
  String get dashTotal => 'Total';

  @override
  String get dashDaily => 'Daily';

  @override
  String dashDay(int day) {
    return 'Day $day';
  }

  @override
  String get dashByStatus => 'Clients by status';

  @override
  String get dashAttention => 'Needs attention';

  @override
  String get dashAllClear => 'Nothing to look at now.';

  @override
  String get dashAdmin => 'Admin';

  @override
  String get dashReseller => 'Reseller';

  @override
  String get homeShortcuts => 'Today\'s work';

  @override
  String get clientProfile => 'Profile';

  @override
  String get clientContact => 'Contact';

  @override
  String get clientDevice => 'ONU / device';

  @override
  String get clientLineCheck => 'No internet? Check';

  @override
  String get clientLineHint => 'See if the line is up now';

  @override
  String get clientLineTitle => 'Line check';

  @override
  String get clientGroupBilling => 'Billing';

  @override
  String get clientGroupSupport => 'Support';

  @override
  String get clientChange => 'Change';

  @override
  String get languageShortEn => 'EN';

  @override
  String get languageShortBn => 'বাং';

  @override
  String get navTagline => 'ISP Operations';

  @override
  String get refresh => 'Refresh';

  @override
  String get webOffline =>
      'The ERP could not be opened. Check your internet and try again.';

  @override
  String get webFailed => 'The ERP page could not be opened. Try again.';

  @override
  String get webFileFailed => 'The file could not be opened. Try again.';

  @override
  String get webNoPrint => 'Print this page from a computer.';

  @override
  String get webCopied => 'Copied';

  @override
  String get webCannotOpen => 'This phone has no app to open that link.';

  @override
  String get webChooseFile => 'File';

  @override
  String get webApp => 'App';

  @override
  String get dialogYes => 'Yes';

  @override
  String get dialogOk => 'OK';

  @override
  String get dutyNoLocation =>
      'You are on duty, but this phone is not giving its location. Turn on GPS and allow location for this app.';

  @override
  String get dutyOpenSettings => 'Open phone settings';

  @override
  String get barOnDuty => 'On duty';

  @override
  String get barNoLocation => 'No location';
}
