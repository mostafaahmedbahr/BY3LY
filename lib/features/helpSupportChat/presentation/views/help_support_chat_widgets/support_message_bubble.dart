import 'package:by3ly/features/chat/presentation/views/chat_helpers.dart';
import 'package:by3ly/features/helpSupportChat/data/models/support_models.dart';
import 'package:by3ly/main_importants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'support_image.dart';

class SupportMessageBubble extends StatelessWidget {
  const SupportMessageBubble({
    super.key,
    required this.message,
    required this.onImageTap,
  });

  final SupportMessageModel message;
  final VoidCallback? onImageTap;

  static const _corner = Radius.circular(18);
  static const _tail = Radius.circular(4);

  bool get _isDeleted => message.isDeleted == true;

  @override
  Widget build(BuildContext context) {
    final isMine = message.sentByMe;
    final textColor = isMine ? Colors.white : AppColors.text;

    return Align(
          alignment: isMine
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.78,
            ),
            margin: const EdgeInsets.symmetric(vertical: 3.5),
            padding: EdgeInsets.all(message.isImage && !_isDeleted ? 5 : 12),
            decoration: isMine ? _mineDecoration : _supportDecoration,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isMine && !_isDeleted) const _SupportTeamTag(),
                if (_isDeleted)
                  const _DeletedLabel()
                else ...[
                  if (message.isImage)
                    GestureDetector(
                      onTap: onImageTap,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 220,
                          height: 180,
                          child: SupportNetworkImage(rawUrl: message.image),
                        ),
                      ),
                    ),
                  if (message.hasBody)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: Text(
                        message.body!,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: textColor,
                        ),
                      ),
                    ),
                ],
                _MessageMeta(
                  message: message,
                  textColor: textColor,
                  showReadReceipt: isMine && !_isDeleted,
                ),
              ],
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 280.ms, curve: Curves.easeOut)
        .slideY(
          begin: 0.1,
          end: 0,
          duration: 280.ms,
          curve: Curves.easeOutCubic,
        );
  }

  static BoxDecoration get _mineDecoration => BoxDecoration(
    borderRadius: const BorderRadiusDirectional.only(
      topStart: _corner,
      topEnd: _corner,
      bottomStart: _corner,
      bottomEnd: _tail,
    ),
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.secondColor, AppColors.mainColor],
    ),
    boxShadow: [
      BoxShadow(
        color: AppColors.mainColor.withValues(alpha: 0.35),
        blurRadius: 14,
        offset: const Offset(0, 6),
      ),
    ],
  );

  // A getter, not a const: AppColors.surface/border follow the theme.
  static BoxDecoration get _supportDecoration => BoxDecoration(
    color: AppColors.surface,
    borderRadius: const BorderRadiusDirectional.only(
      topStart: _corner,
      topEnd: _corner,
      bottomStart: _tail,
      bottomEnd: _corner,
    ),
    border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.045),
        blurRadius: 10,
        offset: const Offset(0, 3),
      ),
    ],
  );
}

/// "Support team" pill shown on staff replies.
class _SupportTeamTag extends StatelessWidget {
  const _SupportTeamTag();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.headset_mic_rounded,
              size: 10,
              color: AppColors.mainColor,
            ),
            const SizedBox(width: 4),
            Text(
              context.tr(LocaleKeys.supportTeam),
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
                color: AppColors.mainColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeletedLabel extends StatelessWidget {
  const _DeletedLabel();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.block_rounded,
            size: 15,
            color: AppColors.redColor.withValues(alpha: 0.85),
          ),
          const SizedBox(width: 6),
          Text(
            context.tr(LocaleKeys.deletedMessage),
            style: TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: AppColors.redColor.withValues(alpha: 0.9),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Timestamp plus, on my own messages, the sent/read tick.
class _MessageMeta extends StatelessWidget {
  const _MessageMeta({
    required this.message,
    required this.textColor,
    required this.showReadReceipt,
  });

  final SupportMessageModel message;
  final Color textColor;
  final bool showReadReceipt;

  static const _readColor = Color(0xFF9BF5C9);

  @override
  Widget build(BuildContext context) {
    final isRead = message.isRead == true;
    final mutedColor = textColor.withValues(alpha: 0.75);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 2, end: 2, top: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatMessageTimestamp(message.createdAt),
            style: TextStyle(fontSize: 9.5, color: mutedColor),
          ),
          if (showReadReceipt) ...[
            const SizedBox(width: 4),
            Icon(
              isRead ? Icons.done_all_rounded : Icons.done_rounded,
              size: 13,
              color: isRead ? _readColor : mutedColor,
            ),
          ],
        ],
      ),
    );
  }
}
