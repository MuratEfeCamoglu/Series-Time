import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../theme/app_colors.dart';
import '../../../shared/widgets/motion.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../data/models.dart';
import '../logic.dart';
import '../providers.dart';

const _emoji = {
  ReactionType.funny: '😂',
  ReactionType.love: '😍',
  ReactionType.shocked: '😮',
  ReactionType.sad: '😢',
  ReactionType.angry: '😡',
  ReactionType.bored: '😴',
  ReactionType.mindblown: '🤯',
  ReactionType.scared: '😱',
  ReactionType.epic: '🔥',
  ReactionType.thoughtful: '🤔',
  ReactionType.touched: '🥰',
  ReactionType.tense: '😬',
};

String reactionLabel(AppLocalizations l10n, ReactionType type) =>
    switch (type) {
      ReactionType.funny => l10n.reactionFunny,
      ReactionType.love => l10n.reactionLove,
      ReactionType.shocked => l10n.reactionShocked,
      ReactionType.sad => l10n.reactionSad,
      ReactionType.angry => l10n.reactionAngry,
      ReactionType.bored => l10n.reactionBored,
      ReactionType.mindblown => l10n.reactionMindblown,
      ReactionType.scared => l10n.reactionScared,
      ReactionType.epic => l10n.reactionEpic,
      ReactionType.thoughtful => l10n.reactionThoughtful,
      ReactionType.touched => l10n.reactionTouched,
      ReactionType.tense => l10n.reactionTense,
    };

/// F9: 12 tepki; tepki verildikten sonra her birinin yüzdesi.
class ReactionsSection extends ConsumerWidget {
  const ReactionsSection({super.key, required this.episodeId});

  final int episodeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ref
        .watch(reactionsProvider(episodeId))
        .when(
          data: (state) {
            final percentages = state.mine == null
                ? null
                : reactionPercentages(state.counts);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.reactionsTitle, style: AppTextStyles.title),
                const SizedBox(height: AppSpacing.sm),
                GridView.count(
                  crossAxisCount: _columns(MediaQuery.sizeOf(context).width),
                  shrinkWrap: true,
                  // Varsayılan dolgu MediaQuery üst boşluğunu ekler; başlığın altında boşluk açıyordu.
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                  childAspectRatio: AppSpacing.reactionTileAspectRatio,
                  children: [
                    for (final type in ReactionType.values)
                      _ReactionTile(
                        type: type,
                        selected: state.mine == type,
                        percent: percentages?[type],
                        onTap: () => _tap(context, ref, type),
                      ),
                  ],
                ),
              ],
            );
          },
          loading: () => const LinearProgressIndicator(),
          error: (error, _) => ErrorView(
            error: error,
            onRetry: () => ref.invalidate(reactionsProvider(episodeId)),
          ),
        );
  }

  /// 12 tepki eşit satırlara bölünsün diye sütun sayısı 12'nin böleni seçilir;
  /// 5 sütunda son satır yarım kalıyordu.
  static int _columns(double width) {
    final fit = AppSpacing.columnsFor(
      width,
      AppSpacing.reactionGridColumns,
      AppSpacing.reactionTileMaxWidth,
    );
    return fit >= 6 ? 6 : AppSpacing.reactionGridColumns;
  }

  Future<void> _tap(
    BuildContext context,
    WidgetRef ref,
    ReactionType type,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).saveFailed;
    try {
      await ref.read(reactionsProvider(episodeId).notifier).tap(type);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class _ReactionTile extends StatelessWidget {
  const _ReactionTile({
    required this.type,
    required this.selected,
    required this.percent,
    required this.onTap,
  });

  final ReactionType type;
  final bool selected;

  /// null: kullanıcı henüz tepki vermedi (F9c yüzdeler sonra görünür).
  final int? percent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final value = percent;
    return Semantics(
      selected: selected,
      button: true,
      child: PressScale(
        child: SelectionBounce(
          active: selected,
          child: Material(
            color: selected ? AppColors.accent : AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(AppSpacing.posterRadius),
            child: InkWell(
              key: Key('reaction.${type.name}'),
              borderRadius: BorderRadius.circular(AppSpacing.posterRadius),
              onTap: onTap,
              // Kutu oranı sabit; büyük yazı boyutunda ve dar ekranda taşmasın diye küçülür.
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _emoji[type]!,
                        style: const TextStyle(
                          fontSize: AppSpacing.reactionEmojiSize,
                        ),
                      ),
                      Text(
                        reactionLabel(l10n, type),
                        style: AppTextStyles.caption.copyWith(
                          color: selected
                              ? AppColors.onAccent
                              : AppColors.textPrimary,
                        ),
                      ),
                      if (value != null)
                        Text(
                          l10n.percent(value),
                          key: Key('reaction.${type.name}.percent'),
                          style: AppTextStyles.caption.copyWith(
                            color: selected
                                ? AppColors.onAccent
                                : AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
