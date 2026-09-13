$file = "C:\Users\Eng.AL-Khder\AppData\Local\Pub\Cache\hosted\pub.dev\record_linux-0.7.2\lib\record_linux.dart"
$content = Get-Content $file -Raw
$content = $content -replace "Future<bool> hasPermission\(String recorderId\) \{", "Future<bool> hasPermission(String recorderId, {bool request = true}) {"
$content = $content -replace "import 'dart:io';", "import 'dart:io';`nimport 'dart:typed_data';"
$newMethod = @"

  @override
  Future<Stream<Uint8List>> startStream(String recorderId, RecordConfig config) {
    throw UnimplementedError();
  }
"@
$content = $content -replace "class RecordLinux extends RecordPlatform \{", "class RecordLinux extends RecordPlatform {$newMethod"
Set-Content $file -Value $content
