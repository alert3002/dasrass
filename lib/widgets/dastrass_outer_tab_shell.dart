import 'package:flutter/material.dart';

import '../services/ad_publish_service.dart';
import '../theme/app_theme.dart';
import 'dastrass_main_tab_navigation.dart';
import 'dastrass_mobile_tab_bar.dart';

/// Футер дар ҳамаи саҳифаҳо (як таблетка, 5px аз поён).
class DastrassOuterTabShell extends StatelessWidget {
  const DastrassOuterTabShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tabReserve = mobileTabBarBottomInset(context);
    final onAdd = Uri.parse(location).path == '/add';

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: tabReserve,
            child: child,
          ),
          // Баннер ҳангоми публикация агар корбар аз /add рафта бошад.
          Positioned(
            left: 12,
            right: 12,
            bottom: tabReserve + 8,
            child: ListenableBuilder(
              listenable: AdPublishService.instance,
              builder: (context, _) {
                final pub = AdPublishService.instance;
                if (!pub.isPublishing || onAdd) {
                  return const SizedBox.shrink();
                }
                final pct = pub.progressPercent;
                return Material(
                  elevation: 6,
                  borderRadius: BorderRadius.circular(12),
                  color: Theme.of(context).brightness == Brightness.light
                      ? Colors.white
                      : const Color(0xFF1E2430),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => goMainTab(context, 2),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            pct >= 95
                                ? 'Публикация: сохранение… $pct%'
                                : 'Публикация: загрузка $pct%',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              minHeight: 6,
                              value: pub.progress.clamp(0.0, 1.0),
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Нажмите, чтобы вернуться',
                            style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: DastrassMobileTabBar(
              selectedIndex: mainTabIndexForLocation(location),
              onTab: (i) => goMainTab(context, i),
            ),
          ),
        ],
      ),
    );
  }
}
