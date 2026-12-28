import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

class AiResult {
  final String answer;
  final List<String> sources;
  const AiResult(this.answer, this.sources);
}

class AiService {
  // Use the last segment of the deployed URL, not the dashboard label.
  static const functionName = 'super-handler';

  Future<AiResult> request({
    required String action,
    String? courseId,
    String? entryId,
    String? question,
  }) async {
    final response = await Supabase.instance.client.functions
        .invoke(
          functionName,
          body: {
            'action': action,
            'courseId': courseId,
            'entryId': entryId,
            'question': question,
          },
        )
        .timeout(const Duration(seconds: 48));
    final data = response.data;
    return AiResult(data['answer'], List<String>.from(data['sources']));
  }

  static String errorMessage(Object error) {
    if (error is TimeoutException) return 'The assistant timed out. Try again.';
    if (error is FunctionException) {
      switch (error.status) {
        case 0:
          return 'No response from $functionName. Check the function deployment and your connection.';
        case 400:
          return 'Check your question and selected course.';
        case 401:
          return 'Please sign in again.';
        case 413:
          return 'This note is too long. Try a shorter note.';
        case 429:
          return 'Request limit reached. Wait a minute and try again.';
        case 404:
          return 'Supabase could not find $functionName (404). Check the deployed function name.';
        case 502:
          final details = error.details;
          if (details is Map) {
            switch (details['error']) {
              case 'database':
                return 'Could not read your notes from Supabase.';
              case 'model':
                final status = details['providerStatus'];
                return status is int
                    ? 'Groq returned HTTP $status. Check the function logs.'
                    : 'Groq rejected the request. Check the deployed function version.';
              case 'groq_key':
                return 'Groq rejected GROQ_API_KEY. Update it in Supabase Secrets.';
              case 'groq_access':
                return 'Groq denied access (403). Check model permissions in Groq.';
              case 'groq_model':
                return 'Model unavailable. Check GROQ_MODEL in Supabase Secrets.';
              case 'groq_size':
                return 'Too much text for Groq. Try a smaller course or shorter note.';
              case 'groq_request':
                return 'Groq rejected the request format (400). Check the model settings.';
              case 'groq_down':
                return 'Groq is temporarily unavailable. Try again later.';
              case 'invalid':
              case 'truncated':
                return 'The AI answer was incomplete or invalid. Try a shorter question.';
            }
          }
          return 'The assistant service is unavailable (502). Try again later.';
        case 503:
          return 'Check the $functionName deployment and GROQ_API_KEY in Supabase (503).';
        default:
          return 'Supabase returned error ${error.status}. Check the $functionName logs.';
      }
    }
    return 'Could not process the assistant response. Please try again.';
  }
}
