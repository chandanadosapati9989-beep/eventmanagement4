import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReceiptPdfHelper {
  static Future<void> generateAndPreviewServiceReceipt(
    Map<String, dynamic> booking,
  ) async {
    final pdf = pw.Document();

    final bookingRef = booking['booking_ref']?.toString() ?? 'ES-SRV-${booking['id']}';
    final passCode = 'PASS-$bookingRef';
    final vendorName = booking['vendor_name']?.toString() ?? 'Event Service';
    final categoryTitle = booking['category_title']?.toString() ?? 'Service';
    final packageName = booking['package_name']?.toString() ?? 'Standard Package';
    final customerName = booking['customer_name']?.toString() ?? 'Customer';
    final customerPhone = booking['customer_phone']?.toString() ?? '';
    final eventDate = booking['event_date']?.toString() ?? '';
    final timeSlot = booking['time_slot']?.toString() ?? '';
    final guestCount = booking['guest_count']?.toString() ?? '1';
    final eventLocation = booking['event_location']?.toString() ?? '';
    final totalAmount = int.tryParse(booking['total_amount']?.toString() ?? '0') ?? 0;
    final amountPaid = int.tryParse(booking['amount_paid']?.toString() ?? '$totalAmount') ?? totalAmount;
    final balanceDue = (totalAmount - amountPaid).clamp(0, totalAmount);
    final paymentMethod = booking['payment_method']?.toString() ?? 'UPI';
    final paymentStatus = booking['payment_status']?.toString() ?? 'Paid';
    final transactionRef = booking['transaction_ref']?.toString() ?? 'TXN-ES-${booking['id']}';
    final bookingStatus = booking['status']?.toString() ?? 'Confirmed';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header Banner
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#6750E8'),
                  borderRadius: pw.BorderRadius.circular(12),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'EVENTSPHERE',
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 22,
                            fontWeight: pw.FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Official Booking Invoice & Digital Pass Receipt',
                          style: const pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.white,
                        borderRadius: pw.BorderRadius.circular(8),
                      ),
                      child: pw.Text(
                        bookingStatus.toUpperCase(),
                        style: pw.TextStyle(
                          color: PdfColor.fromHex('#6750E8'),
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 22),

              // Reference & Customer Info Row
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'BILLED TO',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.grey700,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          customerName,
                          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                        ),
                        if (customerPhone.isNotEmpty)
                          pw.Text('Phone: $customerPhone', style: const pw.TextStyle(fontSize: 11)),
                        pw.Text('Venue: $eventLocation', style: const pw.TextStyle(fontSize: 11)),
                      ],
                    ),
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Booking Ref: $bookingRef',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text('Transaction Ref: $transactionRef', style: const pw.TextStyle(fontSize: 10.5)),
                      pw.Text('Event Date: $eventDate', style: const pw.TextStyle(fontSize: 10.5)),
                      pw.Text('Time Slot: $timeSlot', style: const pw.TextStyle(fontSize: 10.5)),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 22),

              // Itemized Service Table
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(
                  color: PdfColors.white,
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 11,
                ),
                headerDecoration: pw.BoxDecoration(color: PdfColor.fromHex('#6750E8')),
                cellStyle: const pw.TextStyle(fontSize: 11),
                cellPadding: const pw.EdgeInsets.all(10),
                headers: ['Service & Package', 'Category', 'Guests', 'Total (INR)'],
                data: [
                  [
                    '$vendorName\n($packageName)',
                    categoryTitle,
                    guestCount,
                    'Rs. $totalAmount',
                  ],
                ],
              ),
              pw.SizedBox(height: 18),

              // Payment Breakdown Box
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Container(
                  width: 240,
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey100,
                    borderRadius: pw.BorderRadius.circular(8),
                    border: pw.Border.all(color: PdfColors.grey300),
                  ),
                  child: pw.Column(
                    children: [
                      _summaryRow('Total Package Value:', 'Rs. $totalAmount'),
                      pw.SizedBox(height: 4),
                      _summaryRow('Payment Method:', paymentMethod),
                      pw.SizedBox(height: 4),
                      _summaryRow('Amount Paid ($paymentStatus):', 'Rs. $amountPaid', isBold: true),
                      pw.Divider(),
                      _summaryRow('Balance Due at Venue:', 'Rs. $balanceDue', isBold: true),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(height: 26),

              // Embedded Scannable QR Gate Pass
              pw.Container(
                padding: const pw.EdgeInsets.all(14),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColor.fromHex('#6750E8'), width: 1.5),
                  borderRadius: pw.BorderRadius.circular(10),
                ),
                child: pw.Row(
                  children: [
                    pw.BarcodeWidget(
                      barcode: pw.Barcode.qrCode(),
                      data: passCode,
                      width: 85,
                      height: 85,
                    ),
                    pw.SizedBox(width: 16),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'VERIFIED DIGITAL ENTRY PASS',
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColor.fromHex('#6750E8'),
                              fontSize: 12,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            'Pass Code: $passCode',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            'Present this QR code at the venue gate or vendor desk for instant check-in verification.',
                            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              pw.Spacer(),
              pw.Divider(color: PdfColors.grey300),
              pw.Text(
                'Thank you for planning with EventSphere • Hyderabad, India',
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      name: '${bookingRef}_Receipt.pdf',
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static pw.Widget _summaryRow(String label, String value, {bool isBold = false}) {
    final style = pw.TextStyle(
      fontSize: 11,
      fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: style),
        pw.Text(value, style: style),
      ],
    );
  }
}