// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:html' as html;

Future<void> openExternalLink(Uri url) async {
  html.window.open(url.toString(), '_blank');
}
