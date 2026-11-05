"""Explicit composite: calendar variant plus separately measured raw club context."""
import json,struct
from run import ROOT,digest


def main():
    source='loop-restart-live-20261028c-calendar-later-20261029'
    label=source+'-club-later';prefix=ROOT/'build'/source;target=ROOT/'build'/label
    path=ROOT/'research/experiments/restart-club-live-20261029-raw.json';later=json.loads(path.read_text())
    assert later['stable_reread'] and later['random_unchanged'] and all(later['source_club_prefixes_identical'].values())
    before=json.loads(prefix.with_suffix('.input.json').read_text());existing=before['records']+before['readonly_records']
    for row in later['records']:
        for old in existing:
            start=max(row['address'],old['address']);end=min(row['address']+row['size'],old['address']+old['size'])
            if start<end:
                a=bytes.fromhex(row['hex'])[start-row['address']:end-row['address']]
                b=bytes.fromhex(old['hex'])[start-old['address']:end-old['address']]
                assert a==b,('Differing overlapping raw context',row['label'],old['label'])
    for row in later['records']:
        if row['label'] in ['restart-world-root','restart-league-root','restart-club-limits','restart-finance-root']:row=dict(row,module=True)
        before['readonly_records'].append(row)
    before['provenance']=dict(kind='controlled composite: earlier held root plus later calendar and club reads',parent_source=source,parent_input_sha256=digest(prefix.with_suffix('.input.json')),club_read=str(path.relative_to(ROOT)),club_read_sha256=digest(path),parent_provenance=before['provenance'],limitation='Later reads are not simultaneous with the held root. No new live or G2/G3 acceptance.')
    def write(suffix,data):
        p=target.with_suffix('.'+suffix);assert not p.is_symlink() and (not p.exists() or p.read_bytes()==data),('Preserve differing local variant',p);p.write_bytes(data)
    write('input.json',(json.dumps(before,separators=(',',':'))+'\n').encode())
    for suffix in ['output.json','jsonl','choice.json','table.bin']:write(suffix,prefix.with_suffix('.'+suffix).read_bytes())
    identity=json.loads(prefix.with_suffix('.identity.json').read_text());identity['composite_source']=before['provenance']
    write('identity.json',(json.dumps(identity,indent=2)+'\n').encode())
    write('cleanup.json',(json.dumps(dict(restored=[],controlled_composite=True,source_cleanup_sha256=digest(prefix.with_suffix('.cleanup.json'))),indent=2)+'\n').encode())
    write('capture.json',path.read_bytes());print(label)

if __name__=='__main__':main()
