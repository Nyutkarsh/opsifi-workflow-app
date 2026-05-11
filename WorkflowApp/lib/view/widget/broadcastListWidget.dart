import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BroadcastListWidget extends StatelessWidget {
  const BroadcastListWidget({
    super.key,
    required this.broadcastListData,
    required this.onClickList,
  });

  final broadcastListData;
  final Function() onClickList;

  @override
  Widget build(BuildContext context) {
    final bool isUnread = broadcastListData.notification?.isNotEmpty == true &&
        broadcastListData.notification![0].isRead == false;

    final bool hasImages =
        broadcastListData.image != null && broadcastListData.image!.isNotEmpty;

    return GestureDetector(
      onTap: onClickList,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isUnread
                ? const Color(0xFFD946EF).withOpacity(0.3)
                : const Color(0xFFE2E8F0),
            width: isUnread ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isUnread
                  ? const Color(0xFFD946EF).withOpacity(0.08)
                  : Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Unread indicator bar
            if (isUnread)
              Container(
                height: 3,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFD946EF), Color(0xFFEC4899)],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon avatar
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isUnread
                            ? [
                                const Color(0xFFD946EF).withOpacity(0.15),
                                const Color(0xFFEC4899).withOpacity(0.15),
                              ]
                            : [
                                const Color(0xFFF7FAFC),
                                const Color(0xFFEDF2F7),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.campaign_rounded,
                      size: 22,
                      color: isUnread
                          ? const Color(0xFFD946EF)
                          : const Color(0xFF718096),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                broadcastListData.title?.toString() ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isUnread
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: const Color(0xFF2D3748),
                                  height: 1.3,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (isUnread)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFD946EF),
                                      Color(0xFFEC4899)
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'NEW',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          broadcastListData.message?.toString() ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF718096),
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 12,
                              color: const Color(0xFFA0AEC0),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              DateFormat('dd MMM, yyyy').format(
                                  DateTime.parse(broadcastListData.createdAt!)),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFFA0AEC0),
                              ),
                            ),
                            if (hasImages) ...[
                              const SizedBox(width: 10),
                              Icon(
                                Icons.attach_file_rounded,
                                size: 12,
                                color: const Color(0xFFA0AEC0),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${broadcastListData.image!.length} attachment${broadcastListData.image!.length > 1 ? 's' : ''}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFFA0AEC0),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Chevron
                  const SizedBox(width: 8),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: const Color(0xFFCBD5E0),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
