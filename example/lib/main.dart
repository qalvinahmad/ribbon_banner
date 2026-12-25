import 'package:flutter/material.dart';
import 'package:curved_ribbon_banner/curved_ribbon_banner.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Curved Ribbon Banner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const ExamplePage(),
    );
  }
}

class ExamplePage extends StatelessWidget {
  const ExamplePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Curved Ribbon Banner'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Default',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
          const CurvedRibbonBanner(
            text: 'SELAMAT DATANG DI RUNIFY',
            ribbonColor: Colors.indigo,
          ),
          const SizedBox(height: 32),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Custom Colors',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
          const CurvedRibbonBanner(
            text: 'FLASH SALE 50% OFF',
            ribbonColor: Colors.red,
            textColor: Colors.yellow,
          ),
          const SizedBox(height: 32),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Large Font',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
          const CurvedRibbonBanner(
            text: 'PREMIUM MEMBER',
            ribbonColor: Colors.teal,
            height: 80,
            fontSize: 18,
          ),
          const SizedBox(height: 32),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Custom Wave',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
          const CurvedRibbonBanner(
            text: 'WAVE AMPLITUDE 1.5x',
            ribbonColor: Colors.purple,
            waveAmplitude: 1.5,
            waveFrequency: 1.2,
          ),
          const SizedBox(height: 32),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Fast Animation',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
          const CurvedRibbonBanner(
            text: 'FAST ANIMATION',
            ribbonColor: Colors.orange,
            animationDuration: Duration(seconds: 4),
          ),
        ],
      ),
    );
  }
}
