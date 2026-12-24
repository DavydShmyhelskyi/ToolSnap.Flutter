// Згенеровано за каталогом помилок сервера (error_codes.json). Текст — з ARB.
// ignore_for_file: non_constant_identifier_names

import 'gen/app_localizations.dart';

/// Назви сторін фото техніки за ключем сервера.
String sideText(AppLocalizations l, String side) => switch (side) {
  'front' => l.errSide_front,
  'back' => l.errSide_back,
  'left' => l.errSide_left,
  'right' => l.errSide_right,
  'dashboard' => l.errSide_dashboard,
  _ => side,
};

/// Текст відмови за кодом або `null`, якщо код застосунку невідомий.
/// [t] накладає переклад із бази поверх вбудованого.
String? serverErrorText(
  AppLocalizations l,
  String? code,
  Map<String, String> params,
  String Function(
    String key,
    String Function() builtIn, [
    Map<String, String> values,
  ])
  t,
) {
  String p(String name) => name == 'list'
      ? (params[name] ?? '')
            .split(', ')
            .map((side) => sideText(l, side))
            .join(', ')
      : params[name] ?? '';
  return switch (code) {
    'access_code_invalid' => t(
      'err_access_code_invalid',
      () => l.err_access_code_invalid,
    ),
    'access_denied' => t('err_access_denied', () => l.err_access_denied),
    'action_not_accepted' => t(
      'err_action_not_accepted',
      () => l.err_action_not_accepted,
    ),
    'action_type_already_exists' => t(
      'err_action_type_already_exists',
      () => l.err_action_type_already_exists,
    ),
    'action_type_not_found' => t(
      'err_action_type_not_found',
      () => l.err_action_type_not_found,
    ),
    'action_type_not_found_for_photo_session' => t(
      'err_action_type_not_found_for_photo_session',
      () => l.err_action_type_not_found_for_photo_session,
    ),
    'action_type_required' => t(
      'err_action_type_required',
      () => l.err_action_type_required,
    ),
    'action_value_invalid' => t(
      'err_action_value_invalid',
      () => l.err_action_value_invalid,
    ),
    'active_assignment_not_found' => t(
      'err_active_assignment_not_found',
      () => l.err_active_assignment_not_found,
    ),
    'admin_login_denied' => t(
      'err_admin_login_denied',
      () => l.err_admin_login_denied,
    ),
    'admin_login_expired' => t(
      'err_admin_login_expired',
      () => l.err_admin_login_expired,
    ),
    'admin_login_forbidden' => t(
      'err_admin_login_forbidden',
      () => l.err_admin_login_forbidden,
    ),
    'admin_login_not_found' => t(
      'err_admin_login_not_found',
      () => l.err_admin_login_not_found,
    ),
    'admin_login_pending' => t(
      'err_admin_login_pending',
      () => l.err_admin_login_pending,
    ),
    'admin_login_subscription' => t(
      'err_admin_login_subscription',
      () => l.err_admin_login_subscription,
    ),
    'admin_panel_forbidden' => t(
      'err_admin_panel_forbidden',
      () => l.err_admin_panel_forbidden,
    ),
    'admin_panel_role_forbidden' => t(
      'err_admin_panel_role_forbidden',
      () => l.err_admin_panel_role_forbidden,
    ),
    'admin_password_login_disabled' => t(
      'err_admin_password_login_disabled',
      () => l.err_admin_password_login_disabled,
    ),
    'amount_not_positive' => t(
      'err_amount_not_positive',
      () => l.err_amount_not_positive,
    ),
    'brand_already_exists' => t(
      'err_brand_already_exists',
      () => l.err_brand_already_exists,
    ),
    'brand_id_empty' => t('err_brand_id_empty', () => l.err_brand_id_empty),
    'brand_not_found' => t('err_brand_not_found', () => l.err_brand_not_found),
    'brand_not_found_for_detected_tool' => t(
      'err_brand_not_found_for_detected_tool',
      () => l.err_brand_not_found_for_detected_tool,
    ),
    'brand_not_found_for_model' => t(
      'err_brand_not_found_for_model',
      () => l.err_brand_not_found_for_model,
    ),
    'brand_not_found_for_tool' => t(
      'err_brand_not_found_for_tool',
      () => l.err_brand_not_found_for_tool,
    ),
    'break_already_running' => t(
      'err_break_already_running',
      () => l.err_break_already_running,
    ),
    'break_before_shift' => t(
      'err_break_before_shift',
      () => l.err_break_before_shift,
    ),
    'break_not_running' => t(
      'err_break_not_running',
      () => l.err_break_not_running,
    ),
    'breaks_outside_shift' => t(
      'err_breaks_outside_shift',
      () => l.err_breaks_outside_shift,
    ),
    'cancel_reason_required' => t(
      'err_cancel_reason_required',
      () => l.err_cancel_reason_required,
    ),
    'claim_description_required' => t(
      'err_claim_description_required',
      () => l.err_claim_description_required,
    ),
    'claim_file_type' => t('err_claim_file_type', () => l.err_claim_file_type),
    'claim_file_types' => t(
      'err_claim_file_types',
      () => l.err_claim_file_types,
    ),
    'color_invalid' => t('err_color_invalid', () => l.err_color_invalid),
    'comment_empty' => t('err_comment_empty', () => l.err_comment_empty),
    'comment_too_long' => t(
      'err_comment_too_long',
      () => l.err_comment_too_long,
    ),
    'company_name_taken' => t(
      'err_company_name_taken',
      () => l.err_company_name_taken,
    ),
    'contour_fields_required' => t(
      'err_contour_fields_required',
      () => l.err_contour_fields_required,
    ),
    'contour_not_found' => t(
      'err_contour_not_found',
      () => l.err_contour_not_found,
    ),
    'contour_path_invalid' => t(
      'err_contour_path_invalid',
      () => l.err_contour_path_invalid,
    ),
    'contour_side_unknown' => t(
      'err_contour_side_unknown',
      () => l.err_contour_side_unknown,
    ),
    'contour_sides_required' => t(
      'err_contour_sides_required',
      () => l.err_contour_sides_required,
    ),
    'correction_reason_required' => t(
      'err_correction_reason_required',
      () => l.err_correction_reason_required,
    ),
    'damage_description_required' => t(
      'err_damage_description_required',
      () => l.err_damage_description_required,
    ),
    'damage_photo_required' => t(
      'err_damage_photo_required',
      () => l.err_damage_photo_required,
    ),
    'debt_not_found' => t('err_debt_not_found', () => l.err_debt_not_found),
    'default_role_not_found' => t(
      'err_default_role_not_found',
      () => l.err_default_role_not_found,
    ),
    'dependency_failed' => t(
      'err_dependency_failed',
      () => l.err_dependency_failed,
    ),
    'detected_tool_not_found' => t(
      'err_detected_tool_not_found',
      () => l.err_detected_tool_not_found,
    ),
    'detected_tool_not_found_for_tool_assignment' => t(
      'err_detected_tool_not_found_for_tool_assignment',
      () => l.err_detected_tool_not_found_for_tool_assignment,
    ),
    'detection_cancelled' => t(
      'err_detection_cancelled',
      () => l.err_detection_cancelled,
    ),
    'detection_daily_limit' => t(
      'err_detection_daily_limit',
      () => l.err_detection_daily_limit,
    ),
    'detection_failed' => t(
      'err_detection_failed',
      () => l.err_detection_failed,
    ),
    'detection_limit_range' => t(
      'err_detection_limit_range',
      () => l.err_detection_limit_range(p('max')),
      {'max': p('max')},
    ),
    'detection_no_photos' => t(
      'err_detection_no_photos',
      () => l.err_detection_no_photos,
    ),
    'detection_not_configured' => t(
      'err_detection_not_configured',
      () => l.err_detection_not_configured,
    ),
    'developer_no_company_data' => t(
      'err_developer_no_company_data',
      () => l.err_developer_no_company_data,
    ),
    'device_disabled_before_send' => t(
      'err_device_disabled_before_send',
      () => l.err_device_disabled_before_send,
    ),
    'dictionary_duplicate' => t(
      'err_dictionary_duplicate',
      () => l.err_dictionary_duplicate,
    ),
    'dictionary_protected' => t(
      'err_dictionary_protected',
      () => l.err_dictionary_protected,
    ),
    'dictionary_system_entry' => t(
      'err_dictionary_system_entry',
      () => l.err_dictionary_system_entry,
    ),
    'document_type_not_found' => t(
      'err_document_type_not_found',
      () => l.err_document_type_not_found,
    ),
    'edit_deadline_passed' => t(
      'err_edit_deadline_passed',
      () => l.err_edit_deadline_passed,
    ),
    'edit_policy_range' => t(
      'err_edit_policy_range',
      () => l.err_edit_policy_range,
    ),
    'email_already_exists' => t(
      'err_email_already_exists',
      () => l.err_email_already_exists,
    ),
    'email_taken' => t('err_email_taken', () => l.err_email_taken),
    'email_same' => t('err_email_same', () => l.err_email_same),
    'email_invalid' => t('err_email_invalid', () => l.err_email_invalid),
    'current_password_wrong' => t(
      'err_current_password_wrong',
      () => l.err_current_password_wrong,
    ),
    'email_change_limit' => t(
      'err_email_change_limit',
      () => l.err_email_change_limit,
    ),
    'email_change_missing' => t(
      'err_email_change_missing',
      () => l.err_email_change_missing,
    ),
    'own_email_needs_confirmation' => t(
      'err_own_email_needs_confirmation',
      () => l.err_own_email_needs_confirmation,
    ),
    'email_not_sent' => t('err_email_not_sent', () => l.err_email_not_sent),
    'file_empty' => t('err_file_empty', () => l.err_file_empty),
    'file_empty_or_too_large' => t(
      'err_file_empty_or_too_large',
      () => l.err_file_empty_or_too_large,
    ),
    'file_images_only' => t(
      'err_file_images_only',
      () => l.err_file_images_only,
    ),
    'file_images_only_accepted' => t(
      'err_file_images_only_accepted',
      () => l.err_file_images_only_accepted,
    ),
    'file_name_required' => t(
      'err_file_name_required',
      () => l.err_file_name_required,
    ),
    'file_name_too_long' => t(
      'err_file_name_too_long',
      () => l.err_file_name_too_long,
    ),
    'file_not_image' => t('err_file_not_image', () => l.err_file_not_image),
    'file_over_10mb' => t('err_file_over_10mb', () => l.err_file_over_10mb),
    'file_required' => t('err_file_required', () => l.err_file_required),
    'file_stream_required' => t(
      'err_file_stream_required',
      () => l.err_file_stream_required,
    ),
    'file_stream_unreadable' => t(
      'err_file_stream_unreadable',
      () => l.err_file_stream_unreadable,
    ),
    'file_too_large' => t(
      'err_file_too_large',
      () => l.err_file_too_large(p('max')),
      {'max': p('max')},
    ),
    'fuel_kind_unknown' => t(
      'err_fuel_kind_unknown',
      () => l.err_fuel_kind_unknown,
    ),
    'fuel_log_already_reviewed' => t(
      'err_fuel_log_already_reviewed',
      () => l.err_fuel_log_already_reviewed,
    ),
    'fuel_log_not_found' => t(
      'err_fuel_log_not_found',
      () => l.err_fuel_log_not_found,
    ),
    'fuel_receipt_add' => t(
      'err_fuel_receipt_add',
      () => l.err_fuel_receipt_add,
    ),
    'fuel_receipt_required' => t(
      'err_fuel_receipt_required',
      () => l.err_fuel_receipt_required,
    ),
    'gemini_rate_limited' => t(
      'err_gemini_rate_limited',
      () => l.err_gemini_rate_limited,
    ),
    'grant_duration_range' => t(
      'err_grant_duration_range',
      () => l.err_grant_duration_range,
    ),
    'import_brand_required_tool' => t(
      'err_import_brand_required_tool',
      () => l.err_import_brand_required_tool,
    ),
    'import_brand_required_vehicle' => t(
      'err_import_brand_required_vehicle',
      () => l.err_import_brand_required_vehicle,
    ),
    'import_control_chars' => t(
      'err_import_control_chars',
      () => l.err_import_control_chars,
    ),
    'import_cost_negative' => t(
      'err_import_cost_negative',
      () => l.err_import_cost_negative,
    ),
    'import_formula' => t('err_import_formula', () => l.err_import_formula),
    'import_hash_required' => t(
      'err_import_hash_required',
      () => l.err_import_hash_required,
    ),
    'import_latitude_range' => t(
      'err_import_latitude_range',
      () => l.err_import_latitude_range,
    ),
    'import_location_type_missing' => t(
      'err_import_location_type_missing',
      () => l.err_import_location_type_missing(p('value')),
      {'value': p('value')},
    ),
    'import_longitude_range' => t(
      'err_import_longitude_range',
      () => l.err_import_longitude_range,
    ),
    'import_mode_invalid' => t(
      'err_import_mode_invalid',
      () => l.err_import_mode_invalid,
    ),
    'import_no_coordinates' => t(
      'err_import_no_coordinates',
      () => l.err_import_no_coordinates,
    ),
    'import_no_coordinates_required' => t(
      'err_import_no_coordinates_required',
      () => l.err_import_no_coordinates_required,
    ),
    'import_no_rows' => t('err_import_no_rows', () => l.err_import_no_rows),
    'import_not_number' => t(
      'err_import_not_number',
      () => l.err_import_not_number(p('column'), p('value')),
      {'column': p('column'), 'value': p('value')},
    ),
    'import_plate_or_vin' => t(
      'err_import_plate_or_vin',
      () => l.err_import_plate_or_vin,
    ),
    'import_price_negative' => t(
      'err_import_price_negative',
      () => l.err_import_price_negative,
    ),
    'import_record_exists' => t(
      'err_import_record_exists',
      () => l.err_import_record_exists,
    ),
    'import_required' => t(
      'err_import_required',
      () => l.err_import_required(p('column')),
      {'column': p('column')},
    ),
    'import_role_invalid' => t(
      'err_import_role_invalid',
      () => l.err_import_role_invalid(p('worker'), p('admin'), p('value')),
      {'worker': p('worker'), 'admin': p('admin'), 'value': p('value')},
    ),
    'import_role_missing' => t(
      'err_import_role_missing',
      () => l.err_import_role_missing,
    ),
    'import_row_failed' => t(
      'err_import_row_failed',
      () => l.err_import_row_failed,
    ),
    'import_row_invalid' => t(
      'err_import_row_invalid',
      () => l.err_import_row_invalid,
    ),
    'import_rows_duplicated' => t(
      'err_import_rows_duplicated',
      () => l.err_import_rows_duplicated,
    ),
    'import_status_missing' => t(
      'err_import_status_missing',
      () => l.err_import_status_missing(p('value')),
      {'value': p('value')},
    ),
    'import_too_many_rows' => t(
      'err_import_too_many_rows',
      () => l.err_import_too_many_rows(p('max')),
      {'max': p('max')},
    ),
    'import_type_unknown' => t(
      'err_import_type_unknown',
      () => l.err_import_type_unknown,
    ),
    'import_unit_invalid' => t(
      'err_import_unit_invalid',
      () => l.err_import_unit_invalid(p('value')),
      {'value': p('value')},
    ),
    'import_value_too_long' => t(
      'err_import_value_too_long',
      () => l.err_import_value_too_long(p('max')),
      {'max': p('max')},
    ),
    'import_year_invalid' => t(
      'err_import_year_invalid',
      () => l.err_import_year_invalid,
    ),
    'import_yes_no' => t(
      'err_import_yes_no',
      () => l.err_import_yes_no(p('column')),
      {'column': p('column')},
    ),
    'inactive_user' => t('err_inactive_user', () => l.err_inactive_user),
    'invalid_credentials' => t(
      'err_invalid_credentials',
      () => l.err_invalid_credentials,
    ),
    'invalid_data' => t('err_invalid_data', () => l.err_invalid_data),
    'invalid_password' => t(
      'err_invalid_password',
      () => l.err_invalid_password,
    ),
    'invalid_refresh_token' => t(
      'err_invalid_refresh_token',
      () => l.err_invalid_refresh_token,
    ),
    'invalid_user_password' => t(
      'err_invalid_user_password',
      () => l.err_invalid_user_password,
    ),
    'items_required' => t('err_items_required', () => l.err_items_required),
    'language_unknown' => t(
      'err_language_unknown',
      () => l.err_language_unknown,
    ),
    'location_already_exists' => t(
      'err_location_already_exists',
      () => l.err_location_already_exists,
    ),
    'location_not_found' => t(
      'err_location_not_found',
      () => l.err_location_not_found,
    ),
    'location_not_found_for_assignment' => t(
      'err_location_not_found_for_assignment',
      () => l.err_location_not_found_for_assignment,
    ),
    'location_not_found_for_tool_assignment' => t(
      'err_location_not_found_for_tool_assignment',
      () => l.err_location_not_found_for_tool_assignment,
    ),
    'location_required' => t(
      'err_location_required',
      () => l.err_location_required,
    ),
    'location_type_already_exists' => t(
      'err_location_type_already_exists',
      () => l.err_location_type_already_exists,
    ),
    'location_type_not_found' => t(
      'err_location_type_not_found',
      () => l.err_location_type_not_found,
    ),
    'location_type_not_found_for_location' => t(
      'err_location_type_not_found_for_location',
      () => l.err_location_type_not_found_for_location,
    ),
    'login_code_create_failed' => t(
      'err_login_code_create_failed',
      () => l.err_login_code_create_failed,
    ),
    'login_required' => t('err_login_required', () => l.err_login_required),
    'maintenance_not_found' => t(
      'err_maintenance_not_found',
      () => l.err_maintenance_not_found,
    ),
    'model_already_exists' => t(
      'err_model_already_exists',
      () => l.err_model_already_exists,
    ),
    'model_brand_mismatch_for_tool' => t(
      'err_model_brand_mismatch_for_tool',
      () => l.err_model_brand_mismatch_for_tool,
    ),
    'model_id_empty' => t('err_model_id_empty', () => l.err_model_id_empty),
    'model_mismatch_for_detected_tool' => t(
      'err_model_mismatch_for_detected_tool',
      () => l.err_model_mismatch_for_detected_tool,
    ),
    'model_not_found' => t('err_model_not_found', () => l.err_model_not_found),
    'model_not_found_for_detected_tool' => t(
      'err_model_not_found_for_detected_tool',
      () => l.err_model_not_found_for_detected_tool,
    ),
    'model_not_found_for_tool' => t(
      'err_model_not_found_for_tool',
      () => l.err_model_not_found_for_tool,
    ),
    'model_type_mismatch_for_tool' => t(
      'err_model_type_mismatch_for_tool',
      () => l.err_model_type_mismatch_for_tool,
    ),
    'module_disabled' => t('err_module_disabled', () => l.err_module_disabled),
    'module_unknown' => t('err_module_unknown', () => l.err_module_unknown),
    'nickname_taken' => t('err_nickname_taken', () => l.err_nickname_taken),
    'nickname_too_long' => t(
      'err_nickname_too_long',
      () => l.err_nickname_too_long(p('max'), p('noteMax')),
      {'max': p('max'), 'noteMax': p('noteMax')},
    ),
    'not_assigned_to_you' => t(
      'err_not_assigned_to_you',
      () => l.err_not_assigned_to_you,
    ),
    'object_not_found' => t(
      'err_object_not_found',
      () => l.err_object_not_found,
    ),
    'own_account_only' => t(
      'err_own_account_only',
      () => l.err_own_account_only,
    ),
    'own_role_change_forbidden' => t(
      'err_own_role_change_forbidden',
      () => l.err_own_role_change_forbidden,
    ),
    'password_reset_forbidden' => t(
      'err_password_reset_forbidden',
      () => l.err_password_reset_forbidden,
    ),
    'payment_failed' => t('err_payment_failed', () => l.err_payment_failed),
    'payment_kind_unknown' => t(
      'err_payment_kind_unknown',
      () => l.err_payment_kind_unknown,
    ),
    'payment_unavailable' => t(
      'err_payment_unavailable',
      () => l.err_payment_unavailable,
    ),
    'period_invalid' => t('err_period_invalid', () => l.err_period_invalid),
    'permission_required' => t(
      'err_permission_required',
      () => l.err_permission_required,
    ),
    'permission_unknown' => t(
      'err_permission_unknown',
      () => l.err_permission_unknown,
    ),
    'phone_format' => t('err_phone_format', () => l.err_phone_format),
    'phone_taken' => t('err_phone_taken', () => l.err_phone_taken),
    'photo_add_required' => t(
      'err_photo_add_required',
      () => l.err_photo_add_required,
    ),
    'photo_check_decided' => t(
      'err_photo_check_decided',
      () => l.err_photo_check_decided,
    ),
    'photo_check_not_open' => t(
      'err_photo_check_not_open',
      () => l.err_photo_check_not_open,
    ),
    'photo_for_detection_not_found' => t(
      'err_photo_for_detection_not_found',
      () => l.err_photo_for_detection_not_found,
    ),
    'photo_foreign' => t('err_photo_foreign', () => l.err_photo_foreign),
    'photo_missing_sides' => t(
      'err_photo_missing_sides',
      () => l.err_photo_missing_sides(p('list')),
      {'list': p('list')},
    ),
    'photo_required' => t('err_photo_required', () => l.err_photo_required),
    'photo_session_not_found' => t(
      'err_photo_session_not_found',
      () => l.err_photo_session_not_found,
    ),
    'photo_session_not_found_for_detected_tool' => t(
      'err_photo_session_not_found_for_detected_tool',
      () => l.err_photo_session_not_found_for_detected_tool,
    ),
    'photo_session_not_found_for_photo' => t(
      'err_photo_session_not_found_for_photo',
      () => l.err_photo_session_not_found_for_photo,
    ),
    'photo_type_already_exists' => t(
      'err_photo_type_already_exists',
      () => l.err_photo_type_already_exists,
    ),
    'photo_type_not_found' => t(
      'err_photo_type_not_found',
      () => l.err_photo_type_not_found,
    ),
    'photo_type_not_found_for_tool_photo' => t(
      'err_photo_type_not_found_for_tool_photo',
      () => l.err_photo_type_not_found_for_tool_photo,
    ),
    'photo_type_not_found_for_vehicle_photo' => t(
      'err_photo_type_not_found_for_vehicle_photo',
      () => l.err_photo_type_not_found_for_vehicle_photo,
    ),
    'photo_type_required' => t(
      'err_photo_type_required',
      () => l.err_photo_type_required,
    ),
    'photo_used' => t('err_photo_used', () => l.err_photo_used),
    'reason_required' => t('err_reason_required', () => l.err_reason_required),
    'receipt_photo_required' => t(
      'err_receipt_photo_required',
      () => l.err_receipt_photo_required,
    ),
    'receipt_required' => t(
      'err_receipt_required',
      () => l.err_receipt_required,
    ),
    'record_gone' => t('err_record_gone', () => l.err_record_gone),
    'record_in_use' => t('err_record_in_use', () => l.err_record_in_use),
    'record_not_found' => t(
      'err_record_not_found',
      () => l.err_record_not_found,
    ),
    'refresh_token_expired' => t(
      'err_refresh_token_expired',
      () => l.err_refresh_token_expired,
    ),
    'rental_closed' => t('err_rental_closed', () => l.err_rental_closed),
    'rental_deposit_exceeded' => t(
      'err_rental_deposit_exceeded',
      () => l.err_rental_deposit_exceeded,
    ),
    'rental_due_before_start' => t(
      'err_rental_due_before_start',
      () => l.err_rental_due_before_start,
    ),
    'rental_handed_over' => t(
      'err_rental_handed_over',
      () => l.err_rental_handed_over,
    ),
    'rental_item_closed' => t(
      'err_rental_item_closed',
      () => l.err_rental_item_closed,
    ),
    'rental_item_duplicated' => t(
      'err_rental_item_duplicated',
      () => l.err_rental_item_duplicated,
    ),
    'rental_item_handed_over' => t(
      'err_rental_item_handed_over',
      () => l.err_rental_item_handed_over,
    ),
    'rental_item_returned' => t(
      'err_rental_item_returned',
      () => l.err_rental_item_returned,
    ),
    'rental_items_required' => t(
      'err_rental_items_required',
      () => l.err_rental_items_required,
    ),
    'rental_not_found' => t(
      'err_rental_not_found',
      () => l.err_rental_not_found,
    ),
    'rental_not_returned' => t(
      'err_rental_not_returned',
      () => l.err_rental_not_returned,
    ),
    'rental_partially_returned' => t(
      'err_rental_partially_returned',
      () => l.err_rental_partially_returned,
    ),
    'rental_price_negative' => t(
      'err_rental_price_negative',
      () => l.err_rental_price_negative,
    ),
    'rental_return_before_start' => t(
      'err_rental_return_before_start',
      () => l.err_rental_return_before_start,
    ),
    'rental_tool_in_rental' => t(
      'err_rental_tool_in_rental',
      () => l.err_rental_tool_in_rental(p('serial')),
      {'serial': p('serial')},
    ),
    'rental_tool_on_hands' => t(
      'err_rental_tool_on_hands',
      () => l.err_rental_tool_on_hands(p('serial')),
      {'serial': p('serial')},
    ),
    'rental_tool_unavailable' => t(
      'err_rental_tool_unavailable',
      () => l.err_rental_tool_unavailable(p('serial')),
      {'serial': p('serial')},
    ),
    'renter_name_required' => t(
      'err_renter_name_required',
      () => l.err_renter_name_required,
    ),
    'renter_not_found' => t(
      'err_renter_not_found',
      () => l.err_renter_not_found,
    ),
    'renter_required' => t('err_renter_required', () => l.err_renter_required),
    'repair_cost_negative' => t(
      'err_repair_cost_negative',
      () => l.err_repair_cost_negative,
    ),
    'report_amount_required' => t(
      'err_report_amount_required',
      () => l.err_report_amount_required,
    ),
    'report_clarify_required' => t(
      'err_report_clarify_required',
      () => l.err_report_clarify_required,
    ),
    'report_decision_made' => t(
      'err_report_decision_made',
      () => l.err_report_decision_made,
    ),
    'report_last_photo' => t(
      'err_report_last_photo',
      () => l.err_report_last_photo,
    ),
    'report_no_responsible' => t(
      'err_report_no_responsible',
      () => l.err_report_no_responsible,
    ),
    'report_not_found' => t(
      'err_report_not_found',
      () => l.err_report_not_found,
    ),
    'report_not_yours' => t(
      'err_report_not_yours',
      () => l.err_report_not_yours,
    ),
    'report_object_required' => t(
      'err_report_object_required',
      () => l.err_report_object_required,
    ),
    'report_payer_unknown' => t(
      'err_report_payer_unknown',
      () => l.err_report_payer_unknown,
    ),
    'report_photos_range' => t(
      'err_report_photos_range',
      () => l.err_report_photos_range(p('max')),
      {'max': p('max')},
    ),
    'report_photos_too_large' => t(
      'err_report_photos_too_large',
      () => l.err_report_photos_too_large,
    ),
    'report_severity_required' => t(
      'err_report_severity_required',
      () => l.err_report_severity_required,
    ),
    'report_stage_unknown' => t(
      'err_report_stage_unknown',
      () => l.err_report_stage_unknown,
    ),
    'report_status_invalid' => t(
      'err_report_status_invalid',
      () => l.err_report_status_invalid,
    ),
    'report_status_unknown' => t(
      'err_report_status_unknown',
      () => l.err_report_status_unknown,
    ),
    'report_subject_required' => t(
      'err_report_subject_required',
      () => l.err_report_subject_required,
    ),
    'report_too_many_photos' => t(
      'err_report_too_many_photos',
      () => l.err_report_too_many_photos(p('max')),
      {'max': p('max')},
    ),
    'report_too_many_tools' => t(
      'err_report_too_many_tools',
      () => l.err_report_too_many_tools,
    ),
    'report_tool_not_found' => t(
      'err_report_tool_not_found',
      () => l.err_report_tool_not_found,
    ),
    'report_type_unknown' => t(
      'err_report_type_unknown',
      () => l.err_report_type_unknown,
    ),
    'request_file_not_image' => t(
      'err_request_file_not_image',
      () => l.err_request_file_not_image,
    ),
    'request_text_required' => t(
      'err_request_text_required',
      () => l.err_request_text_required,
    ),
    'request_type_unknown' => t(
      'err_request_type_unknown',
      () => l.err_request_type_unknown,
    ),
    'role_already_exists' => t(
      'err_role_already_exists',
      () => l.err_role_already_exists,
    ),
    'role_assign_forbidden' => t(
      'err_role_assign_forbidden',
      () => l.err_role_assign_forbidden,
    ),
    'role_in_use' => t('err_role_in_use', () => l.err_role_in_use),
    'role_not_found' => t('err_role_not_found', () => l.err_role_not_found),
    'role_not_found_for_authentication' => t(
      'err_role_not_found_for_authentication',
      () => l.err_role_not_found_for_authentication,
    ),
    'role_not_found_for_user' => t(
      'err_role_not_found_for_user',
      () => l.err_role_not_found_for_user,
    ),
    'self_coupling' => t('err_self_coupling', () => l.err_self_coupling),
    'serial_too_long' => t('err_serial_too_long', () => l.err_serial_too_long),
    'session_disabled' => t(
      'err_session_disabled',
      () => l.err_session_disabled,
    ),
    'session_ended' => t('err_session_ended', () => l.err_session_ended),
    'session_required' => t(
      'err_session_required',
      () => l.err_session_required,
    ),
    'shift_already_open' => t(
      'err_shift_already_open',
      () => l.err_shift_already_open,
    ),
    'shift_end_before_start' => t(
      'err_shift_end_before_start',
      () => l.err_shift_end_before_start,
    ),
    'shift_end_earlier' => t(
      'err_shift_end_earlier',
      () => l.err_shift_end_earlier,
    ),
    'shift_end_in_future' => t(
      'err_shift_end_in_future',
      () => l.err_shift_end_in_future,
    ),
    'shift_not_found' => t('err_shift_not_found', () => l.err_shift_not_found),
    'shift_not_open' => t('err_shift_not_open', () => l.err_shift_not_open),
    'shift_reopen_forbidden' => t(
      'err_shift_reopen_forbidden',
      () => l.err_shift_reopen_forbidden,
    ),
    'shifts_overlap' => t('err_shifts_overlap', () => l.err_shifts_overlap),
    'sign_in_required' => t(
      'err_sign_in_required',
      () => l.err_sign_in_required,
    ),
    'status_unknown' => t('err_status_unknown', () => l.err_status_unknown),
    'subscription_expired' => t(
      'err_subscription_expired',
      () => l.err_subscription_expired,
    ),
    'subscription_payment_required' => t(
      'err_subscription_payment_required',
      () => l.err_subscription_payment_required,
    ),
    'subscription_period_invalid' => t(
      'err_subscription_period_invalid',
      () => l.err_subscription_period_invalid,
    ),
    'showcase_action_unavailable' => t(
      'err_showcase_action_unavailable',
      () => l.err_showcase_action_unavailable,
    ),
    'showcase_ended' => t('err_showcase_ended', () => l.err_showcase_ended),
    'showcase_missing' => t(
      'err_showcase_missing',
      () => l.err_showcase_missing,
    ),
    'comparison_limit_reached' => t(
      'err_comparison_limit_reached',
      () => l.err_comparison_limit_reached,
    ),
    'comparison_photos_invalid' => t(
      'err_comparison_photos_invalid',
      () => l.err_comparison_photos_invalid,
    ),
    'comparison_failed' => t(
      'err_comparison_failed',
      () => l.err_comparison_failed,
    ),
    'subscription_required' => t(
      'err_subscription_required',
      () => l.err_subscription_required,
    ),
    'sync_action_invalid' => t(
      'err_sync_action_invalid',
      () => l.err_sync_action_invalid,
    ),
    'sync_action_unknown' => t(
      'err_sync_action_unknown',
      () => l.err_sync_action_unknown,
    ),
    'sync_file_broken' => t(
      'err_sync_file_broken',
      () => l.err_sync_file_broken,
    ),
    'sync_key_reused' => t('err_sync_key_reused', () => l.err_sync_key_reused),
    'sync_module_disabled' => t(
      'err_sync_module_disabled',
      () => l.err_sync_module_disabled,
    ),
    'sync_rental_admin_only' => t(
      'err_sync_rental_admin_only',
      () => l.err_sync_rental_admin_only,
    ),
    'sync_subscription_expired' => t(
      'err_sync_subscription_expired',
      () => l.err_sync_subscription_expired,
    ),
    'sync_subscription_required' => t(
      'err_sync_subscription_required',
      () => l.err_sync_subscription_required,
    ),
    'sync_too_many_actions' => t(
      'err_sync_too_many_actions',
      () => l.err_sync_too_many_actions(p('max')),
      {'max': p('max')},
    ),
    'system_role_protected' => t(
      'err_system_role_protected',
      () => l.err_system_role_protected,
    ),
    'temporary_password_change_required' => t(
      'err_temporary_password_change_required',
      () => l.err_temporary_password_change_required,
    ),
    'theme_unknown' => t('err_theme_unknown', () => l.err_theme_unknown),
    'time_in_future' => t('err_time_in_future', () => l.err_time_in_future),
    'too_many_attempts' => t(
      'err_too_many_attempts',
      () => l.err_too_many_attempts,
    ),
    'too_many_ids' => t('err_too_many_ids', () => l.err_too_many_ids),
    'too_many_password_attempts' => t(
      'err_too_many_password_attempts',
      () => l.err_too_many_password_attempts,
    ),
    'photos_locked' => t('err_photos_locked', () => l.err_photos_locked),
    'too_many_session_photos' => t(
      'err_too_many_session_photos',
      () => l.err_too_many_session_photos,
    ),
    'tool_already_exists' => t(
      'err_tool_already_exists',
      () => l.err_tool_already_exists,
    ),
    'tool_already_rented' => t(
      'err_tool_already_rented',
      () => l.err_tool_already_rented,
    ),
    'tool_already_taken' => t(
      'err_tool_already_taken',
      () => l.err_tool_already_taken,
    ),
    'tool_assignment_already_exists' => t(
      'err_tool_assignment_already_exists',
      () => l.err_tool_assignment_already_exists,
    ),
    'tool_assignment_already_returned' => t(
      'err_tool_assignment_already_returned',
      () => l.err_tool_assignment_already_returned,
    ),
    'tool_assignment_due_date_in_past' => t(
      'err_tool_assignment_due_date_in_past',
      () => l.err_tool_assignment_due_date_in_past,
    ),
    'tool_assignment_evidence' => t(
      'err_tool_assignment_evidence',
      () => l.err_tool_assignment_evidence,
    ),
    'tool_assignment_not_damaged' => t(
      'err_tool_assignment_not_damaged',
      () => l.err_tool_assignment_not_damaged,
    ),
    'tool_assignment_not_found' => t(
      'err_tool_assignment_not_found',
      () => l.err_tool_assignment_not_found,
    ),
    'tool_assignment_not_found_for_tool_transfer' => t(
      'err_tool_assignment_not_found_for_tool_transfer',
      () => l.err_tool_assignment_not_found_for_tool_transfer,
    ),
    'tool_damage_description_required' => t(
      'err_tool_damage_description_required',
      () => l.err_tool_damage_description_required,
    ),
    'tool_liability_already_closed' => t(
      'err_tool_liability_already_closed',
      () => l.err_tool_liability_already_closed,
    ),
    'tool_liability_already_open' => t(
      'err_tool_liability_already_open',
      () => l.err_tool_liability_already_open,
    ),
    'tool_liability_assignment_not_found' => t(
      'err_tool_liability_assignment_not_found',
      () => l.err_tool_liability_assignment_not_found,
    ),
    'tool_liability_claim_already_pending' => t(
      'err_tool_liability_claim_already_pending',
      () => l.err_tool_liability_claim_already_pending,
    ),
    'tool_liability_no_pending_claim' => t(
      'err_tool_liability_no_pending_claim',
      () => l.err_tool_liability_no_pending_claim,
    ),
    'tool_liability_not_debt' => t(
      'err_tool_liability_not_debt',
      () => l.err_tool_liability_not_debt,
    ),
    'tool_liability_not_editable' => t(
      'err_tool_liability_not_editable',
      () => l.err_tool_liability_not_editable,
    ),
    'tool_liability_not_found' => t(
      'err_tool_liability_not_found',
      () => l.err_tool_liability_not_found,
    ),
    'tool_liability_not_found_for_assignment' => t(
      'err_tool_liability_not_found_for_assignment',
      () => l.err_tool_liability_not_found_for_assignment,
    ),
    'tool_liability_not_pending_damage' => t(
      'err_tool_liability_not_pending_damage',
      () => l.err_tool_liability_not_pending_damage,
    ),
    'tool_not_assigned_to_user' => t(
      'err_tool_not_assigned_to_user',
      () => l.err_tool_not_assigned_to_user,
    ),
    'tool_not_assigned_to_you' => t(
      'err_tool_not_assigned_to_you',
      () => l.err_tool_not_assigned_to_you,
    ),
    'tool_not_found' => t('err_tool_not_found', () => l.err_tool_not_found),
    'tool_not_found_for_tool_assignment' => t(
      'err_tool_not_found_for_tool_assignment',
      () => l.err_tool_not_found_for_tool_assignment,
    ),
    'tool_not_found_for_tool_photo' => t(
      'err_tool_not_found_for_tool_photo',
      () => l.err_tool_not_found_for_tool_photo,
    ),
    'tool_not_found_for_tool_transfer' => t(
      'err_tool_not_found_for_tool_transfer',
      () => l.err_tool_not_found_for_tool_transfer,
    ),
    'tool_photo_already_exists' => t(
      'err_tool_photo_already_exists',
      () => l.err_tool_photo_already_exists,
    ),
    'tool_photo_not_found' => t(
      'err_tool_photo_not_found',
      () => l.err_tool_photo_not_found,
    ),
    'tool_rented' => t('err_tool_rented', () => l.err_tool_rented),
    'tool_status_already_exists' => t(
      'err_tool_status_already_exists',
      () => l.err_tool_status_already_exists,
    ),
    'tool_status_not_found' => t(
      'err_tool_status_not_found',
      () => l.err_tool_status_not_found,
    ),
    'tool_status_not_found_for_tool' => t(
      'err_tool_status_not_found_for_tool',
      () => l.err_tool_status_not_found_for_tool,
    ),
    'tool_status_required' => t(
      'err_tool_status_required',
      () => l.err_tool_status_required,
    ),
    'tool_transfer_assignment_closed' => t(
      'err_tool_transfer_assignment_closed',
      () => l.err_tool_transfer_assignment_closed,
    ),
    'tool_transfer_evidence' => t(
      'err_tool_transfer_evidence',
      () => l.err_tool_transfer_evidence,
    ),
    'tool_transfer_not_found' => t(
      'err_tool_transfer_not_found',
      () => l.err_tool_transfer_not_found,
    ),
    'tool_transfer_not_pending' => t(
      'err_tool_transfer_not_pending',
      () => l.err_tool_transfer_not_pending,
    ),
    'tool_transfer_pending_already_exists' => t(
      'err_tool_transfer_pending_already_exists',
      () => l.err_tool_transfer_pending_already_exists,
    ),
    'tool_transfer_self_transfer' => t(
      'err_tool_transfer_self_transfer',
      () => l.err_tool_transfer_self_transfer,
    ),
    'tool_transfer_unauthorized' => t(
      'err_tool_transfer_unauthorized',
      () => l.err_tool_transfer_unauthorized,
    ),
    'tool_type_already_exists' => t(
      'err_tool_type_already_exists',
      () => l.err_tool_type_already_exists,
    ),
    'tool_type_not_found' => t(
      'err_tool_type_not_found',
      () => l.err_tool_type_not_found,
    ),
    'tool_type_not_found_for_detected_tool' => t(
      'err_tool_type_not_found_for_detected_tool',
      () => l.err_tool_type_not_found_for_detected_tool,
    ),
    'tool_type_not_found_for_model' => t(
      'err_tool_type_not_found_for_model',
      () => l.err_tool_type_not_found_for_model,
    ),
    'tool_type_not_found_for_tool' => t(
      'err_tool_type_not_found_for_tool',
      () => l.err_tool_type_not_found_for_tool,
    ),
    'tool_type_required' => t(
      'err_tool_type_required',
      () => l.err_tool_type_required,
    ),
    'tool_unavailable' => t(
      'err_tool_unavailable',
      () => l.err_tool_unavailable,
    ),
    'tool_unavailable_for_transfer' => t(
      'err_tool_unavailable_for_transfer',
      () => l.err_tool_unavailable_for_transfer,
    ),
    'transfer_not_for_you' => t(
      'err_transfer_not_for_you',
      () => l.err_transfer_not_for_you,
    ),
    'transfer_not_found' => t(
      'err_transfer_not_found',
      () => l.err_transfer_not_found,
    ),
    'transfer_to_self' => t(
      'err_transfer_to_self',
      () => l.err_transfer_to_self,
    ),
    'translation_fields_required' => t(
      'err_translation_fields_required',
      () => l.err_translation_fields_required,
    ),
    'unexpected' => t('err_unexpected', () => l.err_unexpected),
    'usage_negative' => t('err_usage_negative', () => l.err_usage_negative),
    'usage_required' => t('err_usage_required', () => l.err_usage_required),
    'user_action_forbidden' => t(
      'err_user_action_forbidden',
      () => l.err_user_action_forbidden,
    ),
    'user_already_exists' => t(
      'err_user_already_exists',
      () => l.err_user_already_exists,
    ),
    'user_change_forbidden' => t(
      'err_user_change_forbidden',
      () => l.err_user_change_forbidden,
    ),
    'user_delete_forbidden' => t(
      'err_user_delete_forbidden',
      () => l.err_user_delete_forbidden,
    ),
    'user_id_required' => t(
      'err_user_id_required',
      () => l.err_user_id_required,
    ),
    'user_in_use' => t('err_user_in_use', () => l.err_user_in_use),
    'user_not_active' => t('err_user_not_active', () => l.err_user_not_active),
    'user_not_found' => t('err_user_not_found', () => l.err_user_not_found),
    'user_not_found_for_assignment' => t(
      'err_user_not_found_for_assignment',
      () => l.err_user_not_found_for_assignment,
    ),
    'user_not_found_for_fuel_log' => t(
      'err_user_not_found_for_fuel_log',
      () => l.err_user_not_found_for_fuel_log,
    ),
    'user_not_found_for_photo_session' => t(
      'err_user_not_found_for_photo_session',
      () => l.err_user_not_found_for_photo_session,
    ),
    'user_not_found_for_tool_assignment' => t(
      'err_user_not_found_for_tool_assignment',
      () => l.err_user_not_found_for_tool_assignment,
    ),
    'user_not_found_for_tool_transfer' => t(
      'err_user_not_found_for_tool_transfer',
      () => l.err_user_not_found_for_tool_transfer,
    ),
    'user_not_found_for_transfer' => t(
      'err_user_not_found_for_transfer',
      () => l.err_user_not_found_for_transfer,
    ),
    'user_session_not_found' => t(
      'err_user_session_not_found',
      () => l.err_user_session_not_found,
    ),
    'username_format' => t('err_username_format', () => l.err_username_format),
    'username_taken' => t('err_username_taken', () => l.err_username_taken),
    'validation_failed' => t(
      'err_validation_failed',
      () => l.err_validation_failed,
    ),
    'value_too_long' => t('err_value_too_long', () => l.err_value_too_long),
    'vehicle_already_assigned' => t(
      'err_vehicle_already_assigned',
      () => l.err_vehicle_already_assigned,
    ),
    'vehicle_already_coupled' => t(
      'err_vehicle_already_coupled',
      () => l.err_vehicle_already_coupled,
    ),
    'vehicle_already_exists' => t(
      'err_vehicle_already_exists',
      () => l.err_vehicle_already_exists,
    ),
    'vehicle_assignment_already_returned' => t(
      'err_vehicle_assignment_already_returned',
      () => l.err_vehicle_assignment_already_returned,
    ),
    'vehicle_assignment_evidence' => t(
      'err_vehicle_assignment_evidence',
      () => l.err_vehicle_assignment_evidence,
    ),
    'vehicle_assignment_not_found' => t(
      'err_vehicle_assignment_not_found',
      () => l.err_vehicle_assignment_not_found,
    ),
    'vehicle_brand_already_exists' => t(
      'err_vehicle_brand_already_exists',
      () => l.err_vehicle_brand_already_exists,
    ),
    'vehicle_brand_in_use' => t(
      'err_vehicle_brand_in_use',
      () => l.err_vehicle_brand_in_use,
    ),
    'vehicle_brand_not_found' => t(
      'err_vehicle_brand_not_found',
      () => l.err_vehicle_brand_not_found,
    ),
    'vehicle_brand_not_found_for_model' => t(
      'err_vehicle_brand_not_found_for_model',
      () => l.err_vehicle_brand_not_found_for_model,
    ),
    'vehicle_category_already_exists' => t(
      'err_vehicle_category_already_exists',
      () => l.err_vehicle_category_already_exists,
    ),
    'vehicle_category_in_use' => t(
      'err_vehicle_category_in_use',
      () => l.err_vehicle_category_in_use,
    ),
    'vehicle_category_not_found' => t(
      'err_vehicle_category_not_found',
      () => l.err_vehicle_category_not_found,
    ),
    'vehicle_category_not_found_for_model' => t(
      'err_vehicle_category_not_found_for_model',
      () => l.err_vehicle_category_not_found_for_model,
    ),
    'vehicle_coupling_already_closed' => t(
      'err_vehicle_coupling_already_closed',
      () => l.err_vehicle_coupling_already_closed,
    ),
    'vehicle_coupling_holder_only' => t(
      'err_vehicle_coupling_holder_only',
      () => l.err_vehicle_coupling_holder_only,
    ),
    'vehicle_coupling_not_found' => t(
      'err_vehicle_coupling_not_found',
      () => l.err_vehicle_coupling_not_found,
    ),
    'vehicle_document_not_found' => t(
      'err_vehicle_document_not_found',
      () => l.err_vehicle_document_not_found,
    ),
    'vehicle_document_type_already_exists' => t(
      'err_vehicle_document_type_already_exists',
      () => l.err_vehicle_document_type_already_exists,
    ),
    'vehicle_document_type_in_use' => t(
      'err_vehicle_document_type_in_use',
      () => l.err_vehicle_document_type_in_use,
    ),
    'vehicle_document_type_not_found' => t(
      'err_vehicle_document_type_not_found',
      () => l.err_vehicle_document_type_not_found,
    ),
    'vehicle_in_use' => t('err_vehicle_in_use', () => l.err_vehicle_in_use),
    'vehicle_maintenance_not_found' => t(
      'err_vehicle_maintenance_not_found',
      () => l.err_vehicle_maintenance_not_found,
    ),
    'vehicle_model_already_exists' => t(
      'err_vehicle_model_already_exists',
      () => l.err_vehicle_model_already_exists,
    ),
    'vehicle_model_in_use' => t(
      'err_vehicle_model_in_use',
      () => l.err_vehicle_model_in_use,
    ),
    'vehicle_model_mismatch' => t(
      'err_vehicle_model_mismatch',
      () => l.err_vehicle_model_mismatch,
    ),
    'vehicle_model_not_found' => t(
      'err_vehicle_model_not_found',
      () => l.err_vehicle_model_not_found,
    ),
    'vehicle_model_not_found_for_vehicle' => t(
      'err_vehicle_model_not_found_for_vehicle',
      () => l.err_vehicle_model_not_found_for_vehicle,
    ),
    'vehicle_not_assigned_to_user' => t(
      'err_vehicle_not_assigned_to_user',
      () => l.err_vehicle_not_assigned_to_user,
    ),
    'vehicle_not_assigned_to_you' => t(
      'err_vehicle_not_assigned_to_you',
      () => l.err_vehicle_not_assigned_to_you,
    ),
    'vehicle_not_found' => t(
      'err_vehicle_not_found',
      () => l.err_vehicle_not_found,
    ),
    'vehicle_not_found_for_assignment' => t(
      'err_vehicle_not_found_for_assignment',
      () => l.err_vehicle_not_found_for_assignment,
    ),
    'vehicle_not_found_for_coupling' => t(
      'err_vehicle_not_found_for_coupling',
      () => l.err_vehicle_not_found_for_coupling,
    ),
    'vehicle_not_found_for_document' => t(
      'err_vehicle_not_found_for_document',
      () => l.err_vehicle_not_found_for_document,
    ),
    'vehicle_not_found_for_fuel_log' => t(
      'err_vehicle_not_found_for_fuel_log',
      () => l.err_vehicle_not_found_for_fuel_log,
    ),
    'vehicle_not_found_for_maintenance' => t(
      'err_vehicle_not_found_for_maintenance',
      () => l.err_vehicle_not_found_for_maintenance,
    ),
    'vehicle_not_found_for_photo' => t(
      'err_vehicle_not_found_for_photo',
      () => l.err_vehicle_not_found_for_photo,
    ),
    'vehicle_photo_not_found' => t(
      'err_vehicle_photo_not_found',
      () => l.err_vehicle_photo_not_found,
    ),
    'vehicle_status_already_exists' => t(
      'err_vehicle_status_already_exists',
      () => l.err_vehicle_status_already_exists,
    ),
    'vehicle_status_in_use' => t(
      'err_vehicle_status_in_use',
      () => l.err_vehicle_status_in_use,
    ),
    'vehicle_status_not_found' => t(
      'err_vehicle_status_not_found',
      () => l.err_vehicle_status_not_found,
    ),
    'vehicle_transfer_already_pending' => t(
      'err_vehicle_transfer_already_pending',
      () => l.err_vehicle_transfer_already_pending,
    ),
    'vehicle_transfer_assignment_closed' => t(
      'err_vehicle_transfer_assignment_closed',
      () => l.err_vehicle_transfer_assignment_closed,
    ),
    'vehicle_transfer_evidence' => t(
      'err_vehicle_transfer_evidence',
      () => l.err_vehicle_transfer_evidence,
    ),
    'vehicle_transfer_not_found' => t(
      'err_vehicle_transfer_not_found',
      () => l.err_vehicle_transfer_not_found,
    ),
    'vehicle_transfer_not_pending' => t(
      'err_vehicle_transfer_not_pending',
      () => l.err_vehicle_transfer_not_pending,
    ),
    'vehicle_transfer_unauthorized' => t(
      'err_vehicle_transfer_unauthorized',
      () => l.err_vehicle_transfer_unauthorized,
    ),
    'vehicle_written_off' => t(
      'err_vehicle_written_off',
      () => l.err_vehicle_written_off,
    ),
    'work_note_required' => t(
      'err_work_note_required',
      () => l.err_work_note_required,
    ),
    'work_report_not_found' => t(
      'err_work_report_not_found',
      () => l.err_work_report_not_found,
    ),
    _ => null,
  };
}

/// Назва поля для людини або `null`: службові поля їй нічого не скажуть.
String? fieldText(AppLocalizations l, String? field) => switch (field) {
  'fullName' => l.errField_fullName,
  'email' => l.errField_email,
  'phone' => l.errField_phone,
  'username' => l.errField_username,
  'password' => l.errField_password,
  'newPassword' => l.errField_newPassword,
  'currentPassword' => l.errField_currentPassword,
  'companyName' => l.errField_companyName,
  'title' => l.errField_title,
  'name' => l.errField_name,
  'address' => l.errField_address,
  'latitude' => l.errField_latitude,
  'longitude' => l.errField_longitude,
  'note' => l.errField_note,
  'comment' => l.errField_comment,
  'description' => l.errField_description,
  'text' => l.errField_text,
  'reason' => l.errField_reason,
  'price' => l.errField_price,
  'amount' => l.errField_amount,
  'cost' => l.errField_cost,
  'deposit' => l.errField_deposit,
  'prepayment' => l.errField_prepayment,
  'liters' => l.errField_liters,
  'usageAtEvent' => l.errField_usageAtEvent,
  'serialNumber' => l.errField_serialNumber,
  'plateNumber' => l.errField_plateNumber,
  'vin' => l.errField_vin,
  'yearMade' => l.errField_yearMade,
  'number' => l.errField_number,
  'dueAt' => l.errField_dueAt,
  'endedAt' => l.errField_endedAt,
  'file' => l.errField_file,
  'photos' => l.errField_photos,
  'photoSessionId' => l.errField_photoSessionId,
  'toolId' => l.errField_toolId,
  'toolTypeId' => l.errField_toolTypeId,
  'toolStatusId' => l.errField_toolStatusId,
  'brandId' => l.errField_brandId,
  'modelId' => l.errField_modelId,
  'locationId' => l.errField_locationId,
  'takenLocationId' => l.errField_takenLocationId,
  'returnedLocationId' => l.errField_returnedLocationId,
  'locationTypeId' => l.errField_locationTypeId,
  'userId' => l.errField_userId,
  'toUserId' => l.errField_toUserId,
  'roleId' => l.errField_roleId,
  'vehicleId' => l.errField_vehicleId,
  'vehicleCategoryId' => l.errField_vehicleCategoryId,
  'vehicleStatusId' => l.errField_vehicleStatusId,
  'vehicleBrandId' => l.errField_vehicleBrandId,
  'vehicleDocumentTypeId' => l.errField_vehicleDocumentTypeId,
  'renterId' => l.errField_renterId,
  _ => null,
};

/// Чому значення поля не прийнято.
String fieldRuleText(
  AppLocalizations l,
  String field,
  String? rule,
  Map<String, Object?> params,
) {
  final (min, max) = ('${params['min'] ?? ''}', '${params['max'] ?? ''}');
  return switch (rule) {
    'required' => l.errRuleRequired(field),
    'too_long' => l.errRuleTooLong(field, max),
    'too_short' => l.errRuleTooShort(field, min),
    'range' when max.isEmpty => l.errRuleRangeMin(field, min),
    'range' when min.isEmpty => l.errRuleRangeMax(field, max),
    'range' => l.errRuleRange(field, min, max),
    'format' => l.errRuleFormat(field),
    _ => l.errRuleInvalid(field),
  };
}
