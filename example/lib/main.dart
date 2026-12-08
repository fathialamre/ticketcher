import 'package:example/show_cases/advanced_dividers_showcase.dart';
import 'package:example/show_cases/blur_effect_showcase.dart';
import 'package:example/show_cases/colored_ticket.dart';
import 'package:example/show_cases/completeness_showcase.dart';
import 'package:example/show_cases/flight.dart';
import 'package:example/show_cases/flight_multi_section.dart';
import 'package:example/show_cases/flip_showcase.dart';
import 'package:example/show_cases/gradient_border_ticket.dart';
import 'package:example/show_cases/guilloche_showcase.dart';
import 'package:example/show_cases/gradient_card.dart';
import 'package:example/show_cases/gradient_variations.dart';
import 'package:example/show_cases/hologram_ticket.dart';
import 'package:example/show_cases/horizontal_ticket.dart';
import 'package:example/show_cases/image_background_showcase.dart';
import 'package:example/show_cases/interactive_ticket.dart';
import 'package:example/show_cases/notch_shapes_showcase.dart';
import 'package:example/show_cases/sales_offer.dart';
import 'package:example/show_cases/section_gradient_showcase.dart';
import 'package:example/show_cases/social_media.dart';
import 'package:example/show_cases/stacked_ticket.dart';
import 'package:example/show_cases/stamp_showcase.dart';
import 'package:example/show_cases/watermark_showcase.dart';
import 'package:flutter/material.dart';
import 'theme/gallery_mono.dart';
import 'show_cases/circle_divider.dart';
import 'show_cases/wave_divider.dart';
import 'show_cases/smooth_wave_divider.dart';
import 'show_cases/stitching_showcase.dart';

class ExampleItem {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget page;

  const ExampleItem({
    required this.icon,
    required this.title,
    required this.page,
    this.subtitle,
  });
}

final List<ExampleItem> examples = [
  ExampleItem(
    icon: Icons.blur_circular,
    title: 'Guilloché',
    subtitle: 'Banknote line art, unique per booking',
    page: const GuillocheShowcase(),
  ),
  ExampleItem(
    icon: Icons.flip,
    title: 'Flip Ticket',
    subtitle: 'Two-sided ticket that flips in 3D',
    page: const FlipShowcase(),
  ),
  ExampleItem(
    icon: Icons.approval,
    title: 'Status Stamps',
    subtitle: 'USED / VOID / PAID stamps in 7 shapes, expired state',
    page: const StampShowcase(),
  ),
  // New Features v2.1.0
  ExampleItem(
    icon: Icons.straighten,
    title: 'Stitching Border',
    subtitle: 'Inset dashed thread following the outline',
    page: const StitchingShowcase(),
  ),
  ExampleItem(
    icon: Icons.new_releases_outlined,
    title: '2.1.0 Features',
    subtitle: 'Shadows, dashes, holes & more',
    page: const CompletenessShowcase(),
  ),
  // New Features v1.0.0
  ExampleItem(
    icon: Icons.change_history,
    title: 'Notch Shapes',
    subtitle: 'Circle, triangle, square, diamond',
    page: const NotchShapesShowcase(),
  ),
  ExampleItem(
    icon: Icons.content_cut,
    title: 'Advanced Dividers',
    subtitle: 'Tear lines & gradient dividers',
    page: const AdvancedDividersShowcase(),
  ),
  ExampleItem(
    icon: Icons.format_color_fill,
    title: 'Section Gradients',
    subtitle: 'Gradient backgrounds for sections',
    page: const SectionGradientShowcase(),
  ),
  // Existing Features
  ExampleItem(
    icon: Icons.blur_on,
    title: 'Blur Effects',
    subtitle: 'Glassmorphism & frosted glass',
    page: const BlurEffectShowcase(),
  ),
  ExampleItem(
    icon: Icons.image_outlined,
    title: 'Image Backgrounds',
    subtitle: 'Background images for tickets',
    page: const ImageBackgroundShowcase(),
  ),
  ExampleItem(
    icon: Icons.water_drop_outlined,
    title: 'Watermark Showcase',
    subtitle: 'Text watermarks with various effects',
    page: const WatermarkShowcase(),
  ),
  ExampleItem(
    icon: Icons.touch_app,
    title: 'Interactive Ticket',
    subtitle: 'Tap sections for interactions',
    page: const InteractiveTicket(),
  ),
  ExampleItem(
    icon: Icons.flight,
    title: 'Flight Card',
    page: const FlightCard(),
  ),
  ExampleItem(
    icon: Icons.flight_takeoff,
    title: 'Flight Card with Multiple Sections',
    page: const FlightCardMultiSection(),
  ),
  ExampleItem(
    icon: Icons.gradient_outlined,
    title: 'Gradient Card',
    page: const GradientCard(),
  ),
  ExampleItem(
    icon: Icons.border_color,
    title: 'Gradient Border Ticket',
    subtitle: 'Colorful gradient borders',
    page: const GradientBorderTicket(),
  ),
  ExampleItem(
    icon: Icons.auto_awesome,
    title: 'Holographic Ticket',
    page: const HologramTicket(),
  ),
  ExampleItem(
    icon: Icons.people_outline,
    title: 'Social Media Card',
    page: const SocialMedia(),
  ),
  ExampleItem(
    icon: Icons.local_offer_outlined,
    title: 'Sales Offer',
    page: const SalesOffer(),
  ),
  ExampleItem(
    icon: Icons.circle_outlined,
    title: 'Circle Divider',
    page: const CircleDivider(),
  ),
  ExampleItem(
    icon: Icons.waves,
    title: 'Wave Divider',
    page: const WaveDivider(),
  ),
  ExampleItem(
    icon: Icons.waves_outlined,
    title: 'Smooth Wave Divider',
    page: const SmoothWaveDivider(),
  ),
  ExampleItem(
    icon: Icons.receipt_long,
    title: 'Horizontal Ticket',
    page: const HorizontalTicket(),
  ),
  ExampleItem(
    icon: Icons.color_lens_outlined,
    title: 'Colored Sections Ticket',
    page: const ColoredTicket(),
  ),
  ExampleItem(
    icon: Icons.stacked_line_chart,
    title: 'Stacked Ticket',
    page: const StackedTicket(),
  ),
  ExampleItem(
    icon: Icons.gradient,
    title: 'Gradient Variations',
    page: const GradientVariations(),
  ),
];

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ticketcher Demo',
      theme: galleryMonoTheme(),
      debugShowCheckedModeBanner: false,
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ticketcher Examples')),
      body: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.0,
        ),
        padding: const EdgeInsets.all(16),
        itemCount: examples.length,
        itemBuilder: (context, index) {
          return _buildExampleCard(context, examples[index]);
        },
      ),
    );
  }

  Widget _buildExampleCard(BuildContext context, ExampleItem example) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => example.page),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Mono.blueTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(example.icon, size: 22, color: Mono.blue),
                  ),
                  const Icon(Icons.arrow_outward, size: 18, color: Mono.ash),
                ],
              ),
              const Spacer(),
              Text(
                example.title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                  color: Mono.ink,
                ),
              ),
              if (example.subtitle != null) ...[
                const SizedBox(height: 4),
                Text(example.subtitle!, maxLines: 3, style: Mono.caption),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
