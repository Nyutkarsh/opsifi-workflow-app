import 'package:flutter/material.dart';

/// Global status colors for task statuses across the application
/// Provides consistent color definitions and a centralized method to get status colors
class StatusColors {
  // Static color constants for all task statuses
  static const Color notStarted = Color(0xFF6B7280); // Grey
  static const Color ongoing = Color(0xFFF59E0B); // Orange
  static const Color inProgress = Color(0xFFF59E0B); // Orange (same as ongoing)
  static const Color overdue = Color(0xFFEF4444); // Red
  static const Color delayed = Color(0xFFEF4444); // Red (same as overdue)
  static const Color upcoming = Color(0xFF367588); // Teal/Blue-Grey
  static const Color completed = Color(0xFF10B981); // Green
  static const Color modified = Color(0xFF3B82F6); // Blue
  static const Color inReview = Color(0xFFD946EF); // Purple - In Review
  static const Color requestedTask =
      Color(0xFF7C3AED); // Purple - Requested Task
  static const Color all = Color(0xFF6366F1); // Indigo
  static const Color newTask = Color(0xFF3B82F6); // Blue - New Tasks
  static const Color cancelled = Color(0xFFEF4444); // Red - Cancelled
  static const Color alerts = Color(0xFF8B5CF6); // Purple - Alerts

  /// Returns the appropriate color based on status string
  /// Handles various status formats including uppercase, lowercase, and with underscores
  static Color getStatusColor(String status) {
    final normalizedStatus = status.toUpperCase().trim();

    switch (normalizedStatus) {
      case 'NOT_STARTED':
      case 'NOTSTARTED':
        return notStarted;

      case 'ONGOING':
      case 'IN_PROGRESS':
      case 'INPROGRESS':
        return ongoing;

      case 'OVERDUE':
        return overdue;

      case 'DELAYED':
        return delayed;

      case 'UPCOMING':
        return upcoming;

      case 'COMPLETED':
        return completed;

      case 'MODIFIED':
        return modified;

      case 'INREVIEW':
      case 'IN_REVIEW':
        return inReview;

      case 'ALL':
        return all;

      case 'NEW_TASK':
      case 'NEW_TASKS':
      case 'NEWTASK':
      case 'NEWTASKS':
        return newTask;

      case 'CANCELLED':
      case 'CANCEL':
        return cancelled;

      case 'ALERTS':
      case 'ALERT':
        return alerts;

      case 'APPROVALS':
      case 'APPROVAL':
      case 'REQUESTED_TASK':
      case 'REQUESTED TASK':
      case 'REQUESTED':
      case 'REQUEST':
        return requestedTask;

      default:
        // Return a default color for unknown statuses
        return const Color(0xFF6B7280); // Grey as fallback
    }
  }
}
