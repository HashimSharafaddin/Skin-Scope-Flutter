import 'package:auto_route/auto_route.dart';
import 'package:skin_scope/config/app_dimensions.dart';
import 'package:skin_scope/routes/app_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/colors.dart';
import '../../../../config/strings.dart';

import '../../../../utils/app_methods.dart';
import '../../../../utils/shared_prefrences_helper.dart';
import '../../../utils/common_themes.dart';
import '../../sharedWidgets/custom_input_widget.dart';
import '../../sharedWidgets/main_button.dart';
import '../auth/bloc/auth_bloc.dart';
import '../main/bloc/main_bloc.dart';

@RoutePage()
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  EditProfileScreenState createState() => EditProfileScreenState();
}

class EditProfileScreenState extends State<EditProfileScreen> with SingleTickerProviderStateMixin {
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmNewPassword = true;

  final _formKey = GlobalKey<FormState>();
  final uPasswordTextCtrl = TextEditingController();
  final newPasswordTextCtrl = TextEditingController();
  final confirmNewPasswordTextCtrl = TextEditingController();

  @override
  void dispose() {
    uPasswordTextCtrl.dispose();
    newPasswordTextCtrl.dispose();
    confirmNewPasswordTextCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: statusBarColor,
        title: Text(Strings.changePass.tr()),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              width: double.infinity,
              decoration: BoxDecoration(gradient: getScreenGradient()),
              child: _pageBody(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pageBody(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, scrnState) async {
        if (scrnState is AuthLoading) {
          if (scrnState.isLoading) {
            showProgressDialog(context, Strings.please_wait.tr());
          } else {
            Navigator.of(context, rootNavigator: true).maybePop();
          }
        }

        if (scrnState is UserAuthenticationError) {
          Navigator.of(context, rootNavigator: true).maybePop();
          AppMethods.showMySnackBar(context, Text(scrnState.error));
        }

        if (scrnState is UserRegisteredSuccessful) {
          saveUser(scrnState.userModel);
          BlocProvider.of<MainBloc>(context).add(const LoadArticlesEvent());
          context.back();
        }
      },
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,
          children: [

            Flexible(
              flex: 9,
              child: ListView(
                shrinkWrap: true,
                children: [_credentialsFields()],
              ),
            ),
            const SizedBox(height: 5),
          ],
        );
      },
    );
  }

  Widget _credentialsFields() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [

            const SizedBox(height: 25),
            Icon(CupertinoIcons.lock_shield, size: Dimensions.getWidth(context, 40), color: colorPrimaryButton.withOpacity(0.5)),
            const SizedBox(height: 24),

            CustomInputWidget(
              kController: uPasswordTextCtrl,
              obscureText: _obscureCurrentPassword,
              prefixIcon: Icon(Icons.lock, color: colorGrey),
              endIcon: IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  _obscureCurrentPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: colorGrey,
                ),
                onPressed: () => setState(() => _obscureCurrentPassword = !_obscureCurrentPassword),
              ),
              hintText: Strings.password.tr(),
              validator: (value) {
                if (value == null || value.isEmpty) return '${Strings.enter.tr()} ${Strings.password.tr()}';
                if (value.length < 6) return Strings.passwordLengthMsg.tr();
                return null;
              },
            ),


            const SizedBox(height: 15),


            CustomInputWidget(
              kController: newPasswordTextCtrl,
              obscureText: _obscureNewPassword,
              prefixIcon: Icon(Icons.lock, color: colorGrey),
              endIcon: IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(_obscureNewPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: colorGrey,
                ),
                onPressed: () => setState(() => _obscureNewPassword = !_obscureNewPassword),
              ),
              hintText: Strings.newPassword.tr(),
              validator: (value) {
                final v = value ?? '';
                final currPass = uPasswordTextCtrl.text;
                if (v.isEmpty) {
                  if (currPass.isNotEmpty || confirmNewPasswordTextCtrl.text.isNotEmpty) {
                    return '${Strings.enter.tr()} ${Strings.newPassword.tr()}';
                  }
                  return null;
                }
                if (v.length < 8) return Strings.passwordLengthMsg.tr();
                if (currPass.isEmpty) return '${Strings.enter.tr()} ${Strings.newPassword.tr()}';
                return null;
              },
            ),


            const SizedBox(height: 15),



            CustomInputWidget(
              kController: confirmNewPasswordTextCtrl,
              obscureText: _obscureConfirmNewPassword,
              prefixIcon: Icon(Icons.lock, color: colorGrey),
              endIcon: IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  _obscureConfirmNewPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: colorGrey,
                ),
                onPressed: () => setState(() => _obscureConfirmNewPassword = !_obscureConfirmNewPassword),
              ),
              hintText: Strings.confirmNewPassword.tr(),
              validator: (value) {
                final currPass = uPasswordTextCtrl.text;
                final newP = newPasswordTextCtrl.text;
                final c = value ?? '';
                if (currPass.isNotEmpty && newP.isNotEmpty && c.isEmpty) {return Strings.enterValue.tr();}
                if (currPass.isNotEmpty && newP.isNotEmpty && c != newP) return Strings.confirm_password_does_not_matched.tr();
                return null;
              },
            ),


            const SizedBox(height: 24),


            MainButton(
              text: Strings.save.tr(),
              suffixWidget: const Padding(padding: EdgeInsets.symmetric(horizontal: 5), child: Icon(Icons.save, color: Colors.white,)),
              onTap: () {
                if (_formKey.currentState!.validate()) {
                  final newP = newPasswordTextCtrl.text;
                  final confirmP = confirmNewPasswordTextCtrl.text;
                  FocusManager.instance.primaryFocus?.unfocus();
                  BlocProvider.of<AuthBloc>(context).add(
                    EditUserDataEvent(
                      password: uPasswordTextCtrl.text,
                      newPassword: newPasswordTextCtrl.text,
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
