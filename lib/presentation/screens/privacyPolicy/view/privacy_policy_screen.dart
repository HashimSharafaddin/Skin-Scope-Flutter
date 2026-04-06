import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../config/colors.dart';
import '../../../../../config/strings.dart';
import '../../../../../utils/common_themes.dart';
import '../../../sharedWidgets/legal_document_content.dart';

@RoutePage()
class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  List<LegalSection>? _sections;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final raw = await rootBundle.loadString('assets/data/privacy_policy.json');
      final lang = context.locale.languageCode;
      final sections = parseLegalSections(raw, languageCode: lang);
      if (mounted) setState(() => _sections = sections);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: statusBarColor,
      appBar: AppBar(
        backgroundColor: statusBarColor,
        surfaceTintColor: Colors.transparent,
        title: Text(Strings.privacyPolicy.tr()),
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(gradient: getScreenGradient()),
        child: SafeArea(
          child: _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
              : _sections == null
                  ? const Center(child: CircularProgressIndicator())
                  : LegalDocumentScrollView(sections: _sections!),
        ),
      ),
    );
  }
}
