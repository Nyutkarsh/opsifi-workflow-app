import 'dart:convert';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SubmissionHistoryWidget extends StatefulWidget {
  final List<dynamic> comments;
  final String title;

  const SubmissionHistoryWidget({
    super.key,
    required this.comments,
    this.title = 'Previous Submission History',
  });

  @override
  State<SubmissionHistoryWidget> createState() =>
      _SubmissionHistoryWidgetState();
}

class _SubmissionHistoryWidgetState extends State<SubmissionHistoryWidget> {
  bool _isExpanded = false;

  List<Map<String, dynamic>> _organizeSubmissions() {
    // Get all validation comments
    List<dynamic> validationComments =
        widget.comments.where((c) => c['is_validation'] == 1).toList();

    // Sort by creation date (oldest first)
    validationComments.sort((a, b) {
      DateTime dateA = DateTime.parse(a['created_at'] ?? '1970-01-01');
      DateTime dateB = DateTime.parse(b['created_at'] ?? '1970-01-01');
      return dateA.compareTo(dateB);
    });

    // Build a map for quick lookup
    Map<String, dynamic> commentMap = {};
    for (var comment in validationComments) {
      commentMap[comment['comment_id']] = {
        'comment': comment,
        'children': [],
      };
    }

    // Build parent-child relationships
    List<Map<String, dynamic>> rootSubmissions = [];
    for (var comment in validationComments) {
      String? parentId = comment['parent_id'];
      if (parentId == null) {
        // Root submission
        rootSubmissions.add(commentMap[comment['comment_id']]);
      } else {
        // Child comment - add to parent's children
        if (commentMap.containsKey(parentId)) {
          commentMap[parentId]['children']
              .add(commentMap[comment['comment_id']]);
        }
      }
    }

    return rootSubmissions;
  }

  // Determine if a comment is a review or resubmission
  bool _isReviewComment(Map<String, dynamic> comment) {
    String title = comment['comment_title'] ?? '';
    // Review comments typically have approval/rejection feedback
    return !title.toLowerCase().contains('resubmitted') &&
        !title.toLowerCase().contains('in review');
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> submissions = _organizeSubmissions();

    if (submissions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header - Clickable to expand/collapse
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.history, color: const Color(0xFF7C3AED), size: 18),
                  const SizedBox(width: 8),
                  Text(
                    widget.title,
                    style: MyStyles.semiBold14.copyWith(
                      color: const Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C3AED),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_countTotalSubmissions(submissions)} Submissions',
                      style: MyStyles.medium10.copyWith(color: Colors.white),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: const Color(0xFF7C3AED),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),

          // Submissions Timeline - Show only when expanded
          if (_isExpanded) ...[
            const SizedBox(height: 16),
            ...List.generate(submissions.length * 2 - 1, (index) {
              if (index.isOdd) {
                // Spacer between submissions
                return const SizedBox(height: 0);
              }
              int submissionIndex = index ~/ 2;
              return _buildSubmissionItem(
                submissions[submissionIndex],
                submissionIndex + 1,
                submissionIndex == submissions.length - 1,
              );
            }),
          ],
        ],
      ),
    );
  }

  int _countTotalSubmissions(List<Map<String, dynamic>> submissions) {
    int count = submissions.length;
    for (var submission in submissions) {
      count += _countChildren(submission['children']);
    }
    return count;
  }

  int _countChildren(List children) {
    int count = 0;
    for (var child in children) {
      if (!_isReviewComment(child['comment'])) {
        count++;
        count += _countChildren(child['children']);
      }
    }
    return count;
  }

  Widget _buildOldWidget(BuildContext context) {
    List<Map<String, dynamic>> submissions = _organizeSubmissions();

    if (submissions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: AppColor.appPrimary.withOpacity(0.05),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColor.appPrimary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      Icons.history,
                      color: AppColor.appPrimary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          widget.title,
                          style: MyStyles.semiBold16.copyWith(
                            color: const Color(0xFF2D3748),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColor.appPrimary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${submissions.length} ${submissions.length == 1 ? 'item' : 'items'}',
                            style: MyStyles.medium10.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppColor.appPrimary,
                  ),
                ],
              ),
            ),
          ),

          // Content
          if (_isExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...List.generate(submissions.length, (index) {
                    return _buildSubmissionItem(
                      submissions[index],
                      index + 1,
                      index == submissions.length - 1,
                    );
                  }),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSubmissionItem(
    Map<String, dynamic> submission,
    int submissionNumber,
    bool isLast,
  ) {
    final comment = submission['comment'];
    final children = submission['children'] as List;
    final user = comment['user'] ?? {};
    final userName = user['name'] ?? 'Unknown';
    final userRole = user['role'] ?? 'USER';
    final createdAt = comment['created_at'] ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Submission card - full width
        Container(
          margin: EdgeInsets.only(
              bottom: children.isNotEmpty ? 8 : (isLast ? 0 : 16)),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row 1: Badge + time
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C3AED),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.assignment_turned_in,
                            size: 12, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          'SUBMISSION #$submissionNumber',
                          style: MyStyles.semiBold12
                              .copyWith(color: Colors.white, fontSize: 8),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _formatRelativeTime(createdAt),
                    style: MyStyles.medium10
                        .copyWith(color: Colors.grey[500], fontSize: 9),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Row 2: Submitted by
              Row(
                children: [
                  Icon(Icons.person, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    'Submitted by: ',
                    style: MyStyles.medium10
                        .copyWith(color: Colors.grey[600], fontSize: 10),
                  ),
                  Flexible(
                    child: Text(
                      '$userName ($userRole)',
                      style: MyStyles.semiBold12.copyWith(
                          color: const Color(0xFF374151), fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              // Row 3: Reviewed by (from review child if exists)
              Builder(builder: (context) {
                Map<String, dynamic>? reviewChild;
                for (var child in children) {
                  if (_isReviewComment(child['comment'])) {
                    reviewChild = child['comment'];
                    break;
                  }
                }
                if (reviewChild == null) return const SizedBox.shrink();
                final reviewUser = reviewChild['user'] ?? {};
                final reviewName = reviewUser['name'] ?? 'Unknown';
                final reviewRole = reviewUser['role'] ?? 'USER';
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle,
                          size: 14, color: Color(0xFF10B981)),
                      const SizedBox(width: 4),
                      Text(
                        'Reviewed by: ',
                        style: MyStyles.medium10
                            .copyWith(color: Colors.grey[600], fontSize: 10),
                      ),
                      Flexible(
                        child: Text(
                          '$reviewName ($reviewRole)',
                          style: MyStyles.semiBold12.copyWith(
                              color: const Color(0xFF374151), fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 8),
              const Divider(height: 1, color: Color(0xFFE5E7EB)),
              const SizedBox(height: 8),
              Text(
                comment['comment_title'] ?? 'Submission',
                style:
                    MyStyles.medium12.copyWith(color: const Color(0xFF374151)),
              ),
              if (comment['comment_description'] != null) ...[
                const SizedBox(height: 8),
                _buildValidationItems(comment, false),
              ],
            ],
          ),
        ),

        // Children at the SAME level - full width, not inside Expanded
        if (children.isNotEmpty)
          Container(
            margin: EdgeInsets.only(bottom: isLast ? 0 : 16),
            child: _buildChildrenRecursive(children, submissionNumber, isLast),
          ),
      ],
    );
  }

  Widget _buildChildrenRecursive(
      List children, int parentSubmissionNumber, bool isParentLast) {
    List<Widget> widgets = [];
    int reviewCount = 0;
    int resubmissionCount = 0;

    for (int i = 0; i < children.length; i++) {
      var child = children[i];
      final childComment = child['comment'];
      bool isLastChild = i == children.length - 1;

      if (_isReviewComment(childComment)) {
        // This is a review
        reviewCount++;
        widgets.add(_buildReviewItem(
          childComment,
          reviewCount,
          isLastChild && isParentLast,
        ));
        if (!isLastChild) widgets.add(const SizedBox(height: 0));
      } else {
        // This is a resubmission (treat as new submission)
        resubmissionCount++;
        widgets.add(_buildResubmissionItem(
          child,
          parentSubmissionNumber,
          resubmissionCount,
          isLastChild && isParentLast,
        ));
        if (!isLastChild) widgets.add(const SizedBox(height: 0));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _buildResubmissionItem(
    Map<String, dynamic> resubmission,
    int parentNumber,
    int resubmissionNumber,
    bool isLast,
  ) {
    final comment = resubmission['comment'];
    final children = resubmission['children'] as List;
    final user = comment['user'] ?? {};
    final userName = user['name'] ?? 'Unknown';
    final userRole = user['role'] ?? 'USER';
    final createdAt = comment['created_at'] ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Resubmission card - full width (arrow shows it is a child item)
        Container(
          margin: EdgeInsets.only(
              bottom: children.isNotEmpty ? 8 : (isLast ? 0 : 16)),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row 1: Badge + time
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C3AED),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.refresh,
                            size: 10, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          'RESUBMISSION',
                          style: MyStyles.semiBold12
                              .copyWith(color: Colors.white, fontSize: 8),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _formatRelativeTime(createdAt),
                    style: MyStyles.medium10.copyWith(color: Colors.grey[500]),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Row 2: Resubmit by
              Row(
                children: [
                  Icon(Icons.person, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    'Resubmit by: ',
                    style: MyStyles.medium10
                        .copyWith(color: Colors.grey[600], fontSize: 10),
                  ),
                  Flexible(
                    child: Text(
                      '$userName ($userRole)',
                      style: MyStyles.semiBold12.copyWith(
                          color: const Color(0xFF374151), fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(height: 1, color: Color(0xFFE5E7EB)),
              const SizedBox(height: 8),
              Text(
                comment['comment_title'] ?? 'Resubmission',
                style:
                    MyStyles.medium12.copyWith(color: const Color(0xFF374151)),
              ),
              if (comment['comment_description'] != null) ...[
                const SizedBox(height: 8),
                _buildValidationItems(comment, false),
              ],
            ],
          ),
        ),

        // Children at SAME level - full width
        if (children.isNotEmpty)
          Container(
            margin: EdgeInsets.only(bottom: isLast ? 0 : 16),
            child: _buildChildrenRecursive(children, parentNumber, isLast),
          ),
      ],
    );
  }

  String _formatRelativeTime(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 0) {
        return '${difference.inDays}d ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours}h ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes}m ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return dateStr;
    }
  }

  // Extract remark from review title (e.g., "Approved - remark text" -> "remark text")
  String? _extractRemark(String reviewTitle) {
    // Check if title contains " - " which separates status from remark
    if (reviewTitle.contains(' - ')) {
      final parts = reviewTitle.split(' - ');
      if (parts.length > 1) {
        final remark = parts.sublist(1).join(' - ').trim();
        if (remark.isNotEmpty) {
          return remark;
        }
      }
    }
    return null;
  }

  Widget _buildReviewItem(
    Map<String, dynamic> review,
    int reviewNumber,
    bool isLast,
  ) {
    final user = review['user'] ?? {};
    final userName = user['name'] ?? 'Unknown';
    final userRole = user['role'] ?? 'USER';
    final createdAt = review['created_at'] ?? '';
    final reviewTitle = review['comment_title'] ?? 'Review';

    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Badge + time
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.rate_review,
                        size: 10, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      'REVIEW',
                      style: MyStyles.semiBold12
                          .copyWith(color: Colors.white, fontSize: 8),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                _formatRelativeTime(createdAt),
                style: MyStyles.medium10
                    .copyWith(color: Colors.grey[500], fontSize: 9),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Row 2: Reviewed by
          Row(
            children: [
              const Icon(Icons.check_circle,
                  size: 14, color: Color(0xFF10B981)),
              const SizedBox(width: 4),
              Text(
                'Reviewed by: ',
                style: MyStyles.medium10
                    .copyWith(color: Colors.grey[600], fontSize: 10),
              ),
              Flexible(
                child: Text(
                  '$userName ($userRole)',
                  style: MyStyles.semiBold12
                      .copyWith(color: const Color(0xFF374151), fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          const SizedBox(height: 8),
          Text(
            reviewTitle,
            style: MyStyles.medium12
                .copyWith(color: const Color(0xFF374151), fontSize: 11),
          ),
          if (review['comment_description'] != null) ...[
            const SizedBox(height: 8),
            _buildValidationItems(review, true),
          ],
          if (_extractRemark(reviewTitle) != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
                border:
                    Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.comment_outlined,
                      size: 12, color: Color(0xFF10B981)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _extractRemark(reviewTitle)!,
                      style: MyStyles.medium12.copyWith(
                          color: const Color(0xFF374151), fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildValidationItems(
    Map<String, dynamic> comment,
    bool isReview,
  ) {
    try {
      String descStr = comment['comment_description'] ?? '[]';
      var items = json.decode(descStr) as List;

      if (items.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...List.generate(items.length, (index) {
            var item = items[index];
            String itemName = item['name'] ?? '';
            String itemValue = item['value'] ?? '';
            String itemStatus = item['status'] ?? 'PENDING';

            IconData itemIcon;
            if (itemName.toUpperCase().contains('VIDEO')) {
              itemIcon = Icons.videocam_outlined;
            } else if (itemName.toUpperCase().contains('IMAGE')) {
              itemIcon = Icons.image_outlined;
            } else if (itemName.toUpperCase().contains('FILE')) {
              itemIcon = Icons.insert_drive_file_outlined;
            } else if (itemName.toUpperCase().contains('AUDIO')) {
              itemIcon = Icons.audio_file_outlined;
            } else {
              itemIcon = Icons.description_outlined;
            }

            Color statusColor;
            String statusLabel;
            IconData statusIcon;

            switch (itemStatus.toUpperCase()) {
              case 'APPROVED':
                statusColor = const Color(0xFF10B981);
                statusLabel = 'Approved';
                statusIcon = Icons.check_circle;
                break;
              case 'REJECTED':
                statusColor = Colors.red;
                statusLabel = 'Not Approved';
                statusIcon = Icons.cancel;
                break;
              case 'INREVIEW':
                statusColor = const Color(0xFFF59E0B);
                statusLabel = 'Pending Review';
                statusIcon = Icons.pending;
                break;
              case 'PENDING':
                statusColor = Colors.grey.shade600;
                statusLabel = 'Pending';
                statusIcon = Icons.hourglass_empty;
                break;
              default:
                statusColor = Colors.grey.shade600;
                statusLabel = itemStatus;
                statusIcon = Icons.info;
            }

            return Container(
              margin:
                  EdgeInsets.only(bottom: index == items.length - 1 ? 0 : 4),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: statusColor.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  // Item Icon
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: (itemName.toUpperCase().contains('FILE')
                              ? Colors.blue
                              : Colors.green)
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(
                      itemIcon,
                      size: 12,
                      color: itemName.toUpperCase().contains('FILE')
                          ? Colors.blue
                          : Colors.green,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          itemName == 'FILE'
                              ? 'File Upload'
                              : itemName == 'CHECKLIST'
                                  ? 'Checklist'
                                  : itemName,
                          style: MyStyles.medium12.copyWith(
                            color: const Color(0xFF374151),
                            fontSize: isReview ? 10 : 11,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                statusIcon,
                                size: 10,
                                color: statusColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                statusLabel,
                                style: MyStyles.medium10.copyWith(
                                  color: statusColor,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Open File Button
                  if (itemValue.isNotEmpty && itemValue != 'COMPLETED')
                    IconButton(
                      icon: Icon(
                        Icons.open_in_new,
                        size: 14,
                        color: Colors.blue,
                      ),
                      onPressed: () => _openFile(itemValue),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: 'Open file',
                    ),
                ],
              ),
            );
          }),
        ],
      );
    } catch (e) {
      print('Error parsing validation items: $e');
      return const SizedBox.shrink();
    }
  }

  bool _isImageFile(String fileName) {
    final lower = fileName.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.gif') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.bmp');
  }

  void _openFile(String fileName) {
    final fileUrl = '${EndPoints.taskRequestFileBaseUrl}/$fileName';
    if (_isImageFile(fileName)) {
      _showImageDialog(fileUrl);
    } else {
      _openInBrowser(fileUrl);
    }
  }

  Future<void> _openInBrowser(String fileUrl) async {
    try {
      final uri = Uri.parse(fileUrl);
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (e) {
      print('Error opening in browser: $e');
    }
  }

  void _showImageDialog(String imageUrl) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            // Image with pinch-to-zoom
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 5.0,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: double.infinity,
                      height: 300,
                      color: Colors.black,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                          color: Colors.white,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: double.infinity,
                    height: 200,
                    color: Colors.grey.shade900,
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.broken_image,
                            color: Colors.white54, size: 48),
                        SizedBox(height: 8),
                        Text('Failed to load image',
                            style: TextStyle(color: Colors.white54)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Close button
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 18),
                ),
              ),
            ),
            // Open in browser button
            Positioned(
              top: 8,
              left: 8,
              child: GestureDetector(
                onTap: () => _openInBrowser(imageUrl),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.open_in_browser,
                          color: Colors.white, size: 14),
                      SizedBox(width: 4),
                      Text('Open in browser',
                          style: TextStyle(color: Colors.white, fontSize: 11)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
