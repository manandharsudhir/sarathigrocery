import 'package:flutter_test/flutter_test.dart';
import 'package:sarathigrocery/features/sales/presentation/pdf/invoice_pdf.dart';

void main() {
  final day = DateTime(2026, 12, 6);

  test('bill: previous dues = balance minus what this bill still adds', () {
    // Owes 1500 now, of which this bill's unpaid 400.
    expect(duesRows(owes: 1500, thisDue: 400, asOf: day), [
      ('Account as of', '06/12/2026'),
      ('Previous dues', '1,100.00'),
      ('Total due', '1,500.00'),
    ]);
  });

  test('order slip before dispatch: balance + order total', () {
    // Balance 900 after a 200 prepayment on a 500 order: previous was 1100.
    final rows = duesRows(owes: 900 + 500, thisDue: 500 - 200, asOf: day);
    expect(rows[1], ('Previous dues', '1,100.00'));
    expect(rows[2], ('Total due', '1,400.00'));
  });

  test('no other dues: hidden; advance shown as advance', () {
    expect(duesRows(owes: 400, thisDue: 400), isEmpty);
    expect(duesRows(owes: -100, thisDue: 0, asOf: day), [
      ('Account as of', '06/12/2026'),
      ('Advance paid', '100.00'),
      ('Total due', 'Advance 100.00'),
    ]);
  });
}
