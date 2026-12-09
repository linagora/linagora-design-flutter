import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

enum _FileType {
  document('Report.pdf', Icons.description_outlined),
  folder('Project', Icons.folder_outlined),
  photo('Photo.jpg', Icons.image_outlined);

  const _FileType(this.filename, this.icon);

  final String filename;
  final IconData icon;
}

@widgetbook.UseCase(name: 'Save to Drive', type: LinagoraAttachmentChip)
Widget linagoraAttachmentChipUseCase(BuildContext context) {
  final state = context.knobs.object.dropdown(
    label: 'State',
    options: LinagoraAttachmentDriveState.values,
    labelBuilder: (state) => state.name,
  );
  final longName = context.knobs.boolean(label: 'Long filename');
  final fileType = context.knobs.object.dropdown(
    label: 'File type',
    options: _FileType.values,
    labelBuilder: (type) => type.name,
  );
  final overflow = context.knobs.int.slider(
    label: 'Hidden attachments',
    min: 0,
    max: 12,
    initialValue: 5,
  );
  final savingAll = context.knobs.boolean(label: 'Save-all progress');
  final filename = longName
      ? 'Final project delivery – December ${fileType.filename}'
      : fileType.filename;

  LinagoraAttachmentChip chip(LinagoraAttachmentDriveState state) {
    return LinagoraAttachmentChip(
      data: LinagoraAttachmentChipData(
        name: filename,
        fileIcon: Icon(fileType.icon, size: 16),
        driveState: state,
      ),
      saveLabel: 'Save to Drive',
      checkingLabel: 'Checking Drive',
      savingLabel: 'Saving to Drive',
      savedLabel: 'Saved to Drive',
      openInDriveLabel: 'Open in Drive',
      downloadLabel: 'Download attachment',
      onSave: () {},
      onOpenInDrive: () {},
      onDownload: () {},
    );
  }

  return Align(
    alignment: AlignmentDirectional.topStart,
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              LinagoraSaveAllDriveButton(
                label: 'Save all to Drive',
                stopLabel: 'Stop saving',
                progress: savingAll ? '2/5' : null,
                onSave: () {},
                onStop: () {},
              ),
              chip(state),
              if (overflow > 0) LinagoraAttachmentMoreChip(label: '+$overflow more'),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              for (final state in LinagoraAttachmentDriveState.values)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(state.name),
                    const SizedBox(height: 4),
                    chip(state),
                  ],
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
