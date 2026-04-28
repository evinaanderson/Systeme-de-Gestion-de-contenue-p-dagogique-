// import 'dart:io';

import 'package:open_filex/open_filex.dart';
import 'package:sgcp/feature/user/Etudiant/Home/Cours/Domain/Entite/cours_entiter.dart';
import 'package:sgcp/feature/user/Etudiant/Home/Examens/Domainr/Entite/examens_Entiter.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Domain/Entite/file_entiter.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Domain/repositories/file_repositories.dart';
import 'package:sgcp/feature/user/Etudiant/Home/groupe/Domain/Entite/groupes_entiter.dart';

class FileGetAllImpl implements FileGetAllForAttributsRepositories {
  @override
  Future<List<FileEntite>> getFileforAttributs(dynamic attrinuts) async {
    return [
      FileEntite(path: "fghjkl/fghjk/fgh", id: 1),
      FileEntite(path: "path", id: 2),
    ];
  }
}

class FileGetAllLikeImple implements FileLikeRepositories {
  @override
  Future<List<FileEntite>> getAllFileForLike() async {
    return [
      FileEntite(
        titre: "Document 1",
        path: "docs/doc1.pdf",
        isLike: true,
        id: 1,
      ),
      FileEntite(
        titre: "Document 2",
        path: "docs/doc2.docx",
        isLike: true,
        id: 2,
      ),
      FileEntite(
        titre: "Audio 1",
        path: "audio/song1.mp3",
        isLike: true,
        id: 3,
      ),
      FileEntite(
        titre: "Audio 2",
        path: "audio/song2.wav",
        isLike: true,
        id: 4,
      ),
      FileEntite(
        titre: "Video 1",
        path: "video/clip1.mp4",
        isLike: true,
        id: 5,
      ),
      FileEntite(
        titre: "Video 2",
        path: "video/clip2.mov",
        isLike: true,
        id: 6,
      ),
      FileEntite(
        titre: "Archive 1",
        path: "archives/archive1.zip",
        isLike: true,
        id: 7,
      ),
      FileEntite(
        titre: "Archive 2",
        path: "archives/archive2.rar",
        isLike: true,
        id: 8,
      ),
      FileEntite(
        titre: "Autre 1",
        path: "other/file1.txt",
        isLike: true,
        id: 9,
      ),
      FileEntite(
        titre: "Autre 2",
        path: "other/file2.json",
        isLike: true,
        id: 10,
      ),
    ];
  }
}

class FileUpdateImpl implements FileUpdateRepositories {
  @override
  Future<bool> update(FileEntite fe) async {
    return true;
  }
}

class FileAddImpl implements FileAddRepositories {
  @override
  Future<bool> addFile(List<String> fe) async {
    return true;
  }
}

class FileDeleteImpl implements FileDeleteRepositories {
  @override
  Future<bool> deleteFile(FileEntite fe) async {
    return true;
  }
}

class ExporrtFileImpl implements ExportFileRepositories {
  @override
  Future<bool> exportFile(FileEntite fe) async {
    return true;
  }
}

class OpenFileImpl implements OpenFileRepositories {
  @override
  void openFile(FileEntite fe) {
    OpenFilex.open(fe.getPath());
  }
}

class LikeDeLikeImpl implements LikeDeLikeRepositories {
  @override
  void popLike(FileEntite file) {
    return;
  }

  @override
  void pushListLike(FileEntite file) {
    return;
  }
}

class FileGetAllRecentImpl implements FileGetAllRecentRepositories {
  @override
  Future<List<FileEntite>> getAllRecent() async {
    return [
      FileEntite(
        titre: "Document 1",
        path: "docs/doc1.pdf",
        isLike: true,
        id: 1,
      ),
      FileEntite(titre: "Document 2", path: "docs/doc2.docx", id: 2),
      FileEntite(titre: "Audio 1", path: "audio/song1.mp3", id: 3),
      FileEntite(
        titre: "Audio 2",
        path: "audio/song2.wav",
        isLike: true,
        id: 4,
      ),
      FileEntite(
        titre: "Video 1",
        path: "video/clip1.mp4",
        isLike: true,
        id: 5,
      ),
      FileEntite(titre: "Video 2", path: "video/clip2.mov", id: 6),
      FileEntite(titre: "Archive 1", path: "archives/archive1.zip", id: 7),
      FileEntite(titre: "Archive 2", path: "archives/archive2.rar", id: 8),
      FileEntite(titre: "Autre 1", path: "other/file1.txt", id: 9),
      FileEntite(titre: "Autre 2", path: "other/file2.json", id: 10),
    ];
  }
}


class FileGetAllImplemete implements GetAllFile{
  @override
  Future<List<FileEntite>> getAllFileForSousGroupe(GroupesEntiter ge) async {
    return[

      FileEntite(
        titre: "Document 1",
        path: "docs/doc1.pdf",
        isLike: true,
        id: 1,
      ),
      FileEntite(titre: "Document 2", path: "docs/doc2.docx", id: 2),
      FileEntite(titre: "Audio 1", path: "audio/song1.mp3", id: 3),
      FileEntite(
        titre: "Audio 2",
        path: "audio/song2.wav",
        isLike: true,
        id: 4,
      ),
      FileEntite(
        titre: "Video 1",
        path: "video/clip1.mp4",
        isLike: true,
        id: 5,
      ),
      FileEntite(titre: "Video 2", path: "video/clip2.mov", id: 6),
      FileEntite(titre: "Archive 1", path: "archives/archive1.zip", id: 7),
      FileEntite(titre: "Archive 2", path: "archives/archive2.rar", id: 8),
      FileEntite(titre: "Autre 1", path: "other/file1.txt", id: 9),
      FileEntite(titre: "Autre 2", path: "other/file2.json", id: 10),
    ];
  }

  @override
  Future<List<FileEntite>> getAllFileForCours(Cours cour) async {
    return[

      FileEntite(
        titre: "Document 1",
        path: "docs/doc1.pdf",
        isLike: true,
        id: 1,
      ),
      FileEntite(titre: "Document 2", path: "docs/doc2.docx", id: 2),
      FileEntite(titre: "Audio 1", path: "audio/song1.mp3", id: 3),
      FileEntite(
        titre: "Audio 2",
        path: "audio/song2.wav",
        isLike: true,
        id: 4,
      ),
      FileEntite(
        titre: "Video 1",
        path: "video/clip1.mp4",
        isLike: true,
        id: 5,
      ),
      FileEntite(titre: "Video 2", path: "video/clip2.mov", id: 6),
      FileEntite(titre: "Archive 1", path: "archives/archive1.zip", id: 7),
      FileEntite(titre: "Archive 2", path: "archives/archive2.rar", id: 8),
      FileEntite(titre: "Autre 1", path: "other/file1.txt", id: 9),
      FileEntite(titre: "Autre 2", path: "other/file2.json", id: 10),
    ];
  }

  @override
  Future<List<FileEntite>> getAllFileForExamens(ExamensEntiter exam) async {
    return [

      FileEntite(
        titre: "Document 1",
        path: "docs/doc1.pdf",
        isLike: true,
        id: 1,
      ),
      FileEntite(titre: "Document 2", path: "docs/doc2.docx", id: 2),
      FileEntite(titre: "Audio 1", path: "audio/song1.mp3", id: 3),
      FileEntite(
        titre: "Audio 2",
        path: "audio/song2.wav",
        isLike: true,
        id: 4,
      ),
      FileEntite(
        titre: "Video 1",
        path: "video/clip1.mp4",
        isLike: true,
        id: 5,
      ),
      FileEntite(titre: "Video 2", path: "video/clip2.mov", id: 6),
      FileEntite(titre: "Archive 1", path: "archives/archive1.zip", id: 7),
      FileEntite(titre: "Archive 2", path: "archives/archive2.rar", id: 8),
      FileEntite(titre: "Autre 1", path: "other/file1.txt", id: 9),
      FileEntite(titre: "Autre 2", path: "other/file2.json", id: 10),
    ];
  }
}
