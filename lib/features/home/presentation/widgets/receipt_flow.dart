import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leemon_mobile/core/models/sale_create_response.dart';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ReceiptLine {
  final String name;
  final int qty;
  final double unitPrice;
  final double lineTotal;

  const ReceiptLine({
    required this.name,
    required this.qty,
    required this.unitPrice,
    required this.lineTotal,
  });
}

/// ====== МАППЕР: lines (dynamic) -> ReceiptLine ======
class ReceiptMapper {
  static List<ReceiptLine> fromDynamicLines(List<dynamic> lines) {
    double toD(dynamic v) =>
        v is num ? v.toDouble() : double.tryParse('$v') ?? 0.0;
    int toI(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

    String getName(dynamic line) {
      if (line is Map) return (line['name'] ?? '').toString();
      try {
        // ignore: avoid_dynamic_calls
        return (line as dynamic).name?.toString() ?? '';
      } catch (_) {
        return '';
      }
    }

    int getQty(dynamic line) {
      if (line is Map) return toI(line['qty'] ?? line['quantity']);
      try {
        // ignore: avoid_dynamic_calls
        return toI((line as dynamic).qty);
      } catch (_) {}
      try {
        // ignore: avoid_dynamic_calls
        return toI((line as dynamic).quantity);
      } catch (_) {}
      return 0;
    }

    double getLineTotal(dynamic line) {
      if (line is Map) {
        return toD(
          line['lineTotal'] ?? line['total_price'] ?? line['totalPrice'],
        );
      }
      try {
        // ignore: avoid_dynamic_calls
        return toD((line as dynamic).lineTotal);
      } catch (_) {}
      try {
        // ignore: avoid_dynamic_calls
        return toD((line as dynamic).totalPrice);
      } catch (_) {}
      return 0.0;
    }

    double getUnitPrice(dynamic line) {
      if (line is Map) return toD(line['price']);
      try {
        // ignore: avoid_dynamic_calls
        return toD((line as dynamic).price);
      } catch (_) {}
      return 0.0;
    }

    return lines
        .map((l) {
          final name = getName(l);
          final qty = getQty(l);

          final totalD = getLineTotal(l).toDouble();
          final unitD = getUnitPrice(l).toDouble();

          final fixedQty = qty <= 0 ? 1 : qty;
          final fixedUnit =
              unitD > 0 ? unitD : (fixedQty > 0 ? totalD / fixedQty : 0.0);
          final fixedTotal = totalD > 0 ? totalD : fixedUnit * fixedQty;

          return ReceiptLine(
            name: name.isEmpty ? 'Товар' : name,
            qty: fixedQty,
            unitPrice: fixedUnit,
            lineTotal: fixedTotal,
          );
        })
        .toList(growable: false);
  }
}

/// ====== PDF: генерация и share ======
class ReceiptPdf {
  static Future<Uint8List> build({
    required SaleCreateData sale,
    required String merchantTitle,
    required String merchantSubTitle,
    required Map<String, String> fields,
    required List<ReceiptLine> lines,
    String footer = 'Чек не является фискальным',
  }) async {
    final doc = pw.Document();
    final df = DateFormat('dd.MM.yyyy HH:mm');

    DateTime? dt;
    try {
      dt = DateTime.tryParse(sale.date)?.toLocal();
    } catch (_) {}

    final total = lines.fold<double>(0.0, (s, l) => s + l.lineTotal);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (pdfContext) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Text(
                'Платеж успешно совершен',
                style: pw.TextStyle(fontSize: 14),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                '${sale.totalAmount.toString()} ₸',
                style: pw.TextStyle(
                  fontSize: 28,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 12),

              pw.Text(
                merchantTitle,
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                merchantSubTitle,
                style: const pw.TextStyle(
                  fontSize: 11,
                  color: PdfColors.grey700,
                ),
              ),
              pw.SizedBox(height: 10),

              pw.Table(
                border: const pw.TableBorder(
                  horizontalInside: pw.BorderSide(
                    width: 0.5,
                    color: PdfColors.grey300,
                  ),
                ),
                children:
                    fields.entries.map((e) {
                      return pw.TableRow(
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(vertical: 6),
                            child: pw.Text(
                              e.key,
                              style: const pw.TextStyle(
                                fontSize: 11,
                                color: PdfColors.grey700,
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(vertical: 6),
                            child: pw.Align(
                              alignment: pw.Alignment.centerRight,
                              child: pw.Text(
                                e.value,
                                style: const pw.TextStyle(fontSize: 11),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
              ),

              pw.SizedBox(height: 12),
              pw.Text(
                'Позиции',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 6),

              pw.TableHelper.fromTextArray(
                context: pdfContext,
                headerStyle: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
                cellStyle: const pw.TextStyle(fontSize: 10),
                headers: const ['Товар', 'Кол-во', 'Цена', 'Сумма'],
                data: [
                  for (final l in lines)
                    [
                      l.name,
                      '${l.qty}',
                      '${l.unitPrice.toStringAsFixed(0)} ₸',
                      '${l.lineTotal.toStringAsFixed(0)} ₸',
                    ],
                ],
              ),

              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Итого',
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    '${total.toStringAsFixed(0)} ₸',
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 10),
              pw.Text(
                'Дата/время: ${dt != null ? df.format(dt) : sale.date}',
                style: const pw.TextStyle(
                  fontSize: 9,
                  color: PdfColors.grey700,
                ),
              ),
              pw.Text(
                'Номер: ${sale.number}',
                style: const pw.TextStyle(
                  fontSize: 9,
                  color: PdfColors.grey700,
                ),
              ),
              pw.Text(
                'ID: ${sale.id}',
                style: const pw.TextStyle(
                  fontSize: 9,
                  color: PdfColors.grey700,
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Center(
                child: pw.Text(
                  footer,
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey700,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  static Future<void> sharePdf({
    required BuildContext context,
    required Uint8List bytes,
    required String fileName,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        subject: 'Чек $fileName',
      ),
    );
  }
}

/// ====== DIALOG: OK + ПОКАЗАТЬ ЧЕК ======
class ReceiptFlow {
  static Future<void> showSuccessDialog(
    BuildContext context, {
    required VoidCallback onOk,
    required VoidCallback onShowReceipt,
  }) {
    final parentContext = context;

    return showDialog<void>(
      context: parentContext,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE9F8EF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 36,
                    color: Color(0xFF2EAF73),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Оплата прошла успешно!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Выберите следующее действие',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF6B7280),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF33CC99),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      onShowReceipt();
                    },
                    child: const Text(
                      'Показать чек',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF374151),
                      side: const BorderSide(color: Color(0xFFD1D5DB)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      onOk();
                    },
                    child: const Text(
                      'OK',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// ====== UI: экран чека “как на скрине” ======
class ReceiptPage extends StatelessWidget {
  const ReceiptPage({
    super.key,
    required this.sale,
    required this.lines,
    required this.merchantTitle,
    required this.merchantSubTitle,
    required this.fields,
    this.onRepeat,
    this.onCancel,
  });

  final SaleCreateData sale;
  final List<ReceiptLine> lines;

  /// Например: "Парковка. ТК «ALASH»"
  final String merchantTitle;

  /// Например: "098WAZ13" / "000000006" / "Terminal name"
  final String merchantSubTitle;

  /// Поля как в чеке: "Тип платежа" -> "Парковки"
  final Map<String, String> fields;

  final VoidCallback? onRepeat;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final amountStr = _fmtMoney(sale.totalAmount);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F4),
      body: SafeArea(
        child: Column(
          children: [
            // top close
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
              child: Row(
                children: [
                  const Spacer(),
                  InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => Navigator.of(context).pop(),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.close, size: 22, color: Colors.black54),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: _TicketCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 10),

                        // small logo placeholder (сделай свой)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFE53935),
                            ),
                            child: const Icon(
                              Icons.people,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        // green header
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFBFE3C6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Платеж успешно совершен',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF2E5C3B),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '$amountStr ₸',
                                style: const TextStyle(
                                  fontSize: 38,
                                  height: 1.0,
                                  color: Color(0xFF2E5C3B),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // merchant row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.red.shade200,
                                  width: 1,
                                ),
                                color: Colors.white,
                              ),
                              child: const Icon(
                                Icons.receipt_long,
                                size: 18,
                                color: Colors.redAccent,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    merchantTitle,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    merchantSubTitle,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // fields
                        ...fields.entries.map(
                          (e) => _KVRow(label: e.key, value: e.value),
                        ),
                        const SizedBox(height: 10),

                        const Text(
                          'Чек не является фискальным',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),

                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // bottom actions
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _BottomAction(
                    icon: Icons.ios_share_outlined,
                    label: 'Поделиться',
                    onTap: () async {
                      final pdf = await ReceiptPdf.build(
                        sale: sale,
                        merchantTitle: merchantTitle,
                        merchantSubTitle: merchantSubTitle,
                        fields: fields,
                        lines: lines,
                      );
                      if (!context.mounted) return;
                      await ReceiptPdf.sharePdf(
                        context: context,
                        bytes: pdf,
                        fileName: 'receipt_${sale.number}.pdf',
                      );
                    },
                  ),
                  // _BottomAction(
                  //   icon: Icons.refresh,
                  //   label: 'Повторить\nплатеж',
                  //   onTap: onRepeat ?? () => Navigator.of(context).pop(),
                  // ),
                  _BottomAction(
                    icon: Icons.close,
                    label: 'Закрыть\nплатеж',
                    onTap: onCancel ?? () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _fmtMoney(num v) {
    final f = NumberFormat('#,##0.00', 'ru_RU');
    return f.format(v).replaceAll(',', ' ');
  }
}

/// ===== Ticket card with “зубчиками” сверху/снизу =====
class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _TicketClipper(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class _TicketClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const scallopR = 6.0;
    const step = 14.0;

    final p = Path()..moveTo(0, 0);

    // top scallops
    double x = 0;
    while (x < size.width) {
      p.quadraticBezierTo(
        x + step / 2,
        scallopR * 1.4,
        min(x + step, size.width),
        0,
      );
      x += step;
    }

    // right
    p.lineTo(size.width, size.height);

    // bottom scallops (reverse)
    x = size.width;
    while (x > 0) {
      p.quadraticBezierTo(
        x - step / 2,
        size.height - scallopR * 1.4,
        max(x - step, 0),
        size.height,
      );
      x -= step;
    }

    p.close();
    return p;
  }

  @override
  bool shouldReclip(_) => false;
}

/// ====== UI bits ======
class _KVRow extends StatelessWidget {
  const _KVRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(height: 18, thickness: 1, color: Color(0xFFE6E8EC)),
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ],
    );
  }
}

class _BottomAction extends StatelessWidget {
  const _BottomAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 26, color: Colors.black87),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black87,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
