import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/models/app_result.dart';
import '../../../core/utils/app_logger.dart';
import '../models/event_model.dart';

class EventService {
  static const _tableName = 'birthdays';
  final SupabaseClient _client = Supabase.instance.client;

  Future<AppResult<List<EventModel>>> getBirthdays() async {
    try {
      final response = await _client
          .from(_tableName)
          .select()
          .order('date', ascending: true);
      final birthdays = response.map((row) => EventModel.fromMap(row)).toList();
      logDebug('Fetched ${birthdays.length} birthdays from Supabase.');
      return AppResult.success(birthdays);
    } on PostgrestException catch (error) {
      logDebug('Fetch birthdays failed: ${error.message}');
      return AppResult.failure('Failed to fetch birthdays: ${error.message}');
    } on FormatException catch (error) {
      logDebug('Parse birthdays failed: ${error.message}');
      return AppResult.failure(
        'Failed to parse birthday data: ${error.message}',
      );
    } catch (_) {
      logDebug('Unexpected fetch birthdays error.');
      return AppResult.failure('Unexpected error while fetching birthdays.');
    }
  }

  Future<AppResult<void>> addBirthday(EventModel event) async {
    try {
      await _client.from(_tableName).insert(event.toMap());
      logDebug('Inserted birthday ${event.id} into Supabase.');
      return const AppResult.success(null);
    } on PostgrestException catch (error) {
      logDebug('Add birthday failed: ${error.message}');
      return AppResult.failure('Failed to add birthday: ${error.message}');
    } catch (_) {
      logDebug('Unexpected add birthday error.');
      return AppResult.failure('Unexpected error while adding birthday.');
    }
  }

  Future<AppResult<void>> deleteBirthday(String id) async {
    try {
      await _client.from(_tableName).delete().eq('id', id);
      logDebug('Deleted birthday $id from Supabase.');
      return const AppResult.success(null);
    } on PostgrestException catch (error) {
      logDebug('Delete birthday failed: ${error.message}');
      return AppResult.failure('Failed to delete birthday: ${error.message}');
    } catch (_) {
      logDebug('Unexpected delete birthday error.');
      return AppResult.failure('Unexpected error while deleting birthday.');
    }
  }
}
