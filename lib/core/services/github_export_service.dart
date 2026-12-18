import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:tdp_racing_next/domain/race_models.dart';

class GitHubExportService {
  Future<String> buildIndex(AppSnapshot snapshot) async {
    final kgv = await rootBundle.load('assets/tracks/kgv_113.png');
    final dream = await rootBundle.load('assets/tracks/dreamcar.png');
    final photoPayload = <String, String>{};
    final httpClient = HttpClient()
      ..connectionTimeout = const Duration(seconds: 5);
    try {
      for (final driver in snapshot.drivers) {
        final path = driver.photoPath;
        if (path != null && path.isNotEmpty) {
          final file = File(path);
          if (await file.exists()) {
            final bytes = await file.readAsBytes();
            if (bytes.length <= 12 * 1024 * 1024) {
              photoPayload[driver.name] =
                  'data:image/${_imageMime(path)};base64,${base64Encode(bytes)}';
              continue;
            }
          }
        }
        final photoUrl = driver.photoUrl;
        if (photoUrl != null && photoUrl.isNotEmpty) {
          photoPayload[driver.name] =
              await _downloadRemotePhoto(httpClient, photoUrl) ?? photoUrl;
        }
      }
    } finally {
      httpClient.close(force: true);
    }

    final payload = <String, dynamic>{
      'drivers': snapshot.drivers
          .map(
            (driver) => <String, dynamic>{
              'id': driver.id,
              'name': driver.name,
              'photo': photoPayload[driver.name],
            },
          )
          .toList(),
      'races': snapshot.races
          .map(
            (race) => <String, dynamic>{
              'id': race.id,
              'name': race.name,
              'venue': race.venue,
              'raceDate': race.raceDate,
              'trackCode': race.trackCode,
              'trackLengthMeters': race.trackLengthMeters,
            },
          )
          .toList(),
      'results': snapshot.results
          .map(
            (result) => <String, dynamic>{
              'raceId': result.raceId,
              'driverId': result.driverId,
              'position': result.position,
              'points': result.points,
              'bestLap': result.bestLap,
              'bestLapMs': result.bestLapMs,
            },
          )
          .toList(),
      'tracks': <String, String>{
        'kgv_113':
            'data:image/png;base64,${base64Encode(kgv.buffer.asUint8List())}',
        'dreamcar':
            'data:image/png;base64,${base64Encode(dream.buffer.asUint8List())}',
      },
    };
    final json = jsonEncode(payload).replaceAll('<', r'\u003c');

    return '''<!doctype html>
<html lang="pt-BR"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>TDP Racing • Campeonato</title>
<style>
:root{color-scheme:dark;--bg:#0b1014;--panel:#121c22;--line:#24343c;--ink:#eef5f4;--muted:#8da3a7;--teal:#4bd7bd;--lime:#b7e85b;--blue:#6bb8d9}
*{box-sizing:border-box}body{margin:0;background:radial-gradient(circle at 82% 0%,#16313a 0,transparent 38%),var(--bg);color:var(--ink);font:15px/1.5 Inter,Segoe UI,Arial,sans-serif}
header{height:76px;border-bottom:1px solid var(--line);display:flex;align-items:center;justify-content:space-between;padding:0 4vw;position:sticky;top:0;background:#0b1014ee;backdrop-filter:blur(14px);z-index:2}
.brand{font-size:20px;letter-spacing:.13em;font-weight:900}.brand span{color:var(--teal)}.sub{font-size:10px;color:var(--muted);letter-spacing:.2em;margin-top:1px}
main{max-width:1580px;margin:32px auto;padding:0 28px}.eyebrow{color:var(--teal);font-size:11px;letter-spacing:.2em;font-weight:800}h1{font-size:32px;margin:4px 0 6px}p{color:var(--muted);margin:0}
.grid{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:14px;margin:22px 0}.card{background:linear-gradient(145deg,#142128,#10181d);border:1px solid var(--line);border-radius:18px;padding:20px;box-shadow:0 14px 42px #0003}.label{color:var(--muted);font-size:11px;letter-spacing:.12em}.value{font-size:30px;font-weight:900;margin-top:8px}.accent{color:var(--teal)}.cols{display:grid;grid-template-columns:1.1fr .9fr;gap:16px;margin-top:16px}.podium{display:flex;align-items:end;justify-content:center;gap:12px;min-height:245px;padding:25px 15px 0}.step{flex:1;text-align:center;border-radius:14px 14px 0 0;padding:16px 6px 20px;border:1px solid #ffffff1a;background:#19262b}.step.first{height:190px;background:linear-gradient(180deg,#6f5b28,#3b321f);border-color:#d4ad54}.step.second{height:145px}.step.third{height:112px;background:linear-gradient(180deg,#52382d,#29201d)}.step b{display:block;font-size:13px}.step strong{font-size:23px;display:block;margin-top:7px}.step small{color:var(--muted)}.map{width:100%;height:260px;object-fit:contain;background:#070a0e;border-radius:12px;border:1px solid var(--line);margin-top:10px}
.toolbar{display:flex;gap:10px;align-items:center;flex-wrap:wrap;margin:12px 0 18px}select{background:#111e24;color:var(--ink);padding:11px 14px;border:1px solid var(--line);border-radius:10px}table{width:100%;border-collapse:collapse;margin-top:12px}th,td{text-align:left;padding:12px;border-bottom:1px solid var(--line)}th{color:var(--muted);font-size:11px;text-transform:uppercase;letter-spacing:.1em}tr:first-child td{color:var(--lime)}.driver{display:flex;gap:10px;align-items:center}.driver img{width:34px;height:34px;border-radius:50%;object-fit:cover;background:#20343b}.foot{margin:30px 0;color:var(--muted);font-size:11px;text-align:center}
@media(max-width:900px){.grid{grid-template-columns:repeat(2,1fr)}.cols{grid-template-columns:1fr}main{padding:0 16px}.value{font-size:24px}}@media(max-width:560px){.grid{grid-template-columns:1fr 1fr}.card{padding:14px}h1{font-size:25px}}
</style></head><body>
<header><div><div class="brand">TDP <span>RACING</span></div><div class="sub">CHAMPIONSHIP PERFORMANCE</div></div><div class="sub">SITE ESTÁTICO • ATUALIZADO NA EXPORTAÇÃO</div></header>
<main><div class="eyebrow">CAMPEONATO • 2025 / 2026</div><h1>Painel do campeonato</h1><p>Resultados, evolução de pontos e desempenho dos pilotos.</p>
<section class="grid" id="metrics"></section><div class="cols"><section class="card"><div class="label">TOP 3 DO CAMPEONATO</div><div class="podium" id="podium"></div></section><section class="card"><div class="label">MAPA DA ETAPA</div><div class="toolbar"><select id="race"></select></div><img class="map" id="track" alt="Mapa da pista"></section></div>
<section class="card" style="margin-top:16px"><div class="label">CLASSIFICAÇÃO GERAL</div><table><thead><tr><th>#</th><th>Piloto</th><th>Pontos</th><th>Vitórias</th><th>Pódios</th><th>Melhor volta</th></tr></thead><tbody id="standings"></tbody></table></section>
<section class="card" style="margin-top:16px"><div class="label">RESULTADOS DA ETAPA SELECIONADA</div><table><thead><tr><th>Pos.</th><th>Piloto</th><th>Pontos</th><th>Melhor volta</th></tr></thead><tbody id="raceResults"></tbody></table></section><div class="foot">TDP RACING • Exportação independente para GitHub Pages</div></main>
<script id="tdp-data" type="application/json">$json</script><script>
const D=JSON.parse(document.getElementById('tdp-data').textContent),byId=id=>document.getElementById(id);const lap=x=>x||'—';
const esc=v=>String(v??'').replace(/[&<>\"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','\"':'&quot;',"'":'&#39;'}[c]));
const safeImage=v=>{const s=String(v??'');return /^(https?:\/\/|data:image\/)/i.test(s)?esc(s):''};
const bestLapWinnerByRace={};D.races.forEach(r=>{const laps=D.results.filter(x=>x.raceId===r.id&&x.bestLapMs!==null).slice().sort((a,b)=>a.bestLapMs-b.bestLapMs);if(laps.length)bestLapWinnerByRace[r.id]=laps[0].driverId;});
const rowTotalPoints=x=>Number(x.points||0)+(bestLapWinnerByRace[x.raceId]===x.driverId?1:0);
const ranking=D.drivers.map(d=>{const rows=D.results.filter(x=>x.driverId===d.id);const laps=rows.filter(x=>x.bestLapMs>0).sort((a,b)=>a.bestLapMs-b.bestLapMs);return{...d,points:rows.reduce((s,x)=>s+rowTotalPoints(x),0),wins:rows.filter(x=>x.position===1).length,podiums:rows.filter(x=>x.position<=3).length,starts:rows.length,best:laps[0]?.bestLap||'—'};}).filter(x=>x.starts>0).sort((a,b)=>b.points-a.points||a.name.localeCompare(b.name));
byId('metrics').innerHTML=[['ETAPAS',D.races.length],['PILOTOS',ranking.length],['RESULTADOS',D.results.length],['LÍDER',ranking[0]?.name||'—']].map(([a,b])=>`<div class="card"><div class="label">\${a}</div><div class="value">\${b}</div></div>`).join('');
byId('podium').innerHTML=[ranking[1],ranking[0],ranking[2]].filter(Boolean).map((d,i)=>`<div class="step \${i===1?'first':i===0?'second':'third'}"><b>\${i===1?'1º':i===0?'2º':'3º'}</b><strong>\${esc(d.name)}</strong><small>\${d.points} pts</small></div>`).join('');
byId('standings').innerHTML=ranking.map((d,i)=>`<tr><td>\${i+1}</td><td><div class="driver">\${d.photo?`<img src="\${safeImage(d.photo)}" alt="">`:''}<b>\${esc(d.name)}</b></div></td><td>\${d.points}</td><td>\${d.wins}</td><td>\${d.podiums}</td><td>\${esc(d.best)}</td></tr>`).join('');
D.races.forEach(r=>{const o=document.createElement('option');o.value=r.id;o.textContent=r.name;byId('race').append(o)});byId('race').addEventListener('change',renderRace);function renderRace(){const race=D.races.find(r=>String(r.id)===byId('race').value);if(!race)return;byId('track').src=D.tracks[race.trackCode]||D.tracks.kgv_113;const rows=D.results.filter(x=>x.raceId===race.id).sort((a,b)=>a.position-b.position);byId('raceResults').innerHTML=rows.map(x=>{const d=D.drivers.find(y=>y.id===x.driverId);return `<tr><td>\${x.position}</td><td>\${esc(d?.name||'—')}</td><td>\${rowTotalPoints(x)}</td><td>\${esc(lap(x.bestLap))}</td></tr>`}).join('')}
if(D.races.length){byId('race').value=D.races[D.races.length-1].id;renderRace();}
</script></body></html>''';
  }


  /// Creates a ready-to-upload GitHub bundle: JSON at data/races.json and
  /// images under images/. The mobile app reads this JSON directly from Raw.
  Future<void> saveDataPackage(AppSnapshot snapshot) async {
    final archive = Archive();
    final driverPayload = <Map<String, dynamic>>[];

    for (final driver in snapshot.drivers) {
      String? photo = driver.photoUrl;
      final localPath = driver.photoPath;
      if (localPath != null && localPath.isNotEmpty) {
        final file = File(localPath);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          if (bytes.length <= 12 * 1024 * 1024) {
            final extension = p.extension(localPath).toLowerCase();
            final safeName = _safeFileName(driver.name);
            final archivePath = 'images/drivers/${driver.id}-$safeName$extension';
            archive.addFile(ArchiveFile(archivePath, bytes.length, bytes));
            photo = archivePath;
          }
        }
      }
      driverPayload.add(<String, dynamic>{
        'id': driver.id,
        'name': driver.name,
        'photo': photo,
      });
    }

    const trackAssets = <String, String>{
      'dreamcar': 'assets/tracks/dreamcar.png',
      'kgv_111': 'assets/tracks/kgv_111.png',
      'kgv_113': 'assets/tracks/kgv_113.png',
      'kgv_115': 'assets/tracks/kgv_115.png',
      'kgv_145': 'assets/tracks/kgv_145.png',
    };
    final trackPayload = <String, String>{};
    for (final entry in trackAssets.entries) {
      final data = await rootBundle.load(entry.value);
      final bytes = data.buffer.asUint8List();
      final archivePath = 'images/tracks/${entry.key}.png';
      archive.addFile(ArchiveFile(archivePath, bytes.length, bytes));
      trackPayload[entry.key] = archivePath;
    }

    final payload = <String, dynamic>{
      'schemaVersion': 1,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
      'championship': <String, dynamic>{
        'name': 'TDP Racing',
        'season': '2025 / 2026',
        'totalRaces': 10,
      },
      'drivers': driverPayload,
      'races': snapshot.races
          .map(
            (race) => <String, dynamic>{
              'id': race.id,
              'name': race.name,
              'venue': race.venue,
              'raceDate': race.raceDate,
              'trackCode': race.trackCode,
              'trackLengthMeters': race.trackLengthMeters,
              'configurationNote': race.configurationNote,
            },
          )
          .toList(),
      'results': snapshot.results
          .map(
            (result) => <String, dynamic>{
              'id': result.id,
              'raceId': result.raceId,
              'driverId': result.driverId,
              'position': result.position,
              'points': result.points,
              'bestLap': result.bestLap,
              'bestLapMs': result.bestLapMs,
            },
          )
          .toList(),
      'tracks': trackPayload,
    };
    final jsonBytes = utf8.encode(
      '${const JsonEncoder.withIndent('  ').convert(payload)}\n',
    );
    archive.addFile(ArchiveFile('data/races.json', jsonBytes.length, jsonBytes));

    const guide = '''TDP RACING — PACOTE PARA GITHUB

1. Extraia todas as pastas deste ZIP.
2. Envie as pastas data/ e images/ para a raiz de um repositório GitHub PUBLICO.
3. Mantenha a estrutura de pastas. O arquivo JSON espera encontrar as imagens em ../images.
4. No GitHub, abra data/races.json e clique em Raw.
5. Copie o endereço Raw e cole no aplicativo TDP Racing Mobile em Mais > Conexão com GitHub.

Exemplo de endereço Raw:
https://raw.githubusercontent.com/USUARIO/REPOSITORIO/main/data/races.json

Depois de uma nova corrida, gere um novo ZIP no aplicativo desktop e substitua as pastas data/ e images/ no GitHub. O APK não precisa ser atualizado.
''';
    final guideBytes = utf8.encode(guide);
    archive.addFile(
      ArchiveFile('LEIA-ME-GITHUB.txt', guideBytes.length, guideBytes),
    );

    final encoded = ZipEncoder().encode(archive);
    if (encoded.isEmpty) {
      throw StateError('Não foi possível gerar o pacote de dados do GitHub.');
    }
    final saved = await FilePicker.saveFile(
      dialogTitle: 'Salvar pacote de dados e imagens para GitHub',
      fileName: 'TDP-Racing-GitHub-Data.zip',
      bytes: Uint8List.fromList(encoded),
    );
    if (saved == null) throw StateError('Exportação cancelada.');
  }

  String _safeFileName(String value) {
    final normalized = value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return normalized.isEmpty ? 'piloto' : normalized;
  }

  Future<void> saveIndex(AppSnapshot snapshot) async {
    final html = await buildIndex(snapshot);
    final destination = await FilePicker.saveFile(
      dialogTitle: 'Salvar index.html para GitHub Pages',
      fileName: 'index.html',
      bytes: Uint8List.fromList(utf8.encode(html)),
    );
    if (destination == null) throw StateError('Exportação cancelada.');
  }

  Future<String?> _downloadRemotePhoto(HttpClient client, String source) async {
    final uri = Uri.tryParse(source);
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      return null;
    }
    try {
      final request = await client
          .getUrl(uri)
          .timeout(const Duration(seconds: 8));
      request.headers.set(HttpHeaders.acceptHeader, 'image/*');
      final response = await request.close().timeout(
        const Duration(seconds: 8),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) return null;
      if (response.contentLength > 12 * 1024 * 1024) return null;
      final bytes = await response
          .fold<List<int>>(<int>[], (buffer, chunk) => buffer..addAll(chunk))
          .timeout(const Duration(seconds: 12));
      if (bytes.isEmpty || bytes.length > 12 * 1024 * 1024) return null;
      final mime =
          response.headers.contentType?.mimeType ?? _imageMime(uri.path);
      if (!mime.startsWith('image/')) return null;
      return 'data:$mime;base64,${base64Encode(bytes)}';
    } catch (_) {
      return null;
    }
  }

  String _imageMime(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'png';
    if (lower.endsWith('.webp')) return 'webp';
    return 'jpeg';
  }
}
