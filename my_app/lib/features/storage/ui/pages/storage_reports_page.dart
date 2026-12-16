import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/stock_batch_balance.dart';
import '../../models/stock_movement.dart';
import '../../models/storage_item.dart';
import '../../models/storage_location.dart';
import '../../services/report_export_service.dart';
import '../../services/warehouse_report_service.dart';

class StorageReportsPage extends StatefulWidget {
  const StorageReportsPage({
    super.key,
    required this.items,
    required this.movements,
    required this.locations,
    required this.batchBalances,
  });

  final List<StorageItem> items;
  final List<StockMovement> movements;
  final List<StorageLocation> locations;
  final List<StockBatchBalance> batchBalances;

  @override
  State<StorageReportsPage> createState() => _StorageReportsPageState();
}

class _StorageReportsPageState extends State<StorageReportsPage> {
  final _reportService = WarehouseReportService();
  final _exportService = ReportExportService();
  late DateTimeRange _dateRange;
  WarehouseReportType _selectedReport = WarehouseReportType.stockByItem;
  int _slowMovingDays = 90;
  int _expiryWindowDays = 30;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    final today = DateUtils.dateOnly(DateTime.now());
    _dateRange = DateTimeRange(
      start: today.subtract(const Duration(days: 29)),
      end: today,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final report = _buildReport();
    return ListView(
      key: const Key('storage-reports-list'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Text('Reports', style: textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          'Review current inventory, stock value, movement, and expiry reports.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        DropdownButtonFormField<WarehouseReportType>(
          key: const Key('warehouse-report-selector'),
          initialValue: _selectedReport,
          decoration: const InputDecoration(labelText: 'Report'),
          items: [
            for (final type in WarehouseReportType.values)
              DropdownMenuItem(value: type, child: Text(type.label)),
          ],
          onChanged: (type) {
            if (type != null) setState(() => _selectedReport = type);
          },
        ),
        if (_selectedReport == WarehouseReportType.movements) ...[
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              key: const Key('report-date-range'),
              onPressed: _selectDateRange,
              icon: const Icon(Icons.date_range_outlined),
              label: Text(
                '${_date(_dateRange.start)} – ${_date(_dateRange.end)}',
              ),
            ),
          ),
        ],
        if (_selectedReport == WarehouseReportType.slowMoving) ...[
          const SizedBox(height: 12),
          _daysSelector(
            key: const Key('slow-moving-days'),
            label: 'No OUT in',
            value: _slowMovingDays,
            options: const [30, 60, 90, 180, 365],
            onChanged: (days) => setState(() => _slowMovingDays = days),
          ),
        ],
        if (_selectedReport == WarehouseReportType.expiring) ...[
          const SizedBox(height: 12),
          _daysSelector(
            key: const Key('expiry-window-days'),
            label: 'Expiry window',
            value: _expiryWindowDays,
            options: const [7, 14, 30, 60, 90],
            onChanged: (days) => setState(() => _expiryWindowDays = days),
          ),
        ],
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.tonalIcon(
              key: const Key('export-report-excel'),
              onPressed: _isExporting ? null : () => _exportReport(pdf: false),
              icon: _isExporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.table_view_outlined),
              label: const Text('Export Excel'),
            ),
            OutlinedButton.icon(
              key: const Key('export-report-pdf'),
              onPressed: _isExporting ? null : () => _exportReport(pdf: true),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('Export PDF'),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(report.title, style: textTheme.titleLarge),
                    ),
                    Chip(
                      avatar: const Icon(Icons.table_rows_outlined, size: 18),
                      label: Text('${report.rows.length} rows'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (report.rows.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Column(
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 42,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No records match this report.',
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: [
                        for (final header in report.headers)
                          DataColumn(label: Text(header)),
                      ],
                      rows: [
                        for (final row in report.rows)
                          DataRow(
                            cells: [
                              for (final value in row)
                                DataCell(Text(_display(value))),
                            ],
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _daysSelector({
    required Key key,
    required String label,
    required int value,
    required List<int> options,
    required ValueChanged<int> onChanged,
  }) {
    return DropdownButtonFormField<int>(
      key: key,
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final days in options)
          DropdownMenuItem(value: days, child: Text('$days days')),
      ],
      onChanged: (days) {
        if (days != null) onChanged(days);
      },
    );
  }

  WarehouseReportData _buildReport() {
    return _reportService.buildReport(
      type: _selectedReport,
      items: widget.items,
      movements: widget.movements,
      locations: widget.locations,
      batchBalances: widget.batchBalances,
      startDate: _selectedReport == WarehouseReportType.movements
          ? _dateRange.start
          : null,
      endDate: _selectedReport == WarehouseReportType.movements
          ? _dateRange.end
          : null,
      slowMovingDays: _slowMovingDays,
      expiryWindowDays: _expiryWindowDays,
    );
  }

  Future<void> _selectDateRange() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(today.year - 20),
      lastDate: DateTime(today.year + 1),
      initialDateRange: _dateRange,
    );
    if (selected != null && mounted) {
      setState(() => _dateRange = selected);
    }
  }

  Future<void> _exportReport({required bool pdf}) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final report = _buildReport();
      final bytes = pdf
          ? await _exportService.createPdf(report)
          : _exportService.createExcel(report);
      final extension = pdf ? 'pdf' : 'xlsx';
      final mimeType = pdf
          ? 'application/pdf'
          : 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      final fileName = 'storehouse-${_safeFileName(report.title)}.$extension';
      final result = await SharePlus.instance.share(
        ShareParams(
          title: report.title,
          subject: report.title,
          files: [XFile.fromData(bytes, mimeType: mimeType)],
          fileNameOverrides: [fileName],
        ),
      );
      if (mounted && result.status == ShareResultStatus.unavailable) {
        _showMessage('File sharing is not available on this device.');
      }
    } on PlatformException catch (error) {
      if (mounted) {
        _showMessage(error.message ?? 'Could not share the report.');
      }
    } on MissingPluginException {
      if (mounted) {
        _showMessage('File sharing is not supported on this device.');
      }
    } on StateError catch (error) {
      if (mounted) {
        _showMessage(error.message);
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  static String _display(Object? value) {
    if (value is DateTime) return _date(value);
    return value?.toString() ?? '—';
  }

  static String _date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';

  static String _safeFileName(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
}
