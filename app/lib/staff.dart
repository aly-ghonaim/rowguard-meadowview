import 'package:supabase_flutter/supabase_flutter.dart';

class StaffMember {
  const StaffMember({required this.fullName, required this.role});
  final String fullName;
  final String role; // receptionist, doctor, nurse, manager or admin
}

/// The signed-in user's own staff row, or null if they have none (unknown
/// login, or deactivated: RLS hides the row). maybeSingle() returns null
/// instead of throwing when the database refuses or finds nothing.
Future<StaffMember?> fetchCurrentStaff() async {
  final client = Supabase.instance.client;
  final userId = client.auth.currentUser?.id;
  if (userId == null) return null;
  final row = await client
      .from('staff')
      .select('full_name, role')
      .eq('user_id', userId)
      .maybeSingle();
  if (row == null) return null;
  return StaffMember(
    fullName: row['full_name'] as String,
    role: row['role'] as String,
  );
}

/// Admin dashboard: active staff per role, plus 'inactive' for deactivated
/// logins. RLS gives only the admin every staff row.
Future<Map<String, int>> fetchStaffCounts() async {
  final rows = await Supabase.instance.client
      .from('staff')
      .select('role, is_active');
  final counts = <String, int>{};
  for (final r in rows) {
    final key = r['is_active'] == true ? r['role'] as String : 'inactive';
    counts[key] = (counts[key] ?? 0) + 1;
  }
  return counts;
}
