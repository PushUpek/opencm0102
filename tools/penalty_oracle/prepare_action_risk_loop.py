"""Extend the checked continuous pair fixture with the actual complete loop."""
import re,json,struct
from run import ROOT,TARGET,digest
from prepare_action_low_event import prepare as low_prepare,once
from prepare_action_loop_events import prepare as loop_prepare

def prepare():
 low_prepare();loop_prepare()
 low=(ROOT/'tools/penalty_oracle/action_low_event.c').read_text().split('#include "action_low_event_main.inc"')[0]
 (ROOT/'build/action_single_event_support.inc').write_text(low)
 support=(ROOT/'tools/penalty_oracle/action_loop_events.c').read_text().split('int main(int argc,char**argv){')[0]
 support=support[support.index('#pragma pack(push,1)'):]
 (ROOT/'build/action_risk_loop_support.inc').write_text(support)
 s=(ROOT/'build/action_low_event_main.inc').read_text()
 s=once(s,'sizeof(LowExtra)!=2016','sizeof(LowExtra)!=2016||sizeof(LoopActualRow)!=3816')
 s=once(s,'"action_low_event_relocations.inc"','"action_risk_loop_relocations.inc"')
 s=once(s,'entry=va(0x6cfe10);','reg_init_image();le_setter_entry=va(0x7160e0);le_registration_entry=va(0x62be00);le_admit_back=va(0x6d09f8);entry=va(0x6cfe10);')
 s=once(s,'risk_jump(0x6d0107,low_normal_stop);','')
 s=once(s,'0x3157454c,24576,2912,3328','0x314c5241,24576,4712,3328')
 s=once(s,'PairRow row;LowExtra extra;','PairRow row;LowExtra extra;LoopActualRow lr;memset(&lr,0,sizeof(lr));')
 s=once(s,'if(row.link==2)row.players[1]=row.players[0];','''row.players[0].field=(uint32_t[]){0x457a0000,0x457a0001,0x459c3fff,0x459c4000,0x459c4001,0x45dddfff,0x45dde000,0x45dde001,0x461c3fff,0x461c4000,0x461c4001,0x47000000}[group%12];
  if(row.link==0&&group%2==0){row.players[0].field=0x457a0000;row.players[0].info2d=127;memcpy(row.players[0].before,row.current,4);put32(row.players[0].before+14,0xffffffff);}
  if(row.link==2)row.players[1]=row.players[0];''')
 s=once(s,'memcpy(snapshot,arena,65536);','''lr.id=k;lr.pc=row.precision;lr.tokens[0]=(uint32_t)p0;lr.tokens[1]=row.link==0?0:(uint32_t)(row.link==2?p0:p1);lr.designated=(uint32_t[]){0,lr.tokens[0],lr.tokens[1],0x20001400}[v/8%4];lr.mode=(uint32_t[]){0,4,3,255}[group%4];
  for(unsigned i=0;i<2;i++){
   lr.commands[i]=(uint32_t[]){1,5,34,44,47,19,42,0xffff}[(v/16+group+i*3)%8];
   if(lr.tokens[i]){unsigned char*p=(void*)lr.tokens[i];put32(p+0x79,(uint32_t[]){0x3f800000,0x40000000,0x40000001,0x41000000}[v/32%4]);put32(p+0xd9,(uint32_t[]){0x3f800000,0x41800000,0x44800000,0x47000000}[v/4%4]);put32(p+0xd5,(uint32_t[]){0,0x80000000,0x47000000,0xc7000000}[(v+i)%4]);lr.ids[i]=get32((void*)get32(p+0x69));lr.info[i]=(uint32_t)(int32_t)(int8_t)*((unsigned char*)get32(p+0x6d)+0x2d);}
  }
  if(row.link==0&&group%2==0)lr.commands[0]=1;
  for(unsigned i=0;i<2;i++)if(lr.tokens[i])memcpy(lr.before_players[i],(void*)lr.tokens[i],446);
  lr.counter_before=(uint32_t)(int32_t)(int16_t)get32(arena+0xf639);lr.flag_before=arena[0x8eb5];put32(arena+0xf582,lr.designated);arena[0x8ea9]=(unsigned char)lr.mode;put32(manager+0x28,0);registry_fixture(&lr.before_registry,v);put32(lr.before_registry.nodes[1].data,lr.ids[0]);put32(lr.before_registry.nodes[2].data,lr.tokens[1]&&v%2?lr.ids[1]:902);put32(lr.before_registry.nodes[3].data,v%4==3?lr.ids[0]:903);
  memcpy(snapshot,arena,65536);''')
 s=once(s,'args[1]=v*0x1973;','args[1]=lr.commands[0];')
 s=once(s,'args[3]=~(v*0x1337);args[4]=v*17;','args[3]=lr.commands[1];args[4]=v%2?0xdead0000:0;')
 s=once(s,'uint32_t baseline_rng[3]','RegSnap baseline_registry;uint32_t baseline_heap;uint32_t baseline_rng[3]')
 s=once(s,'memcpy(arena,snapshot,65536);reset_rng(row.before);','''memcpy(arena,snapshot,65536);le_match=arena;reg_seed(&lr.before_registry);reg_hooks(pass);put32(manager+0x28,(uint32_t)reg_header);le_count=le_draw_count=le_entered=le_setters=le_registrations=0;memset(le_events,0,sizeof(le_events));memset(le_draws,0,sizeof(le_draws));reset_rng(row.before);''')
 a=s.index('   const uint32_t event_sites[]=');b=s.index('   patch_rng(0x62cddb,',a)
 s=s[:a]+'''   const unsigned event_sites[]={0x6d04c5,0x6d055f,0x6d0595,0x6d05b9,0x6d05dd,0x6d0601,0x6d0625,0x6d0649,0x6d066d,0x6d0691,0x6d06c1,0x6d06f1,0x6d0721,0x6d0751,0x6d0781,0x6d07b1,0x6d07e1,0x6d0811,0x6d0841};for(unsigned j=0;j<19;j++)patch_rng(event_sites[j],pass?(void*)le_event:va(0x6d0980));
   const unsigned loop_rng[]={0x6d0394,0x6d03e0,0x6d0474,0x6d04e8,0x6d099d,0x6d09ae,0x6d0a41,0x6d0a6c};for(unsigned j=0;j<8;j++)patch_rng(loop_rng[j],pass?(void*)le_observe:va(0x90cfc0));patch_rng(0x6d09ed,pass?(void*)le_registration:le_registration_entry);patch_rng(0x6d0ada,pass?(void*)le_setter:le_setter_entry);patch_rng(0x6d0ae5,pass?(void*)le_setter:le_setter_entry);memcpy(va(0x6d09f2),admit_bytes,6);if(pass)risk_jump(0x6d09f2,le_admit);
'''+s[b:]
 s=once(s,'if(!pass){memcpy(baseline_pair_rng,','''RegSnap registry;reg_snapshot(&registry,(void*)get32(manager+0x28));put32(manager+0x28,registry.present);
   if(!pass){baseline_registry=registry;baseline_heap=reg_api_count;memcpy(baseline_pair_rng,''')
 s=once(s,'else if(memcmp(baseline_pair_rng,','else if(memcmp(&baseline_registry,&registry,sizeof(registry))||baseline_heap!=reg_api_count||memcmp(baseline_pair_rng,')
 a=s.index('const unsigned fields[][2]=');b=s.index('die("low write footprint");',a)+len('die("low write footprint");')
 s=s[:a]+'''const unsigned fields[][2]={{0x1c,2},{0x2b,1},{0x31,2},{0x4d,4},{0x55,8},{0xd5,4}};for(unsigned i=0;i<2;i++)if(lr.tokens[i])for(unsigned j=0;j<6;j++){unsigned off=lr.tokens[i]-0x20000000+fields[j][0];memcpy(check+off,snapshot+off,fields[j][1]);}memcpy(check+0x4028,snapshot+0x4028,4);memcpy(check+0xf639,snapshot+0xf639,2);check[0x8eb5]=snapshot[0x8eb5];if(memcmp(check,snapshot,65536))die("risk loop write footprint");
   if(pass){lr.after_registry=registry;lr.steps=reg_steps;lr.new_count=reg_new_count;lr.heap_count=reg_api_count;memcpy(lr.allocs,reg_allocs,sizeof(reg_allocs));memcpy(lr.heap_sizes,reg_api_sizes,sizeof(reg_api_sizes));}reg_cleanup();if(pass){lr.free_count=reg_free_count;memcpy(lr.frees,reg_free_tokens,sizeof(reg_free_tokens));}
'''+s[b:]
 s=once(s,'if(fwrite(&row,sizeof(row),1,out)!=1||fwrite(&extra,sizeof(extra),1,out)!=1)','''memcpy(lr.factors,values+4,8);memcpy(lr.kind,values+2,8);memcpy(lr.severity,values,8);memcpy(lr.before_rng,low_pair_rng,12);state(lr.after_rng);for(unsigned i=0;i<2;i++)if(lr.tokens[i])memcpy(lr.after_players[i],(void*)lr.tokens[i],446);lr.counter_after=(uint32_t)(int32_t)(int16_t)get32(arena+0xf639);lr.flag_after=arena[0x8eb5];lr.count=le_count;lr.entered=le_entered;lr.setters=le_setters;lr.registrations=le_registrations;lr.draw_count=le_draw_count;memcpy(lr.events,le_events,sizeof(le_events));memcpy(lr.draws,le_draws,sizeof(le_draws));
  if(fwrite(&row,sizeof(row),1,out)!=1||fwrite(&lr,sizeof(lr),1,out)!=1)''')
 (ROOT/'build/action_risk_loop_main.inc').write_text(s)
 pairs=set()
 for name in ['action_low_event_relocations.inc','action_loop_events_relocations.inc']:
  pairs.update(tuple(int(x,16) for x in m) for m in re.findall(r'\{0x([0-9a-f]+),0x([0-9a-f]+)\}',(ROOT/'tools/penalty_oracle'/name).read_text()))
 text=''.join('{0x%08x,0x%08x},\n'%x for x in sorted(pairs));path=ROOT/'tools/penalty_oracle/action_risk_loop_relocations.inc'
 if path.exists():assert path.read_text()==text
 else:path.write_text(text)
 report=dict(target_sha256=TARGET,entry='006CFE10',boundary_observer='006D00DB',original_loop_entry='006D01FC',absolute_relocations=len(pairs),limitations=['First present, first field4D>=4000, caller flag low byte zero.','Inherited pair refresh domains; four-node seeded registry with first ID present, second may append.','First-null risk, excluded cold refresh paths, full caller action/epilogue and live remain open.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/action-risk-loop-audit.json').write_text(json.dumps(report,indent=2)+'\n');return report
if __name__=='__main__':print(json.dumps(prepare()))
