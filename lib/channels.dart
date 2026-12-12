class Channel {
  final String id;
  final String name;
  final String url;
  final bool tv;
  const Channel(this.id, this.name, this.url, {this.tv = false});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'url': url, 'tv': tv};

  static Channel? fromJson(dynamic j) {
    if (j is! Map) return null;
    final name = j['name'], url = j['url'];
    if (name is! String || url is! String || !url.startsWith('http')) return null;
    return Channel((j['id'] ?? name).toString(), name, url, tv: j['tv'] == true);
  }
}

const List<Channel> builtinChannels = [
  Channel('rakoty', 'راديو راكوتي',
      'https://sc-e1.streamcyclone.com/rakoty_live/rakoty/playlist.m3u8'),
  Channel('orsozoxi', 'راديو أرثوذكسي', 'https://radio.orsozoxi.net:5954/stream'),
  Channel('radio514', 'أنتم نور العالم', 'http://stream.radiojar.com/ps7z45v12k8uv'),
  Channel('copt4g_church', 'إذاعة الكنيسة', 'http://66.70.249.70:5736/;stream.mp3'),
  Channel('copt4g_sermons', 'إذاعة العظات', 'http://66.70.249.70:5832/;stream.mp3'),
  Channel('copt4g_khalwa', 'إذاعة وقت الخلوة', 'http://66.70.249.70:5784/;stream.mp3'),
  Channel('akbat', 'أقباط العالم', 'http://66.70.249.70:5828/stream'),
  Channel('orthodoxiya', 'راديو الأرثوذكسية', 'http://s5.viastreaming.net:7040/'),
  Channel('grace', 'صوت النعمة', 'https://securestreams5.reliastream.com:1820/;'),
  Channel('haya', 'قناة الحياة', 'http://s9.voscast.com:7042/;'),
  Channel('ctv', 'قناة CTV', 'https://ctv.icopts.app/CTV/tracks-v1/index.fmp4.m3u8', tv: true),
  Channel('aghapy', 'قناة أغابي',
      'https://5b622f07944df.streamlock.net/aghapy.tv/aghapy.smil/playlist.m3u8', tv: true),
  Channel('koogi', 'قناة كوجي',
      'https://5d658d7e9f562.streamlock.net/koogi.tv/koogi.smil/playlist.m3u8', tv: true),
  Channel('sat7ar', 'سات 7 عربي',
      'https://svs.itworkscdn.net/sat7arabiclive/sat7arabic.smil/playlist_dvr.m3u8', tv: true),
  Channel('sat7kids', 'سات 7 كيدز',
      'https://svs.itworkscdn.net/sat7kidslive/sat7kids.smil/playlist_dvr.m3u8', tv: true),
  Channel('horreya', 'قناة الحرية',
      'http://media.smc-host.com:1935/alhorreya.tv/alhorreya.smil/playlist.m3u8', tv: true),
];
