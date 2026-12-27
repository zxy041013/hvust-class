import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';

/// 海口美兰 / 云龙校区实时天气服务（基于免费开放的 Open-Meteo 气象接口，无需 API Key）
class WeatherService {
  Future<WeatherInfo?> fetchForCampus(CampusZone campus) async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=${campus.latitude}'
      '&longitude=${campus.longitude}'
      '&current=temperature_2m,relative_humidity_2m,weather_code'
      '&timezone=Asia%2FShanghai',
    );
    try {
      final res = await http.get(uri).timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final current = data['current'] as Map<String, dynamic>?;
      if (current == null) return null;

      final temp = (current['temperature_2m'] as num?)?.toDouble() ?? 26.0;
      final humidity =
          (current['relative_humidity_2m'] as num?)?.toInt() ?? 75;
      final code = (current['weather_code'] as num?)?.toInt() ?? 1;
      final mapped = _describeWmoCode(code);

      return WeatherInfo(
        temperatureC: temp,
        weatherCode: code,
        label: mapped.$1,
        emoji: mapped.$2,
        humidity: humidity,
        rainHint: mapped.$3,
        fetchedAt: DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  static (String, String, String) _describeWmoCode(int code) {
    if (code == 0) return ('晴', '☀️', '');
    if (code == 1 || code == 2) return ('多云', '⛅', '');
    if (code == 3) return ('阴', '☁️', '');
    if (code == 45 || code == 48) return ('有雾', '🌫️', '');
    if (code >= 51 && code <= 57) return ('毛毛雨', '🌦️', '微雨微潮，建议带折叠伞');
    if (code >= 61 && code <= 67) return ('降雨', '🌧️', '海口有雨，去上课记得带伞');
    if (code >= 80 && code <= 82) return ('阵雨', '🌦️', '海口热带阵雨，记得随身带伞');
    if (code >= 95) return ('雷阵雨', '⛈️', '雷阵雨天气，出行注意防雨安全');
    return ('多云', '🌤️', '');
  }
}
