import 'json.dart';

/// STF-13: one person's wallet, as the ERP's Wallets page.
class Wallet {
  const Wallet({
    required this.userId,
    this.name,
    this.roles,
    this.isReseller = false,
    this.balance,
    this.fund,
    this.cash,
  });

  final int userId;
  final String? name;
  final String? roles;
  final bool isReseller;

  /// Staff: fund + cash in hand; below zero the office owes them.
  final num? balance;
  final num? fund;
  final num? cash;

  factory Wallet.fromJson(Object? raw) {
    final m = asMap(raw);
    final user = asMap(m['user']);
    return Wallet(
      userId: toNum(user['id'])?.toInt() ?? 0,
      name: pickString(user, const ['name']),
      roles: pickString(user, const ['roles']),
      isReseller: m['kind'] == 'reseller',
      balance: toNum(m['balance']),
      fund: toNum(m['fund']),
      cash: toNum(m['cash']),
    );
  }
}

/// The home box.
class WalletSummary {
  const WalletSummary({this.mine, this.seesAll = false, this.staffTotal});

  final Wallet? mine;
  final bool seesAll;
  final num? staffTotal;

  factory WalletSummary.fromJson(Object? raw) {
    final m = asMap(raw);
    return WalletSummary(
      mine: m['mine'] == null ? null : Wallet.fromJson(m['mine']),
      seesAll: m['sees_all'] == true,
      staffTotal: toNum(m['staff_total']),
    );
  }
}

class WalletLine {
  const WalletLine({this.date, this.title, this.reference, this.amount});

  final String? date;
  final String? title;
  final String? reference;

  /// Signed: more in the wallet, or less.
  final num? amount;

  factory WalletLine.fromJson(Object? raw) {
    final m = asMap(raw);
    return WalletLine(
      date: pickString(m, const ['date']),
      title: pickString(m, const ['title']),
      reference: pickString(m, const ['reference']),
      amount: toNum(m['amount']),
    );
  }
}

class WalletStatement {
  const WalletStatement({required this.wallet, this.lines = const []});

  final Wallet wallet;
  final List<WalletLine> lines;

  factory WalletStatement.fromJson(Object? raw) {
    final m = asMap(raw);
    return WalletStatement(
      wallet: Wallet.fromJson(m['wallet']),
      lines: [for (final x in asList(m['lines'])) WalletLine.fromJson(x)],
    );
  }
}
