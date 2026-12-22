import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/account/presentation/widgets/account_bank_card.dart';

/// The accounts as bank cards in their own colours, swiped sideways, with
/// dots for the current one.
class AccountCardCarousel extends StatefulWidget {
  const AccountCardCarousel({
    super.key,
    required this.accounts,
    required this.onTap,
  });

  final List<Account> accounts;
  final ValueChanged<Account> onTap;

  static const height = 196.0;

  @override
  State<AccountCardCarousel> createState() => _AccountCardCarouselState();
}

class _AccountCardCarouselState extends State<AccountCardCarousel> {
  // The next card peeks on the right: there is more to swipe.
  final _controller = PageController(viewportFraction: 0.88);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accounts = widget.accounts;
    final primary = Theme.of(context).colorScheme.primary;

    return Column(
      spacing: 12,
      children: [
        SizedBox(
          height: AccountCardCarousel.height,
          child: PageView.builder(
            controller: _controller,
            // The cards reach the screen's edges; the page has its margins.
            padEnds: false,
            itemCount: accounts.length,
            onPageChanged: (page) => setState(() => _page = page),
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: AnimatedScale(
                // The card in front slightly larger than its neighbours.
                scale: index == _page ? 1 : 0.94,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                child: AccountBankCard(
                  account: accounts[index],
                  onTap: () => widget.onTap(accounts[index]),
                ),
              ),
            ),
          ),
        ),
        if (accounts.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              for (var i = 0; i < accounts.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: i == _page ? 20 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: i == _page
                        ? primary
                        : primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
