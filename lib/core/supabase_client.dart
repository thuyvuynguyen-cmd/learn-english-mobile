import 'package:supabase_flutter/supabase_flutter.dart';

const quotaExceededMsg =
    'Bạn đã hết lượt sử dụng. Nâng cấp tài khoản để tiếp tục.';

SupabaseClient get supabase => Supabase.instance.client;

/// Mirrors `getFunctionError()` from the web app's `lib/supabase.js`:
/// reads the real error message out of a failed edge function call,
/// mapping HTTP 403 to the fixed quota-exceeded message.
String getFunctionErrorMessage(Object error) {
  if (error is FunctionException) {
    if (error.status == 403) return quotaExceededMsg;
    final details = error.details;
    if (details is Map) {
      final msg = details['error'] ?? details['message'];
      if (msg != null) return msg.toString();
    }
    if (details is String && details.trim().isNotEmpty) return details;
    return error.reasonPhrase ?? 'Đã có lỗi xảy ra.';
  }
  if (error is PostgrestException) return error.message;
  if (error is AuthException) return error.message;
  return error.toString();
}
