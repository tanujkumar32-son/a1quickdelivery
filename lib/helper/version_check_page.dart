import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class VersionCheckPage extends StatefulWidget {
  const VersionCheckPage({Key? key}) : super(key: key);

  @override
  _VersionCheckPageState createState() => _VersionCheckPageState();
}

class _VersionCheckPageState extends State<VersionCheckPage> {
  String _currentVersion = "";
  final String _latestVersion = "1.0"; // Update karo latest version number
  final String _storeUrl =
      "https://www.indusappstore.com/app-link"; // App ka Indus Appstore link

  @override
  void initState() {
    super.initState();
    _checkVersion();
  }

  Future<void> _checkVersion() async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        _currentVersion = packageInfo.version;
      });

      if (_currentVersion != _latestVersion) {
        _showUpdateDialog();
      }
    } catch (e) {
      debugPrint("Error fetching app version: $e");
    }
  }

  void _showUpdateDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // Force user to see popup
      builder: (context) => AlertDialog(
        title: const Text("Update Available"),
        content: Text(
            "Your app version ($_currentVersion) is outdated.\nPlease update to version $_latestVersion."),
        actions: [
          TextButton(
            onPressed: () async {
              final Uri url = Uri.parse(_storeUrl);
              if (await canLaunchUrl(url)) {
                await launchUrl(url,
                    mode: LaunchMode.externalApplication);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Could not open the store link"),
                  ),
                );
              }
              Navigator.of(context).pop();
            },
            child: const Text("Update Now"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Later"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Home Page")),
      body: Center(
        child: Text(
          "Current Version: $_currentVersion",
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
