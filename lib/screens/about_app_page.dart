import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutAppPage extends StatefulWidget {
  const AboutAppPage({super.key});

  @override
  State<AboutAppPage> createState() => _AboutAppPageState();
}

class _AboutAppPageState extends State<AboutAppPage> {
  String version = '1.0';

  @override
  void initState() {
    super.initState();
    _loadAppInfo();
  }

  Future<void> _loadAppInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      version = "${info.version} (${info.buildNumber})";
    });
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("About App"), backgroundColor: Colors.green),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const CircleAvatar(
            radius: 40,
            backgroundImage: AssetImage('assets/img.png'),
          ),
          const SizedBox(height: 15),
          const Text(
            "Carbo - Carbon Footprint Tracker",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(
            "Version: $version",
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          const Text(
            "Carbo helps users track and reduce their carbon emissions through intelligent analysis and personalized insights. "
                "Our mission is to create a more sustainable future, one footprint at a time.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.policy),
            title: const Text("Privacy Policy"),
            onTap: () => _launchUrl('https://yourwebsite.com/privacy'),
          ),
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text("Contact Support"),
            subtitle: const Text("pal7102002@gmail.com"),
            onTap: () => _launchUrl('mailto:pal7102002@gmail.com'),
          ),
          ListTile(
            leading: const Icon(Icons.web),
            title: const Text("Visit Website"),
            onTap: () => _launchUrl('https://github.com/Vishal987472/carbo'),
          ),
        ],
      ),
    );
  }
}
