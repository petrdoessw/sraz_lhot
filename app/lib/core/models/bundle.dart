import '../config.dart';
import 'event_time.dart';

/// Celý obsah appky kromě aktualit – přesně to, co vrací `GET /api/v1/bundle`.
/// Tvar drží backend (`Api/Dtos.cs`); neznámá pole se ignorují, aby starší
/// appka přežila přidání nových.
class Bundle {
  const Bundle({
    required this.version,
    required this.publishedAt,
    required this.minAppVersion,
    required this.event,
    required this.program,
    required this.artists,
    required this.infoPages,
  });

  final int version;
  final EventTime publishedAt;
  final String minAppVersion;
  final EventInfo event;
  final List<ProgramItem> program;
  final List<Artist> artists;
  final List<InfoPage> infoPages;

  factory Bundle.fromJson(Map<String, dynamic> json) {
    final program = (json['program'] as List<dynamic>? ?? const [])
        .map((e) => ProgramItem.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return Bundle(
      version: json['version'] as int,
      publishedAt: EventTime.parse(json['publishedAt'] as String),
      minAppVersion: json['minAppVersion'] as String? ?? '0.0.0',
      event: EventInfo.fromJson(json['event'] as Map<String, dynamic>),
      program: program,
      artists: (json['artists'] as List<dynamic>? ?? const [])
          .map((e) => Artist.fromJson(e as Map<String, dynamic>))
          .toList(),
      infoPages: (json['infoPages'] as List<dynamic>? ?? const [])
          .map((e) => InfoPage.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Artist? artistById(int? id) {
    if (id == null) return null;
    for (final a in artists) {
      if (a.id == id) return a;
    }
    return null;
  }

  ProgramItem? programItemById(int id) {
    for (final p in program) {
      if (p.id == id) return p;
    }
    return null;
  }

  InfoPage? infoPageById(int id) {
    for (final p in infoPages) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Dny akce, na které připadá aspoň jedna položka programu (seřazené).
  List<DateTime> get programDays {
    final days = <DateTime>{for (final p in program) p.startsAt.day};
    return days.toList()..sort();
  }

  List<ProgramItem> programOn(DateTime day) =>
      program.where((p) => p.startsAt.day == day).toList();

  List<ProgramItem> programOf(Artist artist) =>
      program.where((p) => p.artistId == artist.id).toList();
}

class EventInfo {
  const EventInfo({
    required this.name,
    required this.start,
    required this.end,
    required this.mapImageUrl,
    required this.contactEmail,
  });

  final String name;
  final DateTime start;
  final DateTime end;
  final String? mapImageUrl;
  final String contactEmail;

  factory EventInfo.fromJson(Map<String, dynamic> json) => EventInfo(
        name: json['name'] as String,
        start: DateTime.parse(json['start'] as String),
        end: DateTime.parse(json['end'] as String),
        mapImageUrl: AppConfig.mediaUrl(json['mapImageUrl'] as String?),
        contactEmail: json['contactEmail'] as String? ?? '',
      );

  /// Akce skončila = je po půlnoci dne následujícího po posledním dni.
  bool isOver(DateTime now) => now.isAfter(end.add(const Duration(days: 1)));
}

class ProgramItem {
  const ProgramItem({
    required this.id,
    required this.title,
    required this.startsAt,
    required this.place,
    required this.artistId,
    required this.description,
  });

  final int id;
  final String title;
  final EventTime startsAt;
  final String place;
  final int? artistId;
  final String description;

  factory ProgramItem.fromJson(Map<String, dynamic> json) => ProgramItem(
        id: json['id'] as int,
        title: json['title'] as String,
        startsAt: EventTime.parse(json['startsAt'] as String),
        place: json['place'] as String? ?? '',
        artistId: json['artistId'] as int?,
        description: json['description'] as String? ?? '',
      );
}

class Artist {
  const Artist({
    required this.id,
    required this.name,
    required this.description,
    required this.photoUrl,
    required this.links,
  });

  final int id;
  final String name;
  final String description;
  final String? photoUrl;
  final List<ArtistLink> links;

  factory Artist.fromJson(Map<String, dynamic> json) => Artist(
        id: json['id'] as int,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        photoUrl: AppConfig.mediaUrl(json['photoUrl'] as String?),
        links: (json['links'] as List<dynamic>? ?? const [])
            .map((e) => ArtistLink.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class ArtistLink {
  const ArtistLink({required this.type, required this.url});

  /// spotify | bandzone | youtube | instagram | facebook | web
  final String type;
  final String url;

  factory ArtistLink.fromJson(Map<String, dynamic> json) => ArtistLink(
        type: json['type'] as String? ?? 'web',
        url: json['url'] as String,
      );

  String get label => switch (type) {
        'spotify' => 'Spotify',
        'bandzone' => 'Bandzone',
        'youtube' => 'YouTube',
        'instagram' => 'Instagram',
        'facebook' => 'Facebook',
        _ => 'Web',
      };
}

class InfoPage {
  const InfoPage({required this.id, required this.title, required this.body});

  final int id;
  final String title;

  /// Markdown.
  final String body;

  factory InfoPage.fromJson(Map<String, dynamic> json) => InfoPage(
        id: json['id'] as int,
        title: json['title'] as String,
        body: json['body'] as String? ?? '',
      );
}
