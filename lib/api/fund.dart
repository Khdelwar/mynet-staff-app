import 'json.dart';

/// A person or a ledger to choose from.
class FundChoice {
  const FundChoice({required this.id, required this.name});

  final int id;
  final String name;

  factory FundChoice.fromJson(Object? raw) {
    final m = asMap(raw);
    return FundChoice(
      id: toNum(m['id'])?.toInt() ?? 0,
      name: pickString(m, const ['name']) ?? '—',
    );
  }
}

/// STF-12: money asked from (`request`) or sent to (`send`) one person.
class FundRequestItem {
  const FundRequestItem({
    required this.id,
    this.isSend = false,
    this.madeByMe = false,
    this.from,
    this.to,
    this.amount,
    this.acceptedAmount,
    this.status,
    this.note,
    this.decisionNote,
    this.canDecide = false,
    this.canCancel = false,
  });

  final int id;
  final bool isSend;
  final bool madeByMe;
  final String? from;
  final String? to;
  final num? amount;
  final num? acceptedAmount;
  final String? status;
  final String? note;
  final String? decisionNote;
  final bool canDecide;
  final bool canCancel;

  factory FundRequestItem.fromJson(Object? raw) {
    final m = asMap(raw);
    final can = asMap(m['can']);
    return FundRequestItem(
      id: toNum(m['id'])?.toInt() ?? 0,
      isSend: m['type'] == 'send',
      madeByMe: m['made_by_me'] == true,
      from: pickString(asMap(m['from']), const ['name']),
      to: pickString(asMap(m['to']), const ['name']),
      amount: toNum(m['amount']),
      acceptedAmount: toNum(m['accepted_amount']),
      status: pickString(m, const ['status']),
      note: pickString(m, const ['note']),
      decisionNote: pickString(m, const ['decision_note']),
      canDecide: can['decide'] == true,
      canCancel: can['cancel'] == true,
    );
  }
}

class FundRequestPage {
  const FundRequestPage({
    this.requests = const [],
    this.page = 1,
    this.lastPage = 1,
    this.waiting = 0,
    this.canCreate = false,
    this.people = const [],
    this.ledgers = const [],
  });

  final List<FundRequestItem> requests;
  final int page;
  final int lastPage;
  final int waiting;
  final bool canCreate;
  final List<FundChoice> people;

  /// Filled only for an owner, who must choose one to accept.
  final List<FundChoice> ledgers;

  factory FundRequestPage.fromJson(Object? raw) {
    final m = asMap(raw);
    return FundRequestPage(
      requests: [
        for (final row in asList(m['requests'])) FundRequestItem.fromJson(row),
      ],
      page: toNum(m['page'])?.toInt() ?? 1,
      lastPage: toNum(m['last_page'])?.toInt() ?? 1,
      waiting: toNum(m['waiting'])?.toInt() ?? 0,
      canCreate: m['can_create'] == true,
      people: [for (final p in asList(m['people'])) FundChoice.fromJson(p)],
      ledgers: [for (final l in asList(m['ledgers'])) FundChoice.fromJson(l)],
    );
  }
}
