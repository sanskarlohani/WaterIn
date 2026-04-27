import 'package:intl/intl.dart';

final _dayKey = DateFormat('yyyy-MM-dd');

String dayKey(DateTime dt) => _dayKey.format(DateTime(dt.year, dt.month, dt.day));

