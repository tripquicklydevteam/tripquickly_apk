import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/constants/contacts.dart';
import 'package:tripquickly/core/utils/contact_launcher.dart';
import 'package:tripquickly/features/support/screens/enquiry_screen.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';

/// Ways to reach the team about [about], such as a package name.
Future<void> showExpertSheet(BuildContext context, {required String about}) =>
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Ask us about $about',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.call_outlined),
                title: const Text('Call'),
                subtitle: const Text('+91 ${Contacts.phone}'),
                onTap: () {
                  Navigator.of(sheet).pop();
                  ContactLauncher.call(context, Contacts.phone);
                },
              ),
              ListTile(
                leading: const Icon(Icons.chat_outlined),
                title: const Text('WhatsApp'),
                subtitle: const Text('+91 ${Contacts.phone}'),
                onTap: () {
                  Navigator.of(sheet).pop();
                  ContactLauncher.whatsApp(context, Contacts.phone);
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit_note_rounded),
                title: const Text('Send an enquiry'),
                subtitle: const Text('Our travel expert will call you back'),
                onTap: () {
                  Navigator.of(sheet).pop();
                  context.open<void>(EnquiryScreen(about: about));
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
