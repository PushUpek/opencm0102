"""Extend the checked pair/low fixture without changing their existing sources."""
import re
from run import ROOT
from prepare_action_low_event import prepare as prepare_low,once

def prepare():
 prepare_low()
 shared=(ROOT/'tools/penalty_oracle/action_low_event.c').read_text().split('#include "action_low_event_main.inc"')[0]
 (ROOT/'build/action_single_event_support.inc').write_text(shared)
 s=(ROOT/'build/action_low_event_main.inc').read_text()
 s=once(s,'sizeof(LowExtra)!=2016','sizeof(LowExtra)!=2016||sizeof(SingleExtra)!=756')
 s=once(s,'"action_low_event_relocations.inc"','"action_single_event_relocations.inc"')
 s=once(s,'entry=va(0x6cfe10);','reg_init_image();single_setter_entry=va(0x7160e0);single_registration_entry=va(0x62be00);entry=va(0x6cfe10);')
 s=once(s,'risk_jump(0x6d0107,low_normal_stop);','')
 s=once(s,'FILE *out=fopen','''unsigned char threshold_bytes[8];memcpy(threshold_bytes,va(0x6d0139),8);if(memcmp(threshold_bytes,"\\x3b\\xd8\\x0f\\x8d\\x05\\x07\\x00\\x00",8))die("threshold branch");
 unsigned char *branch=VirtualAlloc(NULL,16,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!branch)die("branch");memcpy(branch,threshold_bytes,8);put32(branch+4,(uint32_t)va(0x6d0846)-(uint32_t)(branch+8));branch[8]=0xe9;put32(branch+9,(uint32_t)va(0x6d0141)-(uint32_t)(branch+13));single_threshold_back=branch+2;
 FILE *out=fopen''')
 s=once(s,'0x3157454c,24576,2912,3328','0x31455341,24576,3668,3328')
 s=once(s,'PairRow row;LowExtra extra;','PairRow row;LowExtra extra;SingleExtra sx;memset(&sx,0,sizeof(sx));')
 s=once(s,'if(row.link==2)row.players[1]=row.players[0];','''row.players[0].field=(uint32_t[]){0x457a0000,0x457a0001,0x459c3fff,0x459c4000,0x459c4001,0x45dddfff,0x45dde000,0x45dde001,0x461c3fff,0x461c4000,0x461c4001,0x47000000}[group%12];
  if(row.link==2)row.players[1]=row.players[0];''')
 s=once(s,'memcpy(snapshot,arena,65536);','''put32(manager+0x28,0);sx.flag=(uint32_t[]){1,255,0xdead0001}[v%3];reg_fixture(&sx.before,(v/16)*256);
  unsigned mode=v/16%4;if(sx.before.n&&mode){unsigned index=mode==2?sx.before.n-1:0;put32(sx.before.nodes[index].data,row.players[0].id);if(mode==3)put32(sx.before.nodes[sx.before.n-1].data,row.players[0].id);}
  memcpy(snapshot,arena,65536);''')
 s=once(s,'args[4]=v*17;','args[4]=sx.flag;')
 s=once(s,'uint32_t baseline_rng[3]','RegSnap baseline_registry;uint32_t baseline_heap;uint32_t baseline_rng[3]')
 s=once(s,'memcpy(arena,snapshot,65536);reset_rng(row.before);','''memcpy(arena,snapshot,65536);reg_seed(&sx.before);reg_hooks(pass);put32(manager+0x28,(uint32_t)reg_header);selection_count=single_setters=single_registrations=0;single_threshold=0;memset(selection_draws,0,sizeof(selection_draws));reset_rng(row.before);''')
 s=once(s,'patch_rng(0x6d00f8,pass?(void*)low_event_observer:low_event_entry);','''patch_rng(0x6d00f8,pass?(void*)low_event_observer:low_event_entry);
   const uint32_t positive_sites[]={0x6d0181,0x6d019c,0x6d01b7,0x6d01d2,0x6d01ed};for(unsigned j=0;j<5;j++)patch_rng(positive_sites[j],pass?(void*)low_event_observer:low_event_entry);
   patch_rng(0x6d0120,pass?(void*)single_observe:va(0x90cfc0));patch_rng(0x6d0155,pass?(void*)single_observe:va(0x90cfc0));
   patch_rng(0x6d09ed,pass?(void*)single_registration_observer:single_registration_entry);patch_rng(0x6d0ada,pass?(void*)single_setter_observer:single_setter_entry);patch_rng(0x6d0ae5,pass?(void*)single_setter_observer:single_setter_entry);
   memcpy(va(0x6d0139),threshold_bytes,8);if(pass)risk_jump(0x6d0139,single_threshold_observer);''')
 s=once(s,'if(!pass){memcpy(baseline_pair_rng,','''RegSnap registry;reg_snapshot(&registry,(void*)get32(manager+0x28));put32(manager+0x28,registry.present);
   if(!pass){baseline_registry=registry;baseline_heap=reg_api_count;memcpy(baseline_pair_rng,''')
 s=once(s,'else if(memcmp(baseline_pair_rng,','else if(memcmp(&baseline_registry,&registry,sizeof(registry))||baseline_heap!=reg_api_count||memcmp(baseline_pair_rng,')
 s=once(s,'const unsigned fields[][2]={{0x1c,2},{0x4d,4},{0x55,8},{0xd5,4}};for(unsigned j=0;j<4;j++)','const unsigned fields[][2]={{0x1c,2},{0x4d,4},{0x55,8},{0xd5,4},{0x2b,1}};memcpy(check+0x4028,snapshot+0x4028,4);for(unsigned j=0;j<5;j++)')
 s=once(s,'die("low write footprint");','''die("single write footprint");
   if(pass){sx.threshold=single_threshold;sx.selection_count=selection_count;memcpy(sx.selection_draws,selection_draws,sizeof(selection_draws));sx.registration_calls=single_registrations;sx.steps=reg_steps;sx.new_count=reg_new_count;sx.heap_count=reg_api_count;sx.setter_calls=single_setters;sx.after=registry;memcpy(sx.allocs,reg_allocs,sizeof(reg_allocs));memcpy(sx.heap_sizes,reg_api_sizes,sizeof(reg_api_sizes));}
   reg_cleanup();if(pass){sx.free_count=reg_free_count;memcpy(sx.frees,reg_free_tokens,sizeof(reg_free_tokens));}''')
 s=once(s,'fwrite(&extra,sizeof(extra),1,out)!=1','fwrite(&extra,sizeof(extra),1,out)!=1||fwrite(&sx,sizeof(sx),1,out)!=1')
 (ROOT/'build/action_single_event_main.inc').write_text(s)
 pairs=set(tuple(int(x,16) for x in m) for m in re.findall(r'\{0x([0-9a-f]+),0x([0-9a-f]+)\}',(ROOT/'tools/penalty_oracle/action_low_event_relocations.inc').read_text()))
 extra=[(0x6d012b,0x968a78),(0x6d014f,0x6d0850),(0x6d016a,0x6d0878),(0x6d0171,0x6d0864)]
 extra += [(0x6d0850+4*i,a) for i,a in enumerate([0x6d0175,0x6d01c6,0x6d0190,0x6d01ab,0x6d01e1,0x6d0175,0x6d0190,0x6d01ab,0x6d01c6,0x6d01e1])]
 pairs.update(extra)
 reg=set(tuple(int(x,16) for x in m) for m in re.findall(r'\{0x([0-9a-f]+),0x([0-9a-f]+)\}',(ROOT/'tools/penalty_oracle/event_registration_relocations.inc').read_text()))
 assert not {a for a,b in pairs}&{a for a,b in reg}
 result=''.join('{0x%08x,0x%08x},\n'%x for x in sorted(pairs))
 path=ROOT/'tools/penalty_oracle/action_single_event_relocations.inc'
 if path.exists():assert path.read_text()==result
 else:path.write_text(result)
if __name__=='__main__':prepare()
