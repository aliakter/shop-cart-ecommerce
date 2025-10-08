class UPIApp {
  final String? packageName;
  final String? applicationName;
  final String? version;

  UPIApp(this.packageName, this.applicationName, this.version);

  factory UPIApp.fromJson(Map<String, dynamic> parsedJson) {
    return UPIApp(parsedJson['packageName'], parsedJson['applicationName'],
        parsedJson['version'].toString());
  }
}

// "https://webhook.site/f63d1195-f001-474d-acaa-f7bc4f3b20b1";
// M22VOVQUQYLEQ
// 03aa984a-623d-47cd-a4a1-918ee2c74d94