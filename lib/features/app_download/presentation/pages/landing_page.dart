import 'package:flutter/material.dart';
import 'package:mazr3ty_download/features/app_download/presentation/widgets/landing_navbar.dart';

import '../../../../core/constants/app_colors.dart';
import '../widgets/features_section.dart';
import '../widgets/hero_section.dart';
import '../widgets/how_to_install_section.dart';
import '../widgets/landing_footer.dart';
import '../widgets/latest_download_section.dart';

/// Single-page Mazr3ty Android APK download landing page.
class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _downloadSectionKey = GlobalKey();
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    final scrolled =
        _scrollController.hasClients && _scrollController.offset > 12;
    if (scrolled != _isScrolled) {
      setState(() => _isScrolled = scrolled);
    }
  }

  Future<void> _scrollToDownloadSection() async {
    final targetContext = _downloadSectionKey.currentContext;
    if (targetContext == null) {
      return;
    }
    await Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      alignment: 0.08,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          LandingNavbar(
            isScrolled: _isScrolled,
            onDownloadLinkTap: _scrollToDownloadSection,
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  HeroSection(
                    onScrollToDownloadSection: _scrollToDownloadSection,
                  ),
                  const FeaturesSection(),
                  KeyedSubtree(
                    key: _downloadSectionKey,
                    child: const LatestDownloadSection(),
                  ),
                  const HowToInstallSection(),
                  const LandingFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
