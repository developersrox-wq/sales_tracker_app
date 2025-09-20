
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:sales_tracker/screens/utility/Colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:sales_tracker/providers/providers.dart';

AppBar topNavigationBar(BuildContext context) {
	final currentLocale = EasyLocalization.of(context)!.locale;

	return AppBar(
		title : Row(
			crossAxisAlignment : CrossAxisAlignment.center,
			mainAxisAlignment : MainAxisAlignment.spaceBetween,
			children : [
				Row(
				children: [
			 Icon(Icons.eco),
			 SizedBox(width : 6),
			 Text(
			  "title".tr(),
			  style : TextStyle(
			 	  fontWeight : FontWeight.bold,
				  fontSize : 19
			  ),
		  )]),
				SizedBox(width: 10),
					Row(children : [
				Icon(LucideIcons.globe2, size: 18,),
				SizedBox(width: 4),
				DropdownButton<Locale>(
					underline: SizedBox(),
					focusColor : Colors.transparent,
					value: currentLocale,
					items: context.supportedLocales.map((locale) {
						return DropdownMenuItem(
							value: locale,
							child: Text(
									locale.languageCode.toUpperCase().tr(),
								style: TextStyle(
									fontSize: 13,
									color: locale == currentLocale ? CustomColor.headingColor : CustomColor.textColor
								),
							),
						);
					}).toList(),
					onChanged: (Locale? locale) {
						if (locale != null && locale != currentLocale) {
							final provider = context.read<LocaleProvider>();
							provider.setLocale(context, locale);
						}
					},
				)
			]
		)]),
		backgroundColor : CustomColor.activeBackgroundColor,
		foregroundColor : CustomColor.headingColor,
	);
}