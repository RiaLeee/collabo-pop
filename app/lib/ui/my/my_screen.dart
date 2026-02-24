import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';

class MyScreen extends ConsumerWidget {
  const MyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).value;
    final c = AppColors.of(context);
    final currentTheme = ref.watch(themeProvider);
    final isAnon = user?.isAnonymous == true;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 프로필
          GestureDetector(
            onTap: isAnon ? () => _showLoginPrompt(context, ref) : null,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: c.cardLight,
                    radius: 24,
                    child: Icon(Icons.person, color: c.grey),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isAnon ? '게스트' : (user?.email ?? '로그인 필요'),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                        if (isAnon)
                          Text(
                            'Google 로그인으로 전환 →',
                            style: TextStyle(fontSize: 12, color: c.accent),
                          ),
                      ],
                    ),
                  ),
                  if (isAnon)
                    Icon(Icons.chevron_right, color: c.grey, size: 20),
                ],
              ),
            ),
          ),

          // 비회원 경고 배너
          if (isAnon) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: c.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: c.red, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '비회원 상태입니다. 저장된 이벤트·관심 브랜드는 앱 재설치 시 모두 사라집니다.',
                      style: TextStyle(fontSize: 11, color: c.red, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),

          // 프리미엄 배너
          GestureDetector(
            onTap: () => _showPremiumSheet(context),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: c.accent.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.workspace_premium, color: c.accent, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('프리미엄', style: TextStyle(fontWeight: FontWeight.w600)),
                        Text(
                          '광고 제거 + 종료 임박 푸시',
                          style: TextStyle(fontSize: 12, color: c.grey),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: c.grey, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 메뉴
          _tile(context, Icons.notifications_outlined, '알림 설정', () {
            _showNotificationSettings(context);
          }),
          _tile(context, Icons.favorite_border, '관심 브랜드', () {
            context.push('/fav-brands');
          }),
          _tile(context, Icons.palette_outlined, '테마 변경', () {
            _showThemePicker(context, ref, currentTheme);
          }, trailing: currentTheme.label),
          _tile(context, Icons.help_outline, '문의하기', () => context.push('/contact')),
          _tile(context, Icons.description_outlined, '이용약관', () {}),
          _tile(context, Icons.info_outline, '앱 버전', () {}, trailing: '1.0.0'),
          if (user != null && !user.isAnonymous)
            _tile(context, Icons.logout, '로그아웃', () {
              ref.read(authServiceProvider).signOut();
            }),
        ],
      ),
    );
  }

  // ── Google 로그인 유도 ──
  void _showLoginPrompt(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: c.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.account_circle, size: 48, color: c.accent),
            const SizedBox(height: 14),
            const Text('Google 로그인', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              '로그인하면 저장한 이벤트와 관심 브랜드가\n기기 변경 시에도 유지됩니다.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: c.grey, height: 1.5),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  try {
                    await ref.read(authServiceProvider).signInWithGoogle();
                  } catch (_) {}
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.accent,
                  foregroundColor: c.background,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Google로 로그인', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 프리미엄 안내 ──
  void _showPremiumSheet(BuildContext context) {
    final c = AppColors.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: c.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.workspace_premium, color: c.accent, size: 28),
                const SizedBox(width: 10),
                const Text('프리미엄', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 16),
            _premiumItem(c, Icons.block, '광고 완전 제거'),
            _premiumItem(c, Icons.notifications_active, '종료 임박 이벤트 푸시 알림'),
            _premiumItem(c, Icons.star, '관심 브랜드 신규 이벤트 알림'),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: c.cardLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '준비 중입니다',
                textAlign: TextAlign.center,
                style: TextStyle(color: c.grey, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _premiumItem(AppColors c, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: c.accent),
          const SizedBox(width: 10),
          Text(text, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  // ── 알림 설정 ──
  void _showNotificationSettings(BuildContext context) {
    final c = AppColors.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: c.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => const _NotificationSettingsSheet(),
    );
  }

  void _showThemePicker(BuildContext context, WidgetRef ref, CollabTheme current) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ThemePickerSheet(
        onApply: () => ref.read(themeProvider.notifier).apply(),
        onRevert: () => ref.read(themeProvider.notifier).revert(),
        onPreview: (t) => ref.read(themeProvider.notifier).preview(t),
        themeProvider: themeProvider,
      ),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String title, VoidCallback onTap, {String? trailing}) {
    final c = AppColors.of(context);
    return ListTile(
      leading: Icon(icon, color: c.greyLight, size: 22),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      trailing: trailing != null
          ? Text(trailing, style: TextStyle(color: c.grey, fontSize: 12))
          : Icon(Icons.chevron_right, color: c.grey, size: 20),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }
}

/// 알림 설정 바텀시트 (StatefulWidget for toggle state)
class _NotificationSettingsSheet extends StatefulWidget {
  const _NotificationSettingsSheet();

  @override
  State<_NotificationSettingsSheet> createState() => _NotificationSettingsSheetState();
}

class _NotificationSettingsSheetState extends State<_NotificationSettingsSheet> {
  bool _newEvents = true;
  bool _endingSoon = true;
  bool _favBrands = false;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('알림 설정', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.white)),
          const SizedBox(height: 6),
          Text('원하는 알림만 받아보세요', style: TextStyle(fontSize: 13, color: c.grey)),
          const SizedBox(height: 18),
          _toggleTile(c, '새 이벤트 알림', '신규 이벤트가 등록될 때', _newEvents, (v) => setState(() => _newEvents = v)),
          _toggleTile(c, '종료 임박 알림', '저장한 이벤트 종료 2일 전', _endingSoon, (v) => setState(() => _endingSoon = v)),
          _toggleTile(c, '관심 브랜드 알림', '관심 브랜드의 새 이벤트', _favBrands, (v) => setState(() => _favBrands = v)),
          const SizedBox(height: 8),
          Text(
            '프리미엄 구독 시 모든 알림을 이용할 수 있습니다.',
            style: TextStyle(fontSize: 11, color: c.grey),
          ),
        ],
      ),
    );
  }

  Widget _toggleTile(AppColors c, String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: c.grey)),
        value: value,
        activeTrackColor: c.accent,
        onChanged: onChanged,
      ),
    );
  }
}

/// Bottom-sheet with live preview + explicit apply/cancel.
class _ThemePickerSheet extends ConsumerWidget {
  final VoidCallback onApply;
  final VoidCallback onRevert;
  final void Function(CollabTheme) onPreview;
  final NotifierProvider<ThemeNotifier, CollabTheme> themeProvider;

  const _ThemePickerSheet({
    required this.onApply,
    required this.onRevert,
    required this.onPreview,
    required this.themeProvider,
  });

  static const _groups = [
    ('라임', [CollabTheme.limeLight, CollabTheme.limeDark]),
    ('핑크', [CollabTheme.pinkLight, CollabTheme.pinkDark]),
    ('시안', [CollabTheme.cyanLight, CollabTheme.cyanDark]),
    ('퍼플', [CollabTheme.purpleLight, CollabTheme.purpleDark]),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(themeProvider);
    final c = AppColors.of(context);

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) onRevert();
      },
      child: Container(
        decoration: BoxDecoration(
          color: c.background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 36, height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: c.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              '테마 선택',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.white),
            ),
            const SizedBox(height: 6),
            Text(
              '탭하여 미리보기, 적용 버튼으로 저장',
              style: TextStyle(fontSize: 13, color: c.grey),
            ),
            const SizedBox(height: 18),
            // Header labels
            Row(
              children: [
                const SizedBox(width: 48),
                ..._groups.map((g) => Expanded(
                  child: Center(
                    child: Text(g.$1, style: TextStyle(fontSize: 12, color: c.grey, fontWeight: FontWeight.w600)),
                  ),
                )),
              ],
            ),
            const SizedBox(height: 8),
            // Light row
            _themeRow(context, current, '화이트', [for (final g in _groups) g.$2[0]]),
            const SizedBox(height: 8),
            // Dark row
            _themeRow(context, current, '블랙', [for (final g in _groups) g.$2[1]]),
            const SizedBox(height: 20),
            // Apply / Cancel buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      onRevert();
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: c.divider),
                      foregroundColor: c.grey,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('취소', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      onApply();
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.accent,
                      foregroundColor: c.background,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('적용', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _themeRow(BuildContext context, CollabTheme current, String label, List<CollabTheme> themes) {
    final c = AppColors.of(context);
    return Row(
      children: [
        SizedBox(
          width: 48,
          child: Text(label, style: TextStyle(fontSize: 11, color: c.grey)),
        ),
        ...themes.map((theme) {
          final isSelected = theme == current;
          final bgColor = theme.isDark ? const Color(0xFF0D0D0D) : const Color(0xFFFFFFFF);
          final accentColor = theme.accentColor;

          return Expanded(
            child: GestureDetector(
              onTap: () => onPreview(theme),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                height: 56,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                  border: isSelected
                      ? Border.all(color: accentColor, width: 2.5)
                      : Border.all(color: c.divider),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Container(
                        width: 24, height: 24,
                        decoration: BoxDecoration(color: accentColor, shape: BoxShape.circle),
                      ),
                    ),
                    if (isSelected)
                      Positioned(
                        right: 4, top: 4,
                        child: Icon(Icons.check_circle, color: accentColor, size: 16),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
