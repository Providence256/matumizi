import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/utils/readable_color.dart';
import 'package:matumizi/src/features/home/presentation/amounts_hidden_controller.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

/// One account as a card: a gradient of its colour with soft circles, its
/// icon and "Default" on top, the name and balance, the currency below.
class AccountBankCard extends ConsumerWidget {
  const AccountBankCard({super.key, required this.account, this.onTap});

  final Account account;
  final VoidCallback? onTap;

  static const radius = 26.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final hidden = ref.watch(amountsHiddenProvider);
    final color = account.iconColor.readable(context);
    final deep = Color.lerp(color, context.palette.shade, 0.35)!;
    final white = context.palette.onAccent;
    final soft = white.withValues(alpha: 0.8);

    return PressableScale(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Material(
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color, deep],
              ),
            ),
            child: InkWell(
              onTap: onTap,
              child: Stack(
                children: [
                  const Positioned(
                    top: -50,
                    right: -30,
                    child: _Circle(size: 160, alpha: 0.14),
                  ),
                  const Positioned(
                    bottom: -70,
                    right: 40,
                    child: _Circle(size: 150, alpha: 0.08),
                  ),
                  // A card of fixed proportions, like a bank card: its text
                  // grows up to 130 % only, or it would spill out. The
                  // name and balance show at full size in the lists.
                  MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.3,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: SvgPicture.asset(
                                  account.iconName,
                                  colorFilter: ColorFilter.mode(
                                    white,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              if (account.isDefault)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: white.withValues(alpha: 0.22),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    spacing: 4,
                                    children: [
                                      Icon(
                                        Icons.star_rounded,
                                        size: 14,
                                        color: white,
                                      ),
                                      Text(
                                        l10n.defaultBadge,
                                        style: context.textStyles.walletBadge
                                            .copyWith(color: white),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            account.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textStyles.walletName.copyWith(
                              color: soft,
                            ),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              hidden
                                  ? hiddenAmount
                                  : MoneyFormat.format(
                                      account.balance,
                                      account.currency,
                                    ),
                              style: context.textStyles.walletBalance.copyWith(
                                color: white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  account.currency.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.textStyles.walletCaption
                                      .copyWith(color: soft),
                                ),
                              ),
                              Text(
                                account.currency.code,
                                style: context.textStyles.walletCode.copyWith(
                                  color: white,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.palette.onAccent.withValues(alpha: alpha),
      ),
    );
  }
}
