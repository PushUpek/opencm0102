"""Capture refresh dependencies at the same held loop root as its input graph."""
import json
from build_refresh_input import make_bundle
from capture_session import collect_dependencies
from capture_links import collect_links
from capture_context import collect_context


class RecordedReader:
    def __init__(self, owner):
        self.owner, self.records = owner, []

    def read(self, plan):
        return self.owner.read(plan)

    def add(self, plan):
        rows = self.read(plan)
        self.records.extend(rows)
        return {row['label']: bytes.fromhex(row['hex']) for row in rows}


def capture_loop_refresh_context(reader, prefix, rows):
    indexed = {row['label']: row for row in rows}
    baseline = [dict(indexed['meta'], label='match_record')]
    for index in range(40):
        if f'staff-{index}' not in indexed:
            continue
        assert f'aux-{index}' in indexed, ('missing refresh source', index)
        baseline += [dict(indexed[f'staff-{index}'], label=f'staff_{index}'),
                     dict(indexed[f'aux-{index}'], label=f'player_{index}')]
    clubs = reader.read([(f'club_{side}', indexed[f'club-{side}']['address'], 0xd3)
                         for side in range(2)])
    baseline += clubs
    session, links, context = [RecordedReader(reader) for _ in range(3)]
    session_values = collect_dependencies(session, prefix, baseline)
    link_values = collect_links(links, baseline, session.records)
    context_values = collect_context(context, prefix, baseline)
    reports = dict(session=dict(values=session_values), links=dict(values=link_values),
                   context=dict(values=context_values))
    groups = [baseline, session.records, links.records, context.records]
    all_rows = [row for group in groups for row in group]
    # Only a held root can establish one consistent snapshot for mutable sources.
    assert reader.read([(r['label'], r['address'], r['size']) for r in all_rows]) == all_rows, \
        'refresh dependencies changed during the held root'
    bundle = make_bundle(prefix, groups, reports, expected_cases=None)
    bundle['source_checks'] = []
    return dict(groups=groups, reports=reports, bundle=bundle)
