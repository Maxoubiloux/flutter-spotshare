import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/features/spot/domain/value_objects/spot_rules.dart';

// The form asks SpotRules, like the use cases: one source of truth.

String? validateSpotTitle(BuildContext context, String? value) =>
    SpotRules.validateTitle(value ?? '')?.toMessage(context);

String? validateSpotDescription(BuildContext context, String? value) =>
    SpotRules.validateDescription(value ?? '')?.toMessage(context);
