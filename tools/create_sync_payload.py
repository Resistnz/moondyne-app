import json

with open('bandhq_extracted_data.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

# From generate_seed_data.py logic:
songs = []
times_played = {}
for ss in data['SetlistSong']:
    sid = ss['songId']
    times_played[sid] = times_played.get(sid, 0) + 1

for s in data['Song']:
    sid = s['id']
    is_cover = bool(s.get('isCover', 1))
    artist = s.get('originalArtist') or ('Moondyne' if not is_cover else 'Cover')
    songs.append({
        'id': sid,
        'title': s['title'].strip(),
        'artist': artist.strip(),
        'isCover': is_cover,
        'notes': s.get('notes'),
        'timesPlayed': times_played.get(sid, 0),
    })

gigs = []
for sl in data['Setlist']:
    gigs.append({
        'id': sl['id'],
        'title': sl['venue'].strip(),
        'venueName': sl['venue'].strip(),
        'gigDate': sl['date'],
        'status': 'completed',
        'notes': sl.get('notes'),
    })

from datetime import datetime
finances = []
for t in data['Transaction']:
    ts = t['date']
    dt = datetime.fromtimestamp(ts / 1000.0 if ts > 1000000000000 else ts)
    finances.append({
        'id': t['id'],
        'title': (t.get('description') or t['category']).strip(),
        'type': t['type'].lower(),
        'amount': float(t['amount']),
        'date': dt.isoformat(),
        'category': t['category'],
        'invoiceUrl': t.get('attachmentLink'),
        'invoiceStatus': 'paid' if t['type'].lower() == 'income' else None,
    })

tasks = []
for r in data['RoadmapItem']:
    tasks.append({
        'id': r['id'],
        'title': r['title'].strip(),
        'status': r['status'].lower(),
        'priority': 'high' if 'demo' in r['title'].lower() else 'medium',
        'assignedTo': 'Toby' if 'demo' in r['title'].lower() or 'bank' in r['title'].lower() else 'Band',
    })

payload = {
    'songs': songs,
    'gigs': gigs,
    'finances': finances,
    'tasks': tasks,
}

with open('sync_payload.json', 'w', encoding='utf-8') as f:
    json.dump(payload, f, indent=2)

print('Wrote sync_payload.json with:')
print(f"- {len(songs)} songs")
print(f"- {len(gigs)} gigs")
print(f"- {len(finances)} finances")
print(f"- {len(tasks)} tasks")
