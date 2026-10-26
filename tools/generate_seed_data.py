import json
import os

with open('bandhq_extracted_data.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

songs = data['Song']
setlists = data['Setlist']
setlist_songs = data['SetlistSong']
transactions = data['Transaction']
roadmap = data['RoadmapItem']

# Calculate times played for each song
times_played = {}
for ss in setlist_songs:
    sid = ss['songId']
    times_played[sid] = times_played.get(sid, 0) + 1

# Map songs
mapped_songs = []
song_id_map = {}
for s in songs:
    sid = s['id']
    title = s['title'].strip()
    is_cover = bool(s.get('isCover', 1))
    artist = s.get('originalArtist') or ('Moondyne' if not is_cover else 'Cover')
    artist = artist.strip()
    notes = s.get('notes')
    release_year = s.get('releaseYear')
    played = times_played.get(sid, 0)

    mapped_songs.append({
        'id': sid,
        'title': title,
        'artist': artist,
        'isCover': is_cover,
        'notes': notes,
        'timesPlayed': played,
    })
    song_id_map[sid] = title

# Map setlists to Gigs
mapped_gigs = []
for sl in setlists:
    gid = sl['id']
    venue = sl['venue'].strip()
    date_str = sl['date']
    notes_list = []
    if sl.get('notes'): notes_list.append(sl['notes'].strip())
    if sl.get('goodNotes'): notes_list.append(f"Good: {sl['goodNotes'].strip()}")
    if sl.get('badNotes'): notes_list.append(f"Notes: {sl['badNotes'].strip()}")
    if sl.get('interestingNotes'): notes_list.append(f"Interesting: {sl['interestingNotes'].strip()}")
    full_notes = " | ".join(notes_list) if notes_list else None

    # Derive title
    title = f"{venue}"
    if sl.get('notes'):
        title = f"{venue} ({sl['notes'].strip()})"

    mapped_gigs.append({
        'id': gid,
        'title': title,
        'venueName': venue,
        'gigDate': date_str,
        'status': 'completed',
        'notes': full_notes,
    })

# Map setlist songs
mapped_setlist_songs = []
for ss in setlist_songs:
    ssid = ss['id']
    gid = ss['setlistId']
    sid = ss['songId']
    pos = ss['position']
    title = song_id_map.get(sid, 'Unknown Song')
    notes_parts = []
    if ss.get('isOpener'): notes_parts.append('Opener')
    if ss.get('isCloser'): notes_parts.append('Closer')
    if ss.get('rating'): notes_parts.append(f"Rating: {ss['rating']}/5")
    if ss.get('feedback'): notes_parts.append(f"Feedback: {ss['feedback'].strip()}")
    notes = " | ".join(notes_parts) if notes_parts else None

    mapped_setlist_songs.append({
        'id': ssid,
        'gigId': gid,
        'songId': sid,
        'songTitle': title,
        'orderIndex': pos,
        'notes': notes,
    })

# Map transactions
from datetime import datetime
mapped_finances = []
for t in transactions:
    tid = t['id']
    ts = t['date']
    # Check if ts is in ms or seconds
    if ts > 1000000000000:
        dt = datetime.fromtimestamp(ts / 1000.0)
    else:
        dt = datetime.fromtimestamp(ts)
    dt_iso = dt.isoformat()

    amount = float(t['amount'])
    ttype = t['type'].lower()
    category = t['category']
    description = (t.get('description') or category).strip()
    attachment = t.get('attachmentLink')

    mapped_finances.append({
        'id': tid,
        'title': description,
        'type': ttype,
        'amount': amount,
        'date': dt_iso,
        'category': category,
        'invoiceUrl': attachment,
        'invoiceStatus': 'paid' if ttype == 'income' else None,
    })

# Map roadmap items
mapped_tasks = []
for r in roadmap:
    rid = r['id']
    title = r['title'].strip()
    status = r['status'].lower()
    if status == 'in_progress':
        status = 'in_progress'
    elif status == 'done':
        status = 'done'
    else:
        status = 'todo'

    mapped_tasks.append({
        'id': rid,
        'title': title,
        'status': status,
        'priority': 'high' if 'demo' in title.lower() or 'originals' in title.lower() else 'medium',
        'assignedTo': 'Toby' if 'demo' in title.lower() or 'bank' in title.lower() else 'Band',
    })

print(f"Generated:")
print(f"- {len(mapped_songs)} songs")
print(f"- {len(mapped_gigs)} gigs")
print(f"- {len(mapped_setlist_songs)} setlist songs")
print(f"- {len(mapped_finances)} finances")
print(f"- {len(mapped_tasks)} tasks")

# Generate Dart file
dart_code = f"""// AUTO-GENERATED FROM BANDHQ (http://152.67.103.169:3000/) DATABASE
// Real Moondyne Repertoire, Past Gigs, Setlists, Finances, and Roadmap Items

class InitialMoondyneData {{
  static const List<Map<String, dynamic>> songs = {json.dumps(mapped_songs, indent=4)};

  static const List<Map<String, dynamic>> gigs = {json.dumps(mapped_gigs, indent=4)};

  static const List<Map<String, dynamic>> setlistSongs = {json.dumps(mapped_setlist_songs, indent=4)};

  static const List<Map<String, dynamic>> finances = {json.dumps(mapped_finances, indent=4)};

  static const List<Map<String, dynamic>> tasks = {json.dumps(mapped_tasks, indent=4)};
}}
"""

os.makedirs('lib/core/database', exist_ok=True)
with open('lib/core/database/initial_moondyne_data.dart', 'w', encoding='utf-8') as f:
    f.write(dart_code)

print("Wrote lib/core/database/initial_moondyne_data.dart successfully!")
