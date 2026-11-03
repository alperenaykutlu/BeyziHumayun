import 'package:flutter/material.dart';
import '../../../../core/constants/order_dimensions.dart';
import '../../../../core/theme/splash_colors.dart';

class Parchment extends StatelessWidget {
  const Parchment(this.title, this.child, {super.key});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.only(bottom: OrderDimensions.padding),
      padding: const EdgeInsets.all(OrderDimensions.padding),
      decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xfffff4d8), SplashColors.parchment],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          border: Border.all(color: SplashColors.goldDark),
          borderRadius: BorderRadius.circular(OrderDimensions.radius),
          boxShadow: const [
            BoxShadow(
                color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))
          ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(title,
            style: const TextStyle(
                fontFamily: 'OrderSlab',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: SplashColors.outlineBrown)),
        const SizedBox(height: 12),
        child
      ]));
}

class DeliveryField extends StatelessWidget {
  const DeliveryField(this.label, this.controller,
      {super.key, this.optional = false, this.last = false});
  final String label;
  final TextEditingController controller;
  final bool optional, last;
  @override
  Widget build(BuildContext context) {
    final type = switch (label) {
      'Telefon' => TextInputType.phone,
      'E-posta' => TextInputType.emailAddress,
      'Posta kodu' => TextInputType.number,
      _ => TextInputType.streetAddress
    };
    return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Focus(
            onFocusChange: (focus) {
              if (focus) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (context.mounted) {
                    Scrollable.ensureVisible(context,
                        alignment: .25,
                        duration:
                            OrderMotion.duration(context, OrderMotion.focus));
                  }
                });
              }
            },
            child: TextFormField(
                controller: controller,
                keyboardType: type,
                enableIMEPersonalizedLearning: false,
                textInputAction:
                    last ? TextInputAction.done : TextInputAction.next,
                style: const TextStyle(color: SplashColors.outlineBrown),
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: InputDecoration(
                    labelText: optional ? '$label (isteğe bağlı)' : label,
                    labelStyle: const TextStyle(color: Color(0xff653b28)),
                    filled: true,
                    fillColor: const Color(0xfffff9ec),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: SplashColors.goldDark, width: 2))),
                validator: (raw) {
                  final v = raw?.trim() ?? '';
                  if (v.isEmpty) {
                    return optional ? null : '$label alanını doldurun.';
                  }
                  if (label == 'Ad soyad' && v.split(RegExp(r'\s+')).length < 2) {
                    return 'Adınızı ve soyadınızı girin.';
                  }
                  if (label == 'E-posta' &&
                      !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v)) {
                    return 'Geçerli bir e-posta adresi girin.';
                  }
                  if (label == 'Telefon' &&
                      !RegExp(r'^(?:\+90|0090|0)?[1-9]\d{9}$')
                          .hasMatch(v.replaceAll(RegExp(r'[\s()-]'), ''))) {
                    return 'Alan koduyla birlikte telefon numarasını girin.';
                  }
                  if (label == 'Posta kodu' && !RegExp(r'^\d{5}$').hasMatch(v)) {
                    return 'Beş haneli posta kodu girin.';
                  }
                  return null;
                })));
  }
}
