import 'package:material_ui/material_ui.dart';
import 'package:curved_ribbon_banner/curved_ribbon_banner.dart';

class ExamplePage extends StatelessWidget {
  const ExamplePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Curved Ribbon Banner')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'WaveRibbon',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
          const WaveRibbon(
            texts: ['NEW IN', 'THIS WEEK'],
            ribbonColor: Color(0xFF0F766E),
          ),
          const SizedBox(height: 32),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'TwistRibbon',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
          const TwistRibbon(
            texts: ['OPEN ALL NIGHT'],
            ribbonColor: Color(0xFFDB2777),
          ),
          const SizedBox(height: 32),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'PathText on a circle',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
          const PathText(
            texts: ['ROUND AND ROUND', 'IT GOES'],
            path: _circle,
            height: 220,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
            textColor: Color(0xFF312E81),
            ribbonColor: Color(0xFFC7D2FE),
            separator: RibbonSeparator.dot,
          ),
          const SizedBox(height: 32),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'CurvedRibbonBanner',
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

Path _circle(Size size) =>
    Path()
      ..addOval(Rect.fromCircle(center: size.center(Offset.zero), radius: 85));
