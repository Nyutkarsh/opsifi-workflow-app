import 'package:opsifi_flutter/utils/global.dart';

String addStoreIdWithApi(String url,
    {bool? isAmpersand = false, String? date}) {
  if (Globals.storeId != 0 && Globals.storeId.toString().isNotEmpty) {
    if (isAmpersand!) {
      return '$url&store_id=${Globals.storeId.toString()}&date=${date ?? Globals.date.toString()}';
    } else {
      return '$url?store_id=${Globals.storeId.toString()}&date=${Globals.date.toString()}';
    }
  } else {
    return '$url?date=${Globals.date.toString()}';
  }
}

/// Helper function to construct complete file URLs from relative paths
/// Used for displaying images, videos, and downloadable files from CDN
String getFileUrl(String? relativePath) {
  if (relativePath == null || relativePath.isEmpty) {
    return '';
  }

  // Remove leading slash if present
  String cleanPath =
      relativePath.startsWith('/') ? relativePath.substring(1) : relativePath;

  // Construct full URL using base URL without the 'api/v1/' part for CDN files
  String baseUrl = Globals.baseUrl.replaceAll('/workflow_api/api/v1/', '/');
  return '$baseUrl$cleanPath';
}

/// Helper function to strip HTML tags from text content
/// Converts HTML formatted text to plain text for display
String stripHtmlTags(String? htmlText) {
  if (htmlText == null || htmlText.isEmpty) {
    return '';
  }

  // Remove HTML tags using RegExp
  String plainText = htmlText.replaceAll(RegExp(r'<[^>]*>'), '');

  // Decode common HTML entities
  plainText = plainText
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('<br>', '\n')
      .replaceAll('<br/>', '\n')
      .replaceAll('<br />', '\n');

  // Remove extra whitespace and trim
  plainText = plainText.replaceAll(RegExp(r'\s+'), ' ').trim();

  return plainText;
}

/// Helper function to preprocess HTML content for flutter_html widget
/// Replaces CSS variables with actual color values that flutter_html can understand
String preprocessHtmlForFlutter(String? html) {
  if (html == null || html.isEmpty) {
    return '';
  }

  String processedHtml = html;

  // Replace CSS variable colors with actual hex colors
  // These color values match common highlight colors
  processedHtml =
      processedHtml.replaceAll('var(--tt-color-highlight-green)', '#86efac');
  processedHtml =
      processedHtml.replaceAll('var(--tt-color-highlight-yellow)', '#fef08a');
  processedHtml =
      processedHtml.replaceAll('var(--tt-color-highlight-red)', '#fca5a5');
  processedHtml =
      processedHtml.replaceAll('var(--tt-color-highlight-purple)', '#d8b4fe');
  processedHtml =
      processedHtml.replaceAll('var(--tt-color-highlight-blue)', '#93c5fd');
  processedHtml =
      processedHtml.replaceAll('var(--tt-color-highlight-orange)', '#fdba74');
  processedHtml =
      processedHtml.replaceAll('var(--tt-color-highlight-pink)', '#fbcfe8');

  return processedHtml;
}
