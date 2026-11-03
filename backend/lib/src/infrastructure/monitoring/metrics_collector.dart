final class MetricsCollector {
  MetricsCollector._();
  static final MetricsCollector instance = MetricsCollector._();

  final DateTime _startTime = DateTime.now().toUtc();
  int _totalRequests = 0;
  int _status2xx = 0;
  int _status4xx = 0;
  int _status5xx = 0;
  int _totalResponseTimeMs = 0;

  void recordRequest(int statusCode, int durationMs) {
    _totalRequests++;
    _totalResponseTimeMs += durationMs;

    if (statusCode >= 200 && statusCode < 300) {
      _status2xx++;
    } else if (statusCode >= 400 && statusCode < 500) {
      _status4xx++;
    } else if (statusCode >= 500) {
      _status5xx++;
    }
  }

  String toPrometheusFormat() {
    final uptimeSeconds =
        DateTime.now().toUtc().difference(_startTime).inSeconds;
    final avgResponseTime = _totalRequests == 0
        ? 0.0
        : (_totalResponseTimeMs / _totalRequests);

    final buffer = StringBuffer();
    buffer.writeln('# HELP pinyata_http_requests_total Total number of HTTP requests.');
    buffer.writeln('# TYPE pinyata_http_requests_total counter');
    buffer.writeln('pinyata_http_requests_total $_totalRequests');

    buffer.writeln('# HELP pinyata_http_requests_status HTTP requests by status code category.');
    buffer.writeln('# TYPE pinyata_http_requests_status counter');
    buffer.writeln('pinyata_http_requests_status{status="2xx"} $_status2xx');
    buffer.writeln('pinyata_http_requests_status{status="4xx"} $_status4xx');
    buffer.writeln('pinyata_http_requests_status{status="5xx"} $_status5xx');

    buffer.writeln('# HELP pinyata_http_response_time_ms_avg Average response time in milliseconds.');
    buffer.writeln('# TYPE pinyata_http_response_time_ms_avg gauge');
    buffer.writeln('pinyata_http_response_time_ms_avg ${avgResponseTime.toStringAsFixed(2)}');

    buffer.writeln('# HELP pinyata_process_uptime_seconds Process uptime in seconds.');
    buffer.writeln('# TYPE pinyata_process_uptime_seconds gauge');
    buffer.writeln('pinyata_process_uptime_seconds $uptimeSeconds');

    return buffer.toString();
  }
}
