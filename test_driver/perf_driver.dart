// Host side of integration_test/perf_test.dart: writes one summary per
// scenario in build/<scenario>.timeline_summary.json (frame build and
// raster times, missed frames).
import 'package:flutter_driver/flutter_driver.dart';
import 'package:integration_test/integration_test_driver.dart';

Future<void> main() {
  return integrationDriver(
    responseDataCallback: (data) async {
      if (data == null) return;
      for (final MapEntry(:key, :value) in data.entries) {
        final timeline = Timeline.fromJson(value as Map<String, dynamic>);
        await TimelineSummary.summarize(
          timeline,
        ).writeTimelineToFile(key, pretty: true, includeSummary: true);
      }
    },
  );
}
