// Makes app/firebase.json (the app's Firebase settings) from the google-services.json that the
// Firebase console gives you for the Android app. Run from the app folder:
//   dart run tool/firebase_config.dart path/to/google-services.json [relay URL]
// The relay URL defaults to the Android emulator's view of this computer (http://10.0.2.2:8080).
import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run tool/firebase_config.dart path/to/google-services.json [relay URL]');
    exit(64);
  }
  final g = jsonDecode(File(args[0]).readAsStringSync()) as Map<String, dynamic>;
  final info = g['project_info'] as Map<String, dynamic>;
  final clients = (g['client'] as List).cast<Map<String, dynamic>>();
  final app = clients.firstWhere(
    (c) => (c['client_info'] as Map)['android_client_info']?['package_name'] == 'dev.sconce.sconce',
    orElse: () => throw StateError('google-services.json has no Android app "dev.sconce.sconce". Add it in the Firebase console.'),
  );
  final oauth = (app['oauth_client'] as List? ?? const []).cast<Map<String, dynamic>>();
  // Client type 3 is the "Web client" Google sign-in needs; it appears once Google sign-in is on.
  final web = oauth.where((c) => c['client_type'] == 3).map((c) => c['client_id'] as String).firstOrNull ?? '';
  final out = {
    'AUTH': 'firebase',
    'FIREBASE_PROJECT_ID': info['project_id'],
    'FIREBASE_SENDER_ID': info['project_number'],
    'FIREBASE_ANDROID_API_KEY': ((app['api_key'] as List).first as Map)['current_key'],
    'FIREBASE_ANDROID_APP_ID': (app['client_info'] as Map)['mobilesdk_app_id'],
    'GOOGLE_WEB_CLIENT_ID': web,
    'RELAY_URL': args.length > 1 ? args[1] : 'http://10.0.2.2:8080',
    'SETUP_BLUETOOTH': 'false',
  };
  File('firebase.json').writeAsStringSync(const JsonEncoder.withIndent('  ').convert(out));
  stdout.writeln('Wrote firebase.json for project ${info['project_id']}.');
  if (web.isEmpty) {
    stdout.writeln('No Google sign-in client yet: turn on Google in Authentication > Sign-in method, '
        'add this computer\'s SHA-1 to the Android app, download google-services.json again and re-run.');
  }
}
