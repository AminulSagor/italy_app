class IosRuntimeConfiguration {
  const IosRuntimeConfiguration({
    required this.appAttachEnabled,
    required this.blackScreenDiagnosticsEnabled,
    required this.refreshAfter,
  });

  final bool appAttachEnabled;
  final bool blackScreenDiagnosticsEnabled;
  final Duration refreshAfter;

  factory IosRuntimeConfiguration.fromJson(Map<String, dynamic> json) {
    if (json['schemaVersion'] != 1 ||
        json['platform'] != 'ios' ||
        json['appAttachEnabled'] is! bool ||
        json['blackScreenDiagnosticsEnabled'] is! bool) {
      throw const FormatException('Invalid iOS runtime configuration.');
    }

    final dynamic refreshValue = json['refreshAfterSeconds'];
    final int refreshSeconds = refreshValue is int
        ? refreshValue.clamp(60, 3600).toInt()
        : 300;
    return IosRuntimeConfiguration(
      appAttachEnabled: json['appAttachEnabled'] as bool,
      blackScreenDiagnosticsEnabled:
          json['blackScreenDiagnosticsEnabled'] as bool,
      refreshAfter: Duration(seconds: refreshSeconds),
    );
  }
}
