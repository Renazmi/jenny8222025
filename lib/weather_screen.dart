import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'weather_service.dart';
import 'weather_model.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({Key? key}) : super(key: key);

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  WeatherData? _currentWeather;
  List<ForecastData> _forecast = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadWeatherData();
  }

  Future<void> _loadWeatherData() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Load current weather
      final weatherJson = await WeatherService.getCurrentWeather();
      final currentWeather = WeatherData.fromJson(weatherJson);

      // Load forecast
      final forecastJson = await WeatherService.getForecast();
      final List<dynamic> forecastList = forecastJson['list'];
      
      // Group forecast by day and get daily forecast
      Map<String, List<dynamic>> dailyForecast = {};
      for (var item in forecastList) {
        final date = DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000);
        final dayKey = DateFormat('yyyy-MM-dd').format(date);
        if (!dailyForecast.containsKey(dayKey)) {
          dailyForecast[dayKey] = [];
        }
        dailyForecast[dayKey]!.add(item);
      }

      List<ForecastData> forecast = [];
      dailyForecast.forEach((dayKey, items) {
        if (forecast.length < 7) { // Get 7 days
          // Find the item with max temp for the day
          var maxTempItem = items.reduce((a, b) => 
            a['main']['temp_max'] > b['main']['temp_max'] ? a : b);
          forecast.add(ForecastData.fromJson(maxTempItem));
        }
      });

      setState(() {
        _currentWeather = currentWeather;
        _forecast = forecast;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF9B5A2E),
      body: SafeArea(
        child: _isLoading
            ? _buildLoadingScreen()
            : _error != null
                ? _buildErrorScreen()
                : _buildWeatherContent(),
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 16),
          Text(
            'Loading weather data...',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.white, size: 64),
          SizedBox(height: 16),
          Text(
            'Error loading weather data',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            _error ?? 'Unknown error',
            style: TextStyle(color: Colors.white70, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: _loadWeatherData,
            child: Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Color(0xFF9B5A2E),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherContent() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with back button and refresh
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pushReplacementNamed(context, '/dashboard'),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weather',
                        style: TextStyle(
                          fontSize: 28,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        _currentWeather?.cityName ?? 'Current location',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.refresh, color: Colors.white),
                  onPressed: _loadWeatherData,
                ),
              ],
            ),
            
            SizedBox(height: 32),
            
            // Current weather card
            _buildCurrentWeatherCard(),
            
            SizedBox(height: 24),
            
            // Weekly forecast
            Text(
              '7-Day Forecast',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            SizedBox(height: 16),
            
            _buildForecastCard(),
            
            SizedBox(height: 24),
            
            // Weather details
            Text(
              'Weather Details',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            SizedBox(height: 16),
            
            _buildDetailsCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentWeatherCard() {
    if (_currentWeather == null) return SizedBox.shrink();

    final weather = _currentWeather!;
    final dateFormat = DateFormat('dd MMMM, yyyy');
    final timeFormat = DateFormat('hh:mm a');

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Date and time
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dateFormat.format(weather.dateTime),
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              Text(
                timeFormat.format(weather.dateTime),
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          
          SizedBox(height: 24),
          
          // Main weather info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('EEEE').format(weather.dateTime).toUpperCase(),
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Temperature',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Text(
                    '${weather.temperature.round()}°C',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  Image.network(
                    WeatherService.getWeatherIconUrl(weather.icon),
                    width: 60,
                    height: 60,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.wb_sunny,
                        color: Colors.yellow,
                        size: 60,
                      );
                    },
                  ),
                  SizedBox(height: 8),
                  Text(
                    weather.description.toUpperCase(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          SizedBox(height: 24),
          
          // Additional weather info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildWeatherInfo('Humidity', '${weather.humidity}%', Icons.water_drop),
              _buildWeatherInfo('Wind', '${weather.windSpeed.round()} km/h', Icons.air),
              _buildWeatherInfo('Pressure', '${weather.pressure} hPa', Icons.speed),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildForecastCard() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: _forecast.asMap().entries.map((entry) {
          final index = entry.key;
          final forecast = entry.value;
          final isToday = index == 0;
          
          return Column(
            children: [
              _buildForecastDay(
                isToday ? 'Today' : DateFormat('EEE').format(forecast.date),
                '${forecast.maxTemp.round()}°',
                '${forecast.minTemp.round()}°',
                forecast.icon,
                forecast.description,
              ),
              if (index < _forecast.length - 1)
                Divider(color: Colors.white.withOpacity(0.2)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDetailsCard() {
    if (_currentWeather == null) return SizedBox.shrink();

    final weather = _currentWeather!;

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          _buildDetailRow('Feels like', '${weather.feelsLike.round()}°C'),
          Divider(color: Colors.white.withOpacity(0.2)),
          _buildDetailRow('Humidity', '${weather.humidity}%'),
          Divider(color: Colors.white.withOpacity(0.2)),
          _buildDetailRow('Wind Speed', '${weather.windSpeed.round()} km/h'),
          Divider(color: Colors.white.withOpacity(0.2)),
          _buildDetailRow('Pressure', '${weather.pressure} hPa'),
        ],
      ),
    );
  }

  Widget _buildWeatherInfo(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 24),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildForecastDay(String day, String high, String low, String icon, String description) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              day,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.network(
                  WeatherService.getWeatherIconUrl(icon),
                  width: 24,
                  height: 24,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(Icons.wb_sunny, color: Colors.yellow, size: 24);
                  },
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    description,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  high,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 16),
                Text(
                  low,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
} 