"""Explicitly add a later raw story-ID read to the earlier controlled composite."""
import json
from run import ROOT,digest


def main():
    source='loop-restart-live-20261028c-calendar-later-20261029-club-later';label=source+'-story-later'
    prefix=ROOT/'build'/source;target=ROOT/'build'/label
    path=ROOT/'research/experiments/restart-story-live-20261029-raw.json';later=json.loads(path.read_text())
    assert later['source_label']==source and later['source_input_sha256']==digest(prefix.with_suffix('.input.json'))
    assert later['stable_reread'] and later['source_controls_identical'] and later['random_unchanged']
    before=json.loads(prefix.with_suffix('.input.json').read_text());allrows=before['records']+before['readonly_records']
    assert all(any(old==row for old in allrows) for row in later['controls'])
    for row in later['records']:
        for old in allrows:
            start=max(row['address'],old['address']);end=min(row['address']+row['size'],old['address']+old['size'])
            if start<end:assert bytes.fromhex(row['hex'])[start-row['address']:end-row['address']]==bytes.fromhex(old['hex'])[start-old['address']:end-old['address']]
        before['readonly_records'].append(dict(row,module=True))
    before['provenance']=dict(kind='controlled composite: earlier held root plus later calendar, club and story-ID reads',parent_source=source,parent_input_sha256=digest(prefix.with_suffix('.input.json')),story_read=str(path.relative_to(ROOT)),story_read_sha256=digest(path),parent_provenance=before['provenance'],limitation='Later reads are not simultaneous with held root; not new live or G2/G3 acceptance.')
    def write(suffix,data):
        p=target.with_suffix('.'+suffix);assert not p.is_symlink() and (not p.exists() or p.read_bytes()==data),('Preserve differing local variant',p);p.write_bytes(data)
    write('input.json',(json.dumps(before,separators=(',',':'))+'\n').encode())
    for suffix in ['output.json','jsonl','choice.json','table.bin']:write(suffix,prefix.with_suffix('.'+suffix).read_bytes())
    identity=json.loads(prefix.with_suffix('.identity.json').read_text());identity['composite_source']=before['provenance']
    write('identity.json',(json.dumps(identity,indent=2)+'\n').encode())
    write('cleanup.json',(json.dumps(dict(restored=[],controlled_composite=True,source_cleanup_sha256=digest(prefix.with_suffix('.cleanup.json'))),indent=2)+'\n').encode())
    write('capture.json',path.read_bytes());print(label)

if __name__=='__main__':main()
