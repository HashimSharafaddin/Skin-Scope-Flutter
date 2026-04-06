import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:skin_scope/config/colors.dart';
import 'package:skin_scope/config/strings.dart';
import 'package:skin_scope/data/network/utils/api_callBack.dart';
import 'package:skin_scope/data/network/utils/request_body.dart';
import 'package:skin_scope/domain/repository/app_repository.dart';
import 'package:skin_scope/domain/request/main_request.dart';
import 'package:skin_scope/utils/shared_prefrences_helper.dart';

/// Modal rating flow: shows progress while the API call is in flight; returns the
/// saved rating via [Navigator.pop] on success.
class ReportRatingDialog extends StatefulWidget {
  const ReportRatingDialog({
    super.key,
    required this.theme,
    required this.repository,
    required this.historyId,
    required this.initialRating,
    this.existingRatingHint,
  });

  final ThemeData theme;
  final AppRepository repository;
  final String historyId;
  final double initialRating;
  final double? existingRatingHint;

  @override
  State<ReportRatingDialog> createState() => _ReportRatingDialogState();
}

class _ReportRatingDialogState extends State<ReportRatingDialog> {
  late double _rating;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final r = widget.initialRating;
    _rating = r.clamp(0.0, 5.0);
  }

  Future<void> _submit() async {
    if (_loading) return;
    setState(() => _loading = true);
    final user = getUser();
    widget.repository.setReportRating(
      AppRequestBody(
        value: MainRequest(
          UserId: user.userId,
          body: {
            'historyId': widget.historyId,
            'rating': _rating,
          },
        ),
      ),
      callBack: ApiCallBack<String>(
        onSuccess: (_) {
          if (!mounted) return;
          Navigator.of(context).pop<double>(_rating);
        },
        onError: (r) {
          if (!mounted) return;
          setState(() => _loading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(r.ErrMsg.toString()),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    return PopScope(
      canPop: !_loading,
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            Row(
              children: [
                Icon(Icons.star_rounded, color: theme.colorScheme.primary.withOpacity(0.85), size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    Strings.rateThisResult.tr(),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: theme.colorScheme.primary,
                      inactiveTrackColor: Colors.grey.shade300,
                      thumbColor: theme.colorScheme.primary,
                      overlayColor: theme.colorScheme.primary.withOpacity(0.15),
                    ),
                    child: Slider(
                      value: _rating.clamp(0.0, 5.0),
                      min: 0,
                      max: 5,
                      divisions: 50,
                      label: _rating.toStringAsFixed(1),
                      onChanged: _loading ? null : (v) => setState(() => _rating = v),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: colorPrimaryLight.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _rating.toStringAsFixed(1),
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            if (widget.existingRatingHint != null)
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 8),
                child: Text(
                  '${Strings.previousRating.tr()}: ${widget.existingRatingHint!.toStringAsFixed(1)}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ),
            const SizedBox(height: 8),
            if (_loading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        Strings.savingRating.tr(),
                        style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
                      ),
                    ),
                  ],
                ),
              )
            else
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.tonal(
                  onPressed: _submit,
                  child: Text(Strings.submitRating.tr()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
