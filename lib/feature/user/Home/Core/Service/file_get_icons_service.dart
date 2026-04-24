import 'package:flutter/material.dart';

enum FileType {
  pdf,
  image,
  audio,
  video,
  archive,
  document,
  documentTxt,
  xml,
  url,
  unknown,
}

FileType getFileType(String path) {
  final ext = path.toLowerCase().split('.').last;

  switch (ext) {
    case 'pdf':
      return FileType.pdf;

    case 'png':
    case 'jpg':
    case 'jpeg':
      return FileType.image;

    case 'mp3':
      return FileType.audio;

    case 'mp4':
      return FileType.video;

    case 'zip':
    case 'rar':
    case '7z':
      return FileType.archive;

    case 'doc':
    case 'docx':
      return FileType.document;

    case 'txt':
      return FileType.documentTxt;

    case 'xml':
    case 'c':
    case 'c++':
    case 'java':
    case 'dart':
    case 'js':
    case 'bat':
      return FileType.xml;

    case 'url':
      return FileType.url;

    default:
      return FileType.unknown;
  }
}

IconData getFileIcon(FileType type) {
  switch (type) {
    case FileType.pdf:
      return Icons.picture_as_pdf;

    case FileType.image:
      return Icons.image;

    case FileType.audio:
      return Icons.audiotrack;

    case FileType.video:
      return Icons.movie;

    case FileType.archive:
      return Icons.archive;

    case FileType.document:
      return Icons.description;

    case FileType.documentTxt:
      return Icons.edit;

    case FileType.xml:
      return Icons.code;

    case FileType.url:
      return Icons.link;

    default:
      return Icons.insert_drive_file;
  }
}

Color getFileColor(FileType type) {
  switch (type) {
    case FileType.pdf:
      return Colors.red;
    case FileType.image:
      return Colors.blue;
    case FileType.audio:
      return Colors.orange;
    case FileType.documentTxt:
      return Colors.yellow;
    case FileType.video:
      return Colors.purple;
    case FileType.archive:
      return Colors.brown;
    case FileType.document:
      return Colors.indigo;
    case FileType.xml:
      return Colors.teal;
    case FileType.url:
      return Colors.green;
    default:
      return Colors.grey;
  }
}
