import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

import '../../../theme/jebnah_design_tokens.dart';

class MessageBubbleShimmerWidget extends StatelessWidget {
  final bool isMe;

  const MessageBubbleShimmerWidget({super.key, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final double bubbleWidth =
        MediaQuery.sizeOf(context).width * (isMe ? 0.56 : 0.66);

    final BorderRadiusDirectional radius = isMe
        ? const BorderRadiusDirectional.only(
            topStart: Radius.circular(18),
            topEnd: Radius.circular(18),
            bottomStart: Radius.circular(18),
            bottomEnd: Radius.circular(4),
          )
        : const BorderRadiusDirectional.only(
            topStart: Radius.circular(18),
            topEnd: Radius.circular(18),
            bottomEnd: Radius.circular(18),
            bottomStart: Radius.circular(4),
          );

    final Widget avatarSkeleton = Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: JebnahTokens.surfaceMuted(context),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      child: Shimmer(
        duration: const Duration(milliseconds: 1600),
        enabled: true,
        color: JebnahTokens.isDark(context)
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.white.withValues(alpha: 0.65),
        child: Row(
          mainAxisAlignment: isMe
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isMe) ...[
              avatarSkeleton,
              const SizedBox(width: 8),
            ],
            Container(
              height: isMe ? 44 : 54,
              width: bubbleWidth,
              decoration: BoxDecoration(
                borderRadius: radius,
                color: isMe
                    ? (JebnahTokens.isDark(context)
                          ? JebnahTokens.green.withValues(alpha: 0.22)
                          : JebnahTokens.navyDark.withValues(alpha: 0.12))
                    : JebnahTokens.surfaceMuted(context),
              ),
            ),
            if (isMe) ...[
              const SizedBox(width: 8),
              avatarSkeleton,
            ],
          ],
        ),
      ),
    );
  }
}
