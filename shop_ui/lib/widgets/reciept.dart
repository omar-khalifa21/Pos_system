import 'package:esc_pos_utils/esc_pos_utils.dart';
import 'package:intl/intl.dart'; // For date formatting

class ReceiptGenerator {
  Future<List<int>> buildReceiptAsEscPosBytes({
    required List<Map<String, dynamic>> orderItems,
    required double percentage,
    required String paymentMethod,
    PaperSize paperSize = PaperSize.mm80,
  }) async {
    final profile = await CapabilityProfile.load();
    final generator = Generator(paperSize, profile);

    // Get today date formatted like "Aug 8, 2025"
   final String today = DateFormat('MMM d, yyyy', 'en_US').format(DateTime.now());
    // Get current time formatted like "14:32"
   final String nowTime = DateFormat('HH:mm', 'en_US').format(DateTime.now()); 

    List<int> bytes = [];

    // Title "SUGAR"
    bytes += generator.text(
      "SUGAR",
      styles: PosStyles(
        align: PosAlign.center,
        bold: true,
        height: PosTextSize.size3,
        width: PosTextSize.size3,
      ),
    );

    // Location line
    bytes += generator.text(
      '   Sharm El Sheikh',
      styles: PosStyles(
        align: PosAlign.center,
        height: PosTextSize.size1,
        width: PosTextSize.size1,
      ),
    );

    // Date + Time line
    bytes += generator.text(
  '$today   $nowTime',
  styles: PosStyles(
    align: PosAlign.center,
    height: PosTextSize.size1,
    width: PosTextSize.size1,
  ),
);

    bytes += generator.hr();

    // Loop through items and print each with markup if percentage > 0
    for (var item in orderItems) {
      final name = item['item'];
      final qty = item['quantity'];
      final basePrice = item['price'];

      // Calculate price with markup per item if applicable
      final priceWithMarkup = percentage > 0
          ? basePrice * (1 + percentage / 100)
          : basePrice;

      final totalPrice = priceWithMarkup * qty;

      bytes += generator.row([
        PosColumn(
          text: "$qty x $name",
          width: 6,
          styles: PosStyles(
            align: PosAlign.left,
            height: PosTextSize.size1,
            width: PosTextSize.size1,
          ),
        ),
        PosColumn(
          text: "EGP ${totalPrice.toStringAsFixed(2)}",
          width: 6,
          styles: PosStyles(
            align: PosAlign.right,
            height: PosTextSize.size1,
            width: PosTextSize.size1,
          ),
        ),
      ]);
    }

    bytes += generator.hr();

    // Calculate total by summing priceWithMarkup * qty per item
    double total = orderItems.fold(0, (sum, item) {
      final basePrice = item['price'];
      final qty = item['quantity'];
      final priceWithMarkup = percentage > 0
          ? basePrice * (1 + percentage / 100)
          : basePrice;
      return sum + priceWithMarkup * qty;
    });

    // Total line, bold & bigger
    bytes += generator.text(
      'Total: EGP ${total.toStringAsFixed(2)}',
      styles: PosStyles(
        align: PosAlign.right,
        bold: true,
        height: PosTextSize.size2,
        width: PosTextSize.size2,
      ),
    );

    // Payment method line
    bytes += generator.text(
      'Payment: ${paymentMethod == 'cash' ? 'Cash' : 'Visa'}',
      styles: PosStyles(
        align: PosAlign.left,
        height: PosTextSize.size1,
        width: PosTextSize.size1,
      ),
    );

    bytes += generator.hr();

    // Thank you note
    bytes += generator.text(
      'Thanks for visiting!',
      styles: PosStyles(
        align: PosAlign.center,
        height: PosTextSize.size2,
        width: PosTextSize.size2,
      ),
    );

    bytes += generator.feed(2);
    bytes += generator.cut();

    return bytes;
  }
}
