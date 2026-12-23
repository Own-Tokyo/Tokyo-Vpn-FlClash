import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

const _botUrl = 'https://t.me/TokyoVpnsBot';
const _channelUrl = 'https://t.me/TokyoVpns';

/// The Tokyo Vpn banner at the top of the dashboard: the name, a link to the
/// bot where configs are sold and a link to the news channel.
class TokyoPromoCard extends StatelessWidget {
  const TokyoPromoCard({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primaryContainer,
            scheme.surfaceContainerHigh,
          ],
        ),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Text('🌸', style: TextStyle(fontSize: 26)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tokyo Vpn',
                        style: AppTextStyle.title2
                            .of(context)
                            .copyWith(color: scheme.onSurface),
                      ),
                      Text(
                        'Premium VPN Solutions',
                        style: AppTextStyle.footnote
                            .of(context)
                            .copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _PromoButton(
              emoji: '🤖',
              text: 'برای خرید کانفیگ V2Ray وارد ربات شوید!',
              hint: 'ضربه بزنید  ·  @TokyoVpnsBot',
              filled: true,
              url: _botUrl,
            ),
            const SizedBox(height: 10),
            _PromoButton(
              emoji: '📢',
              text: 'برای اطلاع‌رسانی از برنامه وارد کانال شوید!',
              hint: 'ضربه بزنید  ·  @TokyoVpns',
              filled: false,
              url: _channelUrl,
            ),
          ],
        ),
      ),
    );
  }
}

class _PromoButton extends StatelessWidget {
  const _PromoButton({
    required this.emoji,
    required this.text,
    required this.hint,
    required this.filled,
    required this.url,
  });

  final String emoji;
  final String text;
  final String hint;
  final bool filled;
  final String url;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final fg = filled ? scheme.onPrimary : scheme.onSurface;
    final sub = filled
        ? scheme.onPrimary.withValues(alpha: 0.8)
        : scheme.onSurfaceVariant;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => dialogs.openUrl(url),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: filled ? scheme.primary : null,
          border: filled
              ? null
              : Border.all(color: scheme.outline.withValues(alpha: 0.6)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      text,
                      style: AppTextStyle.subheadline
                          .of(context)
                          .copyWith(color: fg, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hint,
                      style: AppTextStyle.caption1
                          .of(context)
                          .copyWith(color: sub),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
