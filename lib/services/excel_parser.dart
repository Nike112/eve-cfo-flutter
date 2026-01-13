import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:csv/csv.dart';
import '../models/historical_data.dart';

class ParsedExcelData {
  final bool success;
  final List<HistoricalData> data;
  final List<String> errors;
  final DataSummary summary;

  ParsedExcelData({
    required this.success,
    required this.data,
    required this.errors,
    required this.summary,
  });
}

class DataSummary {
  final int totalRecords;
  final DateRange dateRange;
  final double averageRevenue;
  final double averageCustomers;
  final double averageGrowthRate;

  DataSummary({
    required this.totalRecords,
    required this.dateRange,
    required this.averageRevenue,
    required this.averageCustomers,
    required this.averageGrowthRate,
  });
}

class DateRange {
  final String start;
  final String end;

  DateRange({required this.start, required this.end});
}

class ExcelParser {
  static ParsedExcelData parseCSVFile(String csvText) {
    try {
      final lines = csvText.trim().split('\n');

      if (lines.length < 2) {
        return ParsedExcelData(
          success: false,
          data: [],
          errors: ['CSV file must have at least 2 rows (header + data)'],
          summary: _emptySummary(),
        );
      }

      // Parse CSV lines
      final rows = lines.map((line) {
        // Handle quoted values
        final List<String> cells = [];
        String currentCell = '';
        bool inQuotes = false;

        for (int i = 0; i < line.length; i++) {
          final char = line[i];
          if (char == '"') {
            inQuotes = !inQuotes;
          } else if (char == ',' && !inQuotes) {
            cells.add(currentCell.trim());
            currentCell = '';
          } else {
            currentCell += char;
          }
        }
        cells.add(currentCell.trim());
        return cells;
      }).toList();

      // Extract header row
      final headers = rows[0];
      final dataRows = rows.sublist(1);

      // Map headers to expected columns
      final columnMap = _mapHeaders(headers);

      if (headers.isEmpty) {
        return ParsedExcelData(
          success: false,
          data: [],
          errors: ['File must contain at least one column'],
          summary: _emptySummary(),
        );
      }

      // Parse data rows
      final parsedData = <HistoricalData>[];
      final errors = <String>[];

      for (int index = 0; index < dataRows.length; index++) {
        try {
          final row = dataRows[index];
          final record = HistoricalData(
            date: columnMap['date'] != null
                ? _parseDate(row[columnMap['date']!])
                : 'Row ${index + 1}',
            revenue: columnMap['revenue'] != null
                ? _parseNumber(row[columnMap['revenue']!])
                : 1000.0 + (index * 100),
            customers: columnMap['customers'] != null
                ? _parseNumber(row[columnMap['customers']!]).round()
                : 10 + index,
            newCustomers: columnMap['newCustomers'] != null
                ? _parseNumber(row[columnMap['newCustomers']!]).round()
                : 2,
            churnedCustomers: columnMap['churnedCustomers'] != null
                ? _parseNumber(row[columnMap['churnedCustomers']!]).round()
                : 1,
            arpu: columnMap['arpu'] != null
                ? _parseNumber(row[columnMap['arpu']!])
                : 100.0,
            churnRate: columnMap['churnRate'] != null
                ? _parseNumber(row[columnMap['churnRate']!])
                : 5.0,
            cac: columnMap['cac'] != null
                ? _parseNumber(row[columnMap['cac']!])
                : 500.0,
          );

          if (record.revenue > 0) {
            parsedData.add(record);
          }
        } catch (e) {
          errors.add('Row ${index + 2}: $e');
        }
      }

      // Sort by date
      parsedData.sort((a, b) => a.date.compareTo(b.date));

      // Calculate summary
      final summary = _calculateSummary(parsedData);

      return ParsedExcelData(
        success: true,
        data: parsedData,
        errors: errors,
        summary: summary,
      );
    } catch (e) {
      return ParsedExcelData(
        success: false,
        data: [],
        errors: ['Failed to parse CSV file: $e'],
        summary: _emptySummary(),
      );
    }
  }

  static ParsedExcelData parseExcelFile(Uint8List buffer) {
    try {
      final excel = Excel.decodeBytes(buffer);
      final sheetName = excel.tables.keys.first;
      final table = excel.tables[sheetName];

      if (table == null || table.rows.length < 2) {
        return ParsedExcelData(
          success: false,
          data: [],
          errors: ['Excel file must have at least 2 rows (header + data)'],
          summary: _emptySummary(),
        );
      }

      // Extract header row
      final headers = table.rows[0]
          .map((cell) => cell?.value?.toString() ?? '')
          .toList();
      final dataRows = table.rows.sublist(1);

      // Map headers to expected columns
      final columnMap = _mapHeaders(headers);

      if (headers.isEmpty) {
        return ParsedExcelData(
          success: false,
          data: [],
          errors: ['File must contain at least one column'],
          summary: _emptySummary(),
        );
      }

      // Parse data rows
      final parsedData = <HistoricalData>[];
      final errors = <String>[];

      for (int index = 0; index < dataRows.length; index++) {
        try {
          final row = dataRows[index];
          final record = HistoricalData(
            date: columnMap['date'] != null
                ? _parseDate(row[columnMap['date']!]?.value?.toString() ?? '')
                : 'Row ${index + 1}',
            revenue: columnMap['revenue'] != null
                ? _parseNumber(row[columnMap['revenue']!]?.value?.toString() ?? '0')
                : 1000.0 + (index * 100),
            customers: columnMap['customers'] != null
                ? _parseNumber(row[columnMap['customers']!]?.value?.toString() ?? '0').round()
                : 10 + index,
            newCustomers: columnMap['newCustomers'] != null
                ? _parseNumber(row[columnMap['newCustomers']!]?.value?.toString() ?? '0').round()
                : 2,
            churnedCustomers: columnMap['churnedCustomers'] != null
                ? _parseNumber(row[columnMap['churnedCustomers']!]?.value?.toString() ?? '0').round()
                : 1,
            arpu: columnMap['arpu'] != null
                ? _parseNumber(row[columnMap['arpu']!]?.value?.toString() ?? '0')
                : 100.0,
            churnRate: columnMap['churnRate'] != null
                ? _parseNumber(row[columnMap['churnRate']!]?.value?.toString() ?? '0')
                : 5.0,
            cac: columnMap['cac'] != null
                ? _parseNumber(row[columnMap['cac']!]?.value?.toString() ?? '0')
                : 500.0,
          );

          if (record.revenue > 0) {
            parsedData.add(record);
          }
        } catch (e) {
          errors.add('Row ${index + 2}: $e');
        }
      }

      // Sort by date
      parsedData.sort((a, b) => a.date.compareTo(b.date));

      // Calculate summary
      final summary = _calculateSummary(parsedData);

      return ParsedExcelData(
        success: true,
        data: parsedData,
        errors: errors,
        summary: summary,
      );
    } catch (e) {
      return ParsedExcelData(
        success: false,
        data: [],
        errors: ['Failed to parse Excel file: $e'],
        summary: _emptySummary(),
      );
    }
  }

  static Map<String, int> _mapHeaders(List<String> headers) {
    final map = <String, int>{};

    for (int index = 0; index < headers.length; index++) {
      final lowerHeader = headers[index].toLowerCase().trim();

      if (lowerHeader.contains('date') ||
          lowerHeader.contains('month') ||
          lowerHeader.contains('period')) {
        map['date'] = index;
      } else if (lowerHeader.contains('revenue') ||
          lowerHeader.contains('mrr') ||
          lowerHeader.contains('income')) {
        map['revenue'] = index;
      } else if (lowerHeader.contains('customer') &&
          !lowerHeader.contains('new') &&
          !lowerHeader.contains('churn')) {
        map['customers'] = index;
      } else if (lowerHeader.contains('new') && lowerHeader.contains('customer')) {
        map['newCustomers'] = index;
      } else if (lowerHeader.contains('churn') && lowerHeader.contains('customer')) {
        map['churnedCustomers'] = index;
      } else if (lowerHeader.contains('arpu') || lowerHeader.contains('revenue per user')) {
        map['arpu'] = index;
      } else if (lowerHeader.contains('churn') && lowerHeader.contains('rate')) {
        map['churnRate'] = index;
      } else if (lowerHeader.contains('cac') || lowerHeader.contains('acquisition cost')) {
        map['cac'] = index;
      }
    }

    return map;
  }

  static String _parseDate(String value) {
    if (value.isEmpty) return '';

    try {
      // Try parsing various date formats
      final date = DateTime.parse(value);
      return date.toIso8601String().split('T')[0];
    } catch (e) {
      // If parsing fails, return the original value
      return value;
    }
  }

  static double _parseNumber(String value) {
    if (value.isEmpty) return 0;

    // Remove currency symbols, commas, and whitespace
    final cleaned = value.replaceAll(RegExp(r'[,$\s]'), '');
    final parsed = double.tryParse(cleaned);

    return parsed ?? 0;
  }

  static DataSummary _calculateSummary(List<HistoricalData> data) {
    if (data.isEmpty) {
      return DataSummary(
        totalRecords: 0,
        dateRange: DateRange(start: '', end: ''),
        averageRevenue: 0,
        averageCustomers: 0,
        averageGrowthRate: 0,
      );
    }

    final totalRevenue = data.map((d) => d.revenue).reduce((a, b) => a + b);
    final totalCustomers = data.map((d) => d.customers).reduce((a, b) => a + b);

    // Calculate growth rate
    double totalGrowthRate = 0;
    int growthCount = 0;

    for (int i = 1; i < data.length; i++) {
      final prevRevenue = data[i - 1].revenue;
      final currentRevenue = data[i].revenue;
      if (prevRevenue > 0) {
        final growthRate = ((currentRevenue - prevRevenue) / prevRevenue) * 100;
        totalGrowthRate += growthRate;
        growthCount++;
      }
    }

    return DataSummary(
      totalRecords: data.length,
      dateRange: DateRange(
        start: data[0].date,
        end: data[data.length - 1].date,
      ),
      averageRevenue: totalRevenue / data.length,
      averageCustomers: totalCustomers / data.length,
      averageGrowthRate: growthCount > 0 ? totalGrowthRate / growthCount : 0,
    );
  }

  static DataSummary _emptySummary() {
    return DataSummary(
      totalRecords: 0,
      dateRange: DateRange(start: '', end: ''),
      averageRevenue: 0,
      averageCustomers: 0,
      averageGrowthRate: 0,
    );
  }
}
