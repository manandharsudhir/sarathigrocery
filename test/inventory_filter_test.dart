import 'package:flutter_test/flutter_test.dart';
import 'package:sarathigrocery/features/inventory/domain/entities/product.dart';
import 'package:sarathigrocery/features/inventory/presentation/pages/inventory_screen.dart';

void main() {
  Product p(double stock, {double reserved = 0, double price = 100, bool active = true}) =>
      Product(id: 'P$stock', name: 'x', category: 'General', unitPrice: price, stockQty: stock, reorderLevel: 5)
        ..reservedQty = reserved
        ..isActive = active;

  test('stock filters use available stock; inactive shows only under Inactive', () {
    Set<InventoryFilter> of(Product x) => {for (final f in InventoryFilter.values) if (f.matches(x)) f};

    expect(of(p(20)), {InventoryFilter.all, InventoryFilter.inStock});
    expect(of(p(8, reserved: 4)), {InventoryFilter.all, InventoryFilter.inStock, InventoryFilter.low}, reason: '4 available ≤ reorder 5');
    expect(of(p(3, reserved: 3)), {InventoryFilter.all, InventoryFilter.out}, reason: 'all of it held by orders');
    expect(of(p(10, price: 0)), contains(InventoryFilter.unpriced), reason: 'no price and never purchased');
    expect(of(p(0, active: false)), {InventoryFilter.inactive});
    expect(p(0).needsReorder && p(4).needsReorder && !p(6).needsReorder, isTrue, reason: 'dashboards count low + out');
  });
}
