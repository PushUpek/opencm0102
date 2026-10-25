"""Continue original dispatcher through commentary -> carrier acquisition."""
from run import ROOT
from prepare_decision_cleanup import prepare as previous
from run_decision_late_step import replace_once as once

def prepare():
 previous();s=(ROOT/'build/decision_execution_cleanup.inc').read_text()
 s=once(s,'static uint32_t commentary_calls;','static uint32_t commentary_calls;\n__attribute__((used))static void*carrier_comment_after;static uint32_t carrier_comment_site;')
 s=once(s,'post_capture(frame,ret-(uint32_t)image+0x400000-5,7,self,bp);commentary_calls++;','carrier_comment_site=ret-(uint32_t)image+0x400000-5;carrier_comment_after=carrier_comment_site==0x70fbcc?va(0x70fbd1):exec_epilogue;post_capture(frame,carrier_comment_site,7,self,bp);commentary_calls++;')
 s=once(s,'static void commentary_after(void){__asm__ volatile("jmp *_exec_epilogue");}', 'static void commentary_after(void){__asm__ volatile("jmp *_carrier_comment_after");}')
 s=once(s,'POST_STOP(helper_switch_stop,0x70fbd3,0)','POST_STOP(helper_switch_stop,0x70fc7b,7)\nPOST_STOP(helper_angle_stop,0x70ff2c,7)')
 s=once(s,'direction_stop(0x70fbd3,0x6f0630,helper_switch_stop);','direction_stop(0x70fc7b,0x6cd770,helper_switch_stop);direction_stop(0x70ff2c,0x6d6f70,helper_angle_stop);direction_rebase(0x6f498a,0xb67c30);direction_rebase(0x70fe20,0x96a6a0);direction_rebase(0x70fee8,0x96a6a0);')
 s=once(s,'0x70eef7,0x70fb78,','0x70eef7,0x70fb78,0x6f4970,0x6f49a7,0x6f49c1,0x6f49ca,0x70fddf,0x70feaf,')
 s=once(s,'jmp *_carrier_comment_after','cmpl $0x70fbcc,_carrier_comment_site\\n jne 1f\\n movl $0,_post_values+4\\n 1: jmp *_carrier_comment_after')
 s=once(s,'post_values[1]+5:0','carrier_comment_site+5:0')
 s=once(s,'fwrite(clean_meta,4,16,out);','fwrite(clean_meta,4,16,out);fwrite(arena,1,65536,out);')
 pipeline=(ROOT/'build/decision_execution_cleanup_pipeline.inc').read_text().replace('"decision_execution_cleanup.inc"','"decision_execution_carrier.inc"').replace('0x4c504344','0x43524344')
 # New raw world is compared by the Odin checker, so the native footprint mask
 # enumerates only the carrier's actual possible match writes.
 marker='if(memcmp(input,arena,1048576))die("pipeline unexpected arena write");'
 extra='''unsigned char carrier_original[65536];memcpy(carrier_original,input,65536);
 const unsigned changes[][2]={{0x8ea9,1},{0x1a4,4},{0x1cd,1},{0x477e,12},{0x8ea7,5},{0x8eae,1},{0x8eb1,1},{0x8ed8,2},{0xf576,8},{0xf582,4},{0xf5a6,8}};for(unsigned z=0;z<sizeof(changes)/sizeof(*changes);z++)memcpy(input+changes[z][0],arena+changes[z][0],changes[z][1]);
 '''+marker+'''memcpy(input,carrier_original,65536);'''
 pipeline=once(pipeline,marker,extra)
 (ROOT/'build/decision_execution_carrier.inc').write_text(s);(ROOT/'build/decision_execution_carrier_pipeline.inc').write_text(pipeline)
 package=ROOT/'build/check_decision_execution_carrier_sources';package.mkdir(exist_ok=True)
 (package/'main.odin').write_text((ROOT/'tools/check_decision_execution_carrier/main.odin').read_text());(package/'fixture.odin').write_text((ROOT/'tools/check_choice_caller/full_replay.odin').read_text());return package
if __name__=='__main__':print(prepare())
