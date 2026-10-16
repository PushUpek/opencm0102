#!/usr/bin/env python3
"""Compare original refresh pipeline fragment with Odin."""
import json
import struct
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE')
raw=original.read_bytes();pe=struct.unpack_from('<I',raw,60)[0];sections=pe+24+struct.unpack_from('<H',raw,pe+20)[0]
for i in range(struct.unpack_from('<H',raw,pe+6)[0]):
 _,va,size,offset=struct.unpack_from('<4I',raw,sections+i*40+8)
 address=0xaa2454-0x400000
 if va<=address and address+204000<=va+size:
  table=ROOT/'build/after-f5-random-table.bin';table.write_bytes(raw[offset+address-va:offset+address-va+204000]);break
else:raise RuntimeError('Table not mapped')
if digest(table)!='e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0':raise RuntimeError('Unexpected table')

output=ROOT/'build/refresh-caller.bin'
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/refresh_caller.c','-o','build/refresh_caller_oracle.exe'])
run([ODIN,'build','tools/check_refresh_caller','-o:speed','-out:build/check_refresh_caller'])
_,log=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/refresh_caller_oracle.exe'),str(original),'Z:'+str(output).replace('/','\\')])
if 'completed refresh caller' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_refresh_caller'),str(output),str(table)])
count=int(text);assert count==3*32*4*256
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['research/experiments/refresh-caller-static.json','src/legacy/match/refresh_with_auxiliary.odin','src/sim/penalty/auxiliary_rolls.odin','src/legacy/match/refresh_with_penalty.odin','src/sim/penalty/auxiliary_bytes.odin','src/legacy/match/refresh_caller.odin','src/sim/penalty/compute.odin','src/sim/penalty/base.odin','src/sim/penalty/position_working.odin','src/legacy/match/refresh_graph.odin','src/legacy/match/club_graph.odin','research/experiments/club-graph-static.json','src/legacy/match/refresh_to_derived_all.odin','src/legacy/match/club_alias.odin','src/legacy/match/club_link.odin','tools/penalty_oracle/club_alias_fixture.h','research/structures/club-alias-table.json','src/legacy/match/refresh_to_derived_opening.odin','src/sim/penalty/derived_tail.odin','research/experiments/derived-input-tail-static.json','src/legacy/match/refresh_to_derived_head.odin','src/sim/penalty/derived_opening.odin','src/legacy/match/refresh_complete.odin','src/sim/penalty/derived_goalkeeper_seed.odin','src/sim/penalty/derived_head.odin','src/sim/penalty/derived.odin','src/legacy/match/refresh_through_selected_relation.odin','src/sim/penalty/working_final_balance.odin','src/legacy/match/refresh_through_relations.odin','src/sim/penalty/working_selected_relation.odin','src/legacy/match/refresh_through_trait_draws.odin','src/sim/penalty/working_relations.odin','src/sim/penalty/working_relation_corrections.odin','src/legacy/match/refresh_through_link_flags.odin','src/sim/penalty/working_trait_draws.odin','src/legacy/match/refresh_through_after_f5.odin','src/sim/penalty/working_link_flags.odin','src/legacy/match/refresh_through_f5.odin','src/sim/penalty/working_after_f5.odin','src/sim/random/stream.odin','src/sim/numeric/dyadic.odin','src/legacy/match/refresh_through_ed.odin','src/sim/penalty/working_f5.odin','src/legacy/match/refresh_through_e5.odin','src/sim/penalty/working_ed.odin','src/legacy/match/refresh_through_e1.odin','src/sim/penalty/working_e5.odin','src/legacy/match/refresh_through_d5.odin','src/sim/penalty/working_e1.odin','src/legacy/match/refresh_through_d9.odin','src/sim/penalty/working_d5.odin','src/legacy/match/refresh_through_c1.odin','src/sim/penalty/working_d9.odin','src/legacy/match/refresh_through_ad.odin','src/sim/penalty/working_c1.odin','src/legacy/match/refresh_through_a1.odin','src/sim/penalty/working_ad.odin','src/legacy/match/refresh_through_9d.odin','src/sim/penalty/working_a1.odin','src/legacy/match/refresh_through_89.odin','src/sim/penalty/working_9d.odin','src/legacy/match/refresh_through_85.odin','src/sim/penalty/working_89.odin','src/legacy/match/refresh_through_81.odin','src/sim/penalty/working_85.odin','src/legacy/match/refresh_through_75.odin','src/sim/penalty/working_81.odin','src/legacy/match/refresh_through_79.odin','src/sim/penalty/working_75.odin','src/legacy/match/refresh_through_71.odin','src/sim/penalty/working_79.odin','src/legacy/match/refresh_through_f1.odin','src/sim/penalty/working_71.odin','src/legacy/match/refresh_through_e9.odin','src/sim/penalty/working_f1.odin','src/legacy/match/refresh_through_dd.odin','src/sim/penalty/working_e9.odin','src/legacy/match/refresh_through_d1.odin','src/sim/penalty/working_dd.odin','src/legacy/match/refresh_through_cd.odin','src/sim/penalty/working_d1.odin','src/legacy/match/refresh_through_c9.odin','src/sim/penalty/working_cd.odin','src/legacy/match/refresh_through_c5.odin','src/sim/penalty/working_c9.odin','src/legacy/match/refresh_through_bd.odin','src/sim/penalty/working_c5.odin','src/legacy/match/refresh_through_b9.odin','src/legacy/match/refresh_through_b5.odin','src/legacy/match/forward_predicate.odin','src/legacy/tactics/forward_predicate.odin','src/sim/penalty/working_b9.odin','src/legacy/match/refresh_through_longshots.odin','src/sim/penalty/working_b5.odin','src/legacy/match/refresh_through_heading.odin','src/legacy/match/refresh_through_handling.odin','src/sim/penalty/working_heading.odin','src/legacy/match/refresh_through_99.odin','tools/penalty_oracle/saved_prefix_fixture.h','src/legacy/match/refresh_through_95.odin','src/sim/penalty/working_99.odin','src/legacy/match/refresh_through_8d.odin','src/sim/penalty/working_float.odin','src/legacy/match/refresh_through_8d_masks.odin','src/sim/penalty/working_power.odin','src/legacy/match/refresh_through_7d.odin','src/legacy/match/opponent_predicate.odin','src/legacy/tactics/predicate.odin','src/sim/penalty/working_8d.odin','src/sim/penalty/refresh_earlier.odin','src/legacy/match/refresh_pipeline.odin','src/legacy/match/refresh_to_derived_all.odin','src/legacy/match/working_attribute.odin','src/legacy/match/human_control.odin','src/legacy/match/positions.odin','src/legacy/tactics/pct.odin','src/sim/penalty/working_base.odin','src/sim/penalty/working_finish.odin','tools/penalty_oracle/human_control_fixture.h','src/sim/penalty/refresh_section.odin','src/sim/penalty/refresh_locals.odin','src/sim/penalty/refresh_adjustment.odin','src/sim/penalty/refresh_source.odin','src/sim/penalty/refresh_earlier.odin','src/sim/penalty/refresh_float.odin','src/sim/penalty/refresh_common.odin','src/sim/penalty/refresh_modifier.odin','src/sim/penalty/penalty.odin','src/legacy/date/difference.odin','src/legacy/match/source_selection.odin','research/experiments/source-selector-static.json','tools/check_refresh_caller/main.odin','tools/penalty_oracle/refresh_caller.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_refresh_caller.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'original_intervals':['0x006EECB0..0x006EECE9 (calls full 006EC010..006EECA9)','0x006EECBE..0x006EF5D7 (computed positional penalty and counter)','0x006EF840..0x006F0425','0x006F0426..0x006F05B6 (all63 table entries and constructed inputs checked)'],'cases':count,'comparisons':count*460,'mismatches':0,'precisions':[24,53,64],'sources_sha256':{p:digest(ROOT/p) for p in paths},'output_sha256':digest(output),'limitations':['Valid non-null source records; inverse aliases and distinct first/second linked records included; affiliate95 traverses to physical parent101 (ID3); direct and inherited human-control paths included','Both original source selections execute inside original prefix; additional selector call only captures expected slot','Includes full +0x99 with actual related-record classifier and CRT power; Includes contextual +0xB9, both tactic predicates and original human/manager helpers; +0xBD included; includes final +E1 corrections and original epilogue; no live match','Source slots 11..19 produce zero mask through original reader','Diagnostic trampolines preserve registers/flags and execute replaced instructions; one saves the five prefix locals before Handling, one saves 32 field values before ED creation; ED is read after its original store','Original shared corrections execute; earlier F5 outputs are snapshotted after its original store and all 34 final fields are compared after the added blocks','The original bounded random helper executes for50 then conditionally20 then25; each bound/result and final CRT/index/bias are compared','A pre-trait snapshot preserves every earlier endpoint value and PRNG state and executes the replaced original MOV instructions','record40 zero uses the original early return; nonzero values1/128/255 reach the synthetic endpoint','Snapshot before flag corrections saves F5 then executes the original TEST with equivalent JZ and fallthrough destinations','The corpus uses valid staff IDs; club95 leaves the saved link null and skips its dependent corrections, club3 retains it; other lookup gates are covered separately','F5 is compared after its unconditional calculation at 006EE231; earlier conditional F5 multiplication is overwritten','Finite F5 contract requires local24 zero or abs>=2^-64 and excludes staff5B -20/-21 (zero denominator); nearest-even, masked exceptions, CRT mode0','Staff country pointer is null in this fixture; pre-overwrite F5 country multiplier has no surviving endpoint effect','C5 consumes the common value retained on the original x87 stack after BD']}
report['selected_relation_interval']='0x006EEA76..0x006EEBD9'
report['selected_relation_slot_compared']=True
report['final_balance_interval']='0x006EEBDA..0x006EECA9'
report['saved_link_inputs_compared']=True
report['limitations'].append('Saved-link inputs remain explicit API inputs; native fixture captures the actual pointer set at 006EC3A9 and compares its three int32 fields; club3 resolves direct first/second and inverse-alias first/second links')
report['derived_head_fields_compared']=63
report['derived_initial_fields_compared']=63
report['derived_final_fields_compared']=63
report['derived_extra_offsets']=['0x18C','0x190','0x18E','0x126','0x128','0x12A','0x12C','0x196','0x12E','0x130','0x132','0x134']
report['derived_head_offsets']=['0x11A','0x11C','0x11E','0x120','0x122','0x124']
report['limitations'].append('Positional penalty executes in the original caller and feeds all63 fields; auxiliary byte stages006EF5D8..006EF83F execute and all10 byte outputs are compared; following006F44A0 executes, with14 bounds/results,10 output bytes and final PRNG state compared')
report['limitations'].append('Actual dispatcher runs all63 slots; all63 constructed initial inputs and all63 final outputs are compared, in addition to earlier checkpoints.')
report['alias_link_routes']=['direct first','direct second','inverse alias first','inverse alias second']
report['limitations'].append('All link routes resolve a record; invalid alias mutation and missing-link cases are verified by the separate lookup test')
report['limitations'].append('Snapshot at 006EE2CD captures fallback checkpoints when the original null saved-link branch skips flag/trait hooks; no arithmetic or original branch is replaced.')
report['graph_fixture']='Club3/95, root country11 -> parent physical index101, parent staff31, root null/managed/excluded/invalid staff; both match sides'
report['limitations'].append('Full graph corpus covers one parent transition; standalone graph test covers two. Aliases resolve links on every full-corpus route; invalid-link/flag mutation cases remain standalone.')
report['computed_penalty_and_counter_compared']=True
report['auxiliary_bytes_compared']=10
report['following_helper']='006F44A0..006F45F1'
report['following_helper_draws_compared']=14
report['endpoint_float_fields_compared']=34
report['relationship_correction_blocks']=['0x006EE745..0x006EE82B','0x006EE82C..0x006EE918','0x006EE919..0x006EE9B2','0x006EE9B3..0x006EEA75','0x006EEA76..0x006EEBD9']
report['relation_fixture']='Distinct club pointers with identical contents; both manager identities; null relation records; conflicting group matches; current staff59=0 (signed boundaries covered by isolated fragment)'
report['limitations'].append('Pre-relation snapshot preserves all earlier checkpoint fields; relation blocks use original helpers and add no random calls')
report['corrected_offsets']=['0x75','0xE1','0x7D','0x91','0x95','0x99','0x9D','0xA9','0xAD','0xB9','0xC1','0xC5','0xCD','0xDD','0xF1','0xF5']
report['random_table_sha256']=digest(table)
report['field_f5_creation_address']='0x006EE231'
report['correction_blocks']=['0x006EE00D..0x006EE0AC','0x006EE0AD..0x006EE1C9','0x006EE239..0x006EE2CC','0x006EE2CD..0x006EE36D','0x006EE36E..0x006EE45A','0x006EE45B..0x006EE496','0x006EE497..0x006EE4CB','0x006EE4CC..0x006EE502','0x006EE503..0x006EE61C','0x006EE61D..0x006EE72D','0x006EE72E..0x006EE744']
report['correction_blocks']+=report['relationship_correction_blocks']+['0x006EEBDA..0x006EEC43','0x006EEC44..0x006EECA9']
report['pre_f5_corrected_offsets']=['0x9D','0xF1','0x95','0x91','0x7D','0xAD','0xA9','0xDD','0xB9','0xCD','0xC5']
report['current_age_coverage']=[-128,0,17,18,19,20,21,22,23,24,29,30,31,32,33,34,35,36,37,38,39,40,127]
mask_values=[0,1,0x880,0x8a0,0x8c0,0x8e0,0x8ac,0x898]
special_count=goalkeeper_count=0
for profile in range(32):
 for pattern in range(4):
  first=mask_values[(profile+profile%2+pattern)%8]
  for raw in range(256):
   special_count+=int(first!=1 and profile%2==0)*3
   goalkeeper_count+=int(first!=1 and (profile%4==0 or pattern%2!=0) and profile%4<2 and pattern==0 and raw%3==0 and profile%3==0)*3
report['special_competition_correction_cases']=special_count
report['goalkeeper_correction_cases']=goalkeeper_count

captured=output.read_bytes()
report['final_values_above_16_with_high']=sum(struct.unpack_from('<f',captured,i+32)[0]>16 and struct.unpack_from('<I',captured,i+28)[0]!=0 for i in range(0,len(captured),1443))
trait_counts=[struct.unpack_from('<I',captured,i+516)[0] for i in range(0,len(captured),1443)]
report['trait_random_draws']=sum(trait_counts)
report['trait_two_draw_cases']=sum(n==2 for n in trait_counts)
report['stream_three_draw_cases']=sum(struct.unpack_from('<i',captured,i+360)[0]!=-2147483648 and struct.unpack_from('<I',captured,i+516)[0]==2 for i in range(0,len(captured),1443))
report['trait_wrap_cases']=sum(struct.unpack_from('<I',captured,i+508)[0]<struct.unpack_from('<I',captured,i+352)[0] for i in range(0,len(captured),1443))
report['record40_early_returns']=sum(struct.unpack_from('<I',captured,i+536)[0]==0 for i in range(0,len(captured),1443))
report['record40_values']=[0,1,128,255]
report['source_selection_coupling']='Home alternate=(record40==0); away alternate remains true for record41=0 in this fixture'
assert report['trait_two_draw_cases']>0 and report['stream_three_draw_cases']>0 and report['trait_wrap_cases']>0 and report['record40_early_returns']==count//4

report['positional_attribute_domain']='Bytes0F..1A in0..20; full corpus varies fields0F/11/12/13/14/15, other six are zero; refreshed ED covers signed byte range -128..127'
report['original_intervals'].append('0x006EF5D8..0x006EF83F (all10 auxiliary bytes)')
report['limitations'].append('Auxiliary +113 uses a binary64 square model of CRT pow(base,2); only integer byte endpoints are claimed equivalent for this bounded corpus, not the CRT extended intermediates.')
report['original_intervals']=['0x006EECB0..0x006F05C7 (entire caller, including full refresh and following helper)','0x006EC010..0x006EECA9','0x006F44A0..0x006F45F1']
report['following_helper_field4d_values']=[0,0.25,50,100,10000,-128,65536,-65536]
roll_bounds=[struct.unpack_from('<i',captured,i+1331+j*4)[0] for i in range(0,len(captured),1443) for j in range(14)]
report['following_helper_bounds']={'minimum':min(roll_bounds),'maximum':max(roll_bounds),'negative_calls':sum(x<0 for x in roll_bounds),'zero_calls':sum(x==0 for x in roll_bounds),'calls':len(roll_bounds)}
assert report['following_helper_bounds']['negative_calls']>0 and report['following_helper_bounds']['zero_calls']>0
report['following_helper_wrap_cases']=sum(struct.unpack_from('<I',captured,i+1323)[0]<struct.unpack_from('<I',captured,i+508)[0] for i in range(0,len(captured),1443))
assert report['following_helper_wrap_cases']>0
(ROOT/'research/experiments/refresh-caller-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({'cases':count,'comparisons':count*460,'mismatches':0}))
