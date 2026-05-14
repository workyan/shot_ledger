import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../models/client.dart';
import '../models/order.dart';
import '../theme/app_tokens.dart';
import '../utils/formatters.dart';

class QuotePdfService {
  Future<File> exportQuote({
    required Order order,
    required Client client,
  }) async {
    final quoteImageBytes = await _renderQuoteAsImage(
      order: order,
      client: client,
    );
    final document = pw.Document();
    final quoteImage = pw.MemoryImage(quoteImageBytes);

    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (context) {
          return pw.Center(child: pw.Image(quoteImage, fit: pw.BoxFit.contain));
        },
      ),
    );

    final directory = await getApplicationDocumentsDirectory();
    final slug = order.title.replaceAll(RegExp(r'[^\w\u4e00-\u9fff]+'), '-');
    final file = File('${directory.path}/报价-$slug.pdf');
    await file.writeAsBytes(await document.save());
    return file;
  }

  Future<void> shareQuote(File file) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: '报价单',
        text: '收光单生成的报价单 PDF',
      ),
    );
  }

  Future<Uint8List> _renderQuoteAsImage({
    required Order order,
    required Client client,
  }) async {
    const width = 1240.0;
    const height = 1754.0;
    const padding = 104.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, width, height));

    final backgroundPaint = Paint()..color = const Color(0xFFF9F4EC);
    canvas.drawRect(const Rect.fromLTWH(0, 0, width, height), backgroundPaint);

    final panelRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(56, 56, width - 112, height - 112),
      const Radius.circular(44),
    );
    canvas.drawRRect(panelRect, Paint()..color = Colors.white);
    canvas.drawRRect(
      panelRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFEBDDCB),
    );

    final accentPaint = Paint()..color = const Color(0x1AF29A39);
    canvas.drawCircle(const Offset(width - 140, 164), 120, accentPaint);
    canvas.drawCircle(const Offset(150, height - 160), 110, accentPaint);

    _drawText(
      canvas,
      '收光单',
      const Offset(padding, 118),
      fontSize: 40,
      fontWeight: FontWeight.w800,
      color: AppColors.ink,
    );
    _drawText(
      canvas,
      'ShotLedger Quote',
      const Offset(padding, 170),
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: AppColors.inkSoft,
      letterSpacing: 1.4,
    );

    canvas.drawLine(
      const Offset(padding, 232),
      Offset(width - padding, 232),
      Paint()
        ..strokeWidth = 2
        ..color = const Color(0xFFF0E4D5),
    );

    _drawLabelValue(
      canvas,
      label: '客户',
      value: client.name,
      origin: const Offset(padding, 280),
      width: 300,
    );
    _drawLabelValue(
      canvas,
      label: '拍摄类型',
      value: order.serviceType,
      origin: const Offset(470, 280),
      width: 300,
    );
    _drawLabelValue(
      canvas,
      label: '拍摄时间',
      value: formatDateTime(order.shootAt),
      origin: const Offset(padding, 416),
      width: 480,
    );
    _drawLabelValue(
      canvas,
      label: '拍摄地点',
      value: order.location,
      origin: const Offset(padding, 552),
      width: 620,
    );

    final cardRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(padding, 702, width - padding * 2, 340),
      const Radius.circular(36),
    );
    canvas.drawRRect(cardRect, Paint()..color = const Color(0xFFFFFBF6));
    canvas.drawRRect(
      cardRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFF0E4D5),
    );
    _drawText(
      canvas,
      order.title,
      const Offset(padding + 36, 748),
      fontSize: 34,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
      maxWidth: width - padding * 2 - 72,
    );
    _drawText(
      canvas,
      order.note,
      const Offset(padding + 36, 810),
      fontSize: 22,
      fontWeight: FontWeight.w500,
      color: AppColors.inkSoft,
      maxWidth: width - padding * 2 - 72,
      maxLines: 3,
    );

    _drawPriceStat(
      canvas,
      label: '套餐总价',
      value: formatCurrency(order.totalPrice),
      origin: const Offset(padding + 36, 930),
      width: 240,
    );
    _drawPriceStat(
      canvas,
      label: '建议定金',
      value: formatCurrency(order.depositAmount),
      origin: const Offset(padding + 316, 930),
      width: 240,
    );
    _drawPriceStat(
      canvas,
      label: '尾款到期',
      value: formatDate(order.balanceDueAt),
      origin: const Offset(padding + 596, 930),
      width: 320,
    );

    const timelineTop = 1118.0;
    _drawText(
      canvas,
      '流程安排',
      const Offset(padding, timelineTop),
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
    );
    final timelineItems = <(String, String)>[
      ('1. 确认档期', '确认拍摄时间、地点与服务内容'),
      ('2. 支付定金', '建议定金 ${formatCurrency(order.depositAmount)}，锁定档期'),
      ('3. 拍摄执行', '按照约定时间完成拍摄与现场沟通'),
      ('4. 交付成片', '最晚 ${formatDate(order.deliveryDueAt)} 前完成交付'),
    ];
    for (var i = 0; i < timelineItems.length; i++) {
      final item = timelineItems[i];
      final itemTop = timelineTop + 54 + i * 110;
      canvas.drawCircle(
        Offset(padding + 18, itemTop + 16),
        11,
        Paint()..color = AppColors.accent,
      );
      canvas.drawLine(
        Offset(padding + 18, itemTop + 34),
        Offset(padding + 18, itemTop + 92),
        Paint()
          ..strokeWidth = 4
          ..color = const Color(0xFFEBDDCB),
      );
      _drawText(
        canvas,
        item.$1,
        Offset(padding + 54, itemTop),
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      );
      _drawText(
        canvas,
        item.$2,
        Offset(padding + 54, itemTop + 36),
        fontSize: 20,
        fontWeight: FontWeight.w500,
        color: AppColors.inkSoft,
        maxWidth: width - padding * 2 - 54,
      );
    }

    final footerTop = height - 236;
    canvas.drawLine(
      Offset(padding, footerTop),
      Offset(width - padding, footerTop),
      Paint()
        ..strokeWidth = 2
        ..color = const Color(0xFFF0E4D5),
    );
    _drawText(
      canvas,
      '本报价由 收光单 / ShotLedger 生成',
      Offset(padding, footerTop + 42),
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: AppColors.inkSoft,
    );
    _drawText(
      canvas,
      '如需调整套餐内容、时间或地点，可直接联系摄影师确认。',
      Offset(padding, footerTop + 78),
      fontSize: 20,
      fontWeight: FontWeight.w500,
      color: AppColors.inkSoft,
      maxWidth: width - padding * 2,
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(width.toInt(), height.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  }

  void _drawLabelValue(
    Canvas canvas, {
    required String label,
    required String value,
    required Offset origin,
    required double width,
  }) {
    _drawText(
      canvas,
      label,
      origin,
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: AppColors.inkSoft,
    );
    _drawText(
      canvas,
      value,
      Offset(origin.dx, origin.dy + 34),
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
      maxWidth: width,
    );
  }

  void _drawPriceStat(
    Canvas canvas, {
    required String label,
    required String value,
    required Offset origin,
    required double width,
  }) {
    final statRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(origin.dx, origin.dy, width, 84),
      const Radius.circular(20),
    );
    canvas.drawRRect(statRect, Paint()..color = const Color(0xFFF9F1E7));
    _drawText(
      canvas,
      label,
      Offset(origin.dx + 18, origin.dy + 16),
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: AppColors.inkSoft,
    );
    _drawText(
      canvas,
      value,
      Offset(origin.dx + 18, origin.dy + 42),
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
      maxWidth: width - 36,
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset offset, {
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
    double? maxWidth,
    int? maxLines,
    double letterSpacing = 0,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          letterSpacing: letterSpacing,
          height: 1.35,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: maxLines,
      ellipsis: maxLines == null ? null : '…',
    )..layout(maxWidth: maxWidth ?? double.infinity);

    painter.paint(canvas, offset);
  }
}
