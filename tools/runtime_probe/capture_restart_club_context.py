"""Bounded raw dependencies for the reached 0069EB50 club helper."""
import json
import struct
from run import ROOT


ALIAS_NATIONS = (0x9cf488, 0x9cf314, 0x9cf434)


def restart_alias_pairs():
    path = ROOT/'research/structures/club-alias-table.json'
    pairs = json.loads(path.read_text())['pairs']
    return [(int(pair['source'], 16), int(pair['target'], 16)) for pair in pairs]


def capture_restart_alias_context(reader):
    addresses = sorted(set(ALIAS_NATIONS) | {a for pair in restart_alias_pairs() for a in pair})
    plan = [(f'restart-alias-{address:x}', address, 4) for address in addresses]
    rows = reader.read(plan)
    assert reader.read(plan) == rows, 'Club alias globals changed during traversal'
    return [dict(row, module=True) for row in rows]


def capture_restart_club_context(reader, clubs):
    u32=lambda data,at=0:struct.unpack_from('<I',data,at)[0]
    rows=reader.read([('restart-world-root',0xb67a44,4),
                      ('restart-league-root',0xadadfc,4),
                      ('restart-club-limits',0xae2350,16),
                      ('restart-finance-root',0xae2a38,4)])
    table=u32(bytes.fromhex(rows[1]['hex']))
    world=u32(bytes.fromhex(rows[0]['hex']));finance=u32(bytes.fromhex(rows[3]['hex']))
    assert world and finance,'Missing raw world/finance objects'
    objects=reader.read([('restart-world-object',world,4),('restart-finance-object',finance,4)])
    rows+=objects;world_base=u32(bytes.fromhex(objects[0]['hex']));finance_base=u32(bytes.fromhex(objects[1]['hex']))
    assert world_base and finance_base
    for club in sorted(set(clubs)-{0}):
        probe=reader.read([('restart-world-club-'+hex(club),club,0x245)])[0]
        rows.append(probe);data=bytes.fromhex(probe['hex']);nation=u32(data,0x53);league=u32(data,0x57)
        club_id=struct.unpack_from('<i',data)[0];assert 0<=club_id<100000
        rows+=reader.read([('restart-world-rating-'+hex(club),world_base+club_id*0x49+8,2),
                           ('restart-world-balance-'+hex(club),finance_base+club_id*0x167,8)])
        if nation:rows+=reader.read([('restart-world-country-'+hex(nation),nation,0x120)])
        if league:
            row=reader.read([('restart-world-league-'+hex(league),league,4)])[0];rows.append(row)
            index=struct.unpack('<i',bytes.fromhex(row['hex']))[0]
            assert 0<=index<65536,'Invalid league table index'
            if table:rows+=reader.read([('restart-world-slot-'+hex(league),table+index*4,4)])
    assert reader.read([(r['label'],r['address'],r['size']) for r in rows])==rows,'Club context changed during traversal'
    return rows
