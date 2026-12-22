import 'package:flutter_test/flutter_test.dart';
import 'package:toolsnap_mobile/data/models/tool_models.dart';
import 'package:toolsnap_mobile/data/models/transfer_models.dart';
import 'package:toolsnap_mobile/utils/json.dart';

void main() {
  test('час без позначки поясу трактується як UTC', () {
    final expected = DateTime.utc(2026, 9, 7, 11, 50, 21);

    expect(parseUtc('2026-09-07T11:50:21'), expected);
    expect(parseUtc('2026-09-07T11:50:21Z'), expected);
    expect(parseUtc('2026-09-07T14:50:21+03:00'), expected);
  });

  test('ціна: два знаки після коми, нуль — прочерк', () {
    expect(formatPrice(7400), '7\u00A0400\u00A0₴');
    expect(formatPrice(1234567.5), '1\u00A0234\u00A0567,50\u00A0₴');
    expect(formatPrice(999), '999\u00A0₴');
    expect(formatMoney(0), '0\u00A0₴');
    expect(formatPrice(0), '—');
  });

  test('інструмент без типу й бренду розбирається', () {
    final tool = Tool.fromJson({
      'id': 't',
      'toolTypeId': null,
      'brandId': null,
      'modelId': 'm',
      'serialNumber': null,
      'toolStatusId': 's',
      'price': 10,
      'createdAt': '2026-03-24T11:50:21.143352+00:00',
    });

    expect(tool.toolTypeId, isNull);
    expect(tool.price, 10);
    expect(Tool.fromJson(tool.toJson()).createdAt, tool.createdAt);
  });

  test('невідомий статус передачі не ламає розбір', () {
    expect(TransferStatus.parse('Pending'), TransferStatus.pending);
    expect(TransferStatus.parse('Archived'), TransferStatus.unknown);
  });
}
