import 'package:flutter/material.dart';

void main() {
  runApp(const ScheduleApp());
}

class ScheduleApp extends StatelessWidget {
  const ScheduleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'スケジュール管理アプリ',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ScheduleHomePage(),
    );
  }
}

class ScheduleItem {
  final String id;
  final String majorCategory;
  final String middleCategory;
  final String minorCategory;
  final DateTime startDate;
  final DateTime endDate;

  ScheduleItem({
    required this.id,
    required this.majorCategory,
    required this.middleCategory,
    required this.minorCategory,
    required this.startDate,
    required this.endDate,
  });

  int get remainingDays {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    return end.difference(today).inDays;
  }
}

class ScheduleHomePage extends StatefulWidget {
  const ScheduleHomePage({super.key});

  @override
  State<ScheduleHomePage> createState() => _ScheduleHomePageState();
}

class _ScheduleHomePageState extends State<ScheduleHomePage> {
  final TextEditingController _majorController = TextEditingController();
  final TextEditingController _middleController = TextEditingController();
  final TextEditingController _minorController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;

  final List<ScheduleItem> _schedules = [];
  int _nextId = 1;

  @override
  void dispose() {
    _majorController.dispose();
    _middleController.dispose();
    _minorController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y/$m/$d';
  }

  String _insertLineBreaks(String text, int maxCharsPerLine) {
    if (text.length <= maxCharsPerLine) {
      return text;
    }
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i += maxCharsPerLine) {
      final end = (i + maxCharsPerLine < text.length)
          ? i + maxCharsPerLine
          : text.length;
      buffer.write(text.substring(i, end));
      if (end < text.length) {
        buffer.write('\n');
      }
    }
    return buffer.toString();
  }

  void _resetForm() {
    setState(() {
      _majorController.clear();
      _middleController.clear();
      _minorController.clear();
      _startDate = null;
      _endDate = null;
    });
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initialDate = isStart
        ? (_startDate ?? now)
        : (_endDate ?? _startDate ?? now);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _registerSchedule() {
    final major = _majorController.text.trim();
    final middle = _middleController.text.trim();
    final minor = _minorController.text.trim();

    if (major.isEmpty ||
        middle.isEmpty ||
        minor.isEmpty ||
        _startDate == null ||
        _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('すべての項目（大分類・中分類・小分類・開始日・終了日）を入力してください。'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final formattedId = _nextId.toString().padLeft(6, '0');

    setState(() {
      _schedules.add(
        ScheduleItem(
          id: formattedId,
          majorCategory: major,
          middleCategory: middle,
          minorCategory: minor,
          startDate: _startDate!,
          endDate: _endDate!,
        ),
      );
      _nextId++;
    });

    _resetForm();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ID: $formattedId のスケジュールを登録しました。'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('スケジュール登録・一覧'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          // 上側：スケジュール登録画面
          Card(
            margin: const EdgeInsets.all(12.0),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'スケジュール登録',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _majorController,
                    decoration: const InputDecoration(
                      labelText: '大分類（24文字ごとに改行）',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _middleController,
                    decoration: const InputDecoration(
                      labelText: '中分類（32文字ごとに改行）',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _minorController,
                    decoration: const InputDecoration(
                      labelText: '小分類（64文字ごとに改行）',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(isStart: true),
                          icon: const Icon(Icons.calendar_today, size: 18),
                          label: Text(
                            _startDate == null
                                ? '開始日を選択'
                                : '開始日: ${_formatDate(_startDate!)}',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(isStart: false),
                          icon: const Icon(Icons.event, size: 18),
                          label: Text(
                            _endDate == null
                                ? '終了日を選択'
                                : '終了日: ${_formatDate(_endDate!)}',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _resetForm,
                        icon: const Icon(Icons.refresh),
                        label: const Text('リセット'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _registerSchedule,
                        icon: const Icon(Icons.check),
                        label: const Text('登録'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          // 下側：登録済みスケジュール一覧表
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: _schedules.isEmpty
                  ? const Center(
                      child: Text('登録されたスケジュールはありません。'),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          dataRowMinHeight: 48,
                          dataRowMaxHeight: double.infinity,
                          border: TableBorder.all(color: Colors.grey.shade300),
                          headingRowColor: WidgetStateProperty.all(
                            Colors.blue.shade50,
                          ),
                          columns: const [
                            DataColumn(label: Text('ID')),
                            DataColumn(label: Text('大分類')),
                            DataColumn(label: Text('中分類')),
                            DataColumn(label: Text('小分類')),
                            DataColumn(label: Text('開始日')),
                            DataColumn(label: Text('終了日')),
                            DataColumn(label: Text('残り日数')),
                          ],
                          rows: _schedules.map((item) {
                            return DataRow(
                              cells: [
                                DataCell(Text(item.id)),
                                DataCell(
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6.0,
                                    ),
                                    child: Text(
                                      _insertLineBreaks(item.majorCategory, 24),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6.0,
                                    ),
                                    child: Text(
                                      _insertLineBreaks(
                                        item.middleCategory,
                                        32,
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6.0,
                                    ),
                                    child: Text(
                                      _insertLineBreaks(item.minorCategory, 64),
                                    ),
                                  ),
                                ),
                                DataCell(Text(_formatDate(item.startDate))),
                                DataCell(Text(_formatDate(item.endDate))),
                                DataCell(Text('${item.remainingDays}日')),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// END SESSION12 MAIN
