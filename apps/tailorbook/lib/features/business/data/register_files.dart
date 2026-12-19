import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// A spreadsheet the tailor picked: its name and text.
typedef PickedRegister = ({String name, String text});

/// Brings a customer register into the app and hands out the template.
/// An interface so tests never touch platform plugins.
abstract interface class RegisterFiles {
  /// `null` when the user cancels.
  Future<PickedRegister?> open();

  /// Shares [contents] as [fileName] through the system share sheet.
  Future<void> share(String fileName, String contents);
}

class PlatformRegisterFiles implements RegisterFiles {
  const new();

  @override
  Future<PickedRegister?> open() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['csv', 'txt'],
    );
    if (picked == null) return null;
    final bytes = await picked.xFile.readAsBytes();
    // Excel saves "CSV UTF-8"; older "CSV" files are Windows-1252, read
    // leniently rather than refused.
    final text = utf8.decode(bytes, allowMalformed: true);
    return (name: picked.name, text: text);
  }

  @override
  Future<void> share(String fileName, String contents) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    // The byte-order mark makes Excel open Urdu text correctly.
    await file.writeAsString('﻿$contents', flush: true);
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
  }
}
