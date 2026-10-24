"""Extend controlled caller oracle through complete direction and both switches."""
from run import ROOT
from run_decision_late_step import replace_once as once
import re


def prepare():
    code=(ROOT/'tools/penalty_oracle/action_post_helpers.c').read_text()
    code=once(code,'v[44]','v[50]').replace('Draw draws[8]','Draw draws[16]').replace('post_logs[8]','post_logs[16]').replace('post_count>=8','post_count>=16')
    code=once(code,'sizeof(PostRow)!=2280','sizeof(PostRow)!=2624')
    code=once(code,'0x31485041,24576,2280','0x31445041,24576,2624')
    code=once(code,'row.v[24]++;return ((Fn)va(0x6cfc60))(self,a,b,c,d,e,f,g);',
        'row.v[24]++;unsigned char value=((Fn)va(0x6cfc60))(self,a,b,c,d,e,f,g);row.v[49]=value;return value;')
    code=once(code,'row.v[29]=argc?ctx:0;', 'row.v[29]=(argc||site==0x70fbd3)?ctx:0;')
    code=once(code,'row.v[37+j]=get32(frame-argc*4+j*4);',
        '{row.v[37+j]=get32(frame-argc*4+j*4);if(site==0x70ef71&&(j==2||j==6))row.v[37+j]-=(uint32_t)frame;}')
    code=once(code,'row.v[35]=get32(frame+0x24);',
        'row.v[35]=get32(frame+0x24);row.v[46]=(uint32_t)(int32_t)*(int16_t*)(arena+0xf5ba);row.v[47]=get32(frame+0x28);row.v[48]=frame[0x1c];')
    at=code.index('// A bounded inner stop');end=code.index('#define STOP(',at)
    code=code[:at]+code[end:]
    code=once(code,'STOP(post_switch,0x70f85b,0)','STOP(post_switch,0x70fbd3,0)')
    code=once(code,'STOP(post_box_switch,0x70f8b8,0)','STOP(post_box_switch,0x70fa6f,7)')
    code=once(code,'STOP(post_zero,0x71019a,0)',
        'STOP(post_normal_message,0x70fbcc,7)\nSTOP(post_margin_call,0x70f882,1)\nSTOP(post_direction_apply,0x70ef39,9)\nSTOP(post_direction_continue,0x70ef71,8)')
    code=once(code,'patch(0x6e996e,post_inner);patch(0x70f85b,post_switch);patch(0x70f8b8,post_box_switch);',
        'patch(0x70fbd3,post_switch);patch(0x70fa6f,post_box_switch);patch(0x70fbcc,post_normal_message);patch(0x70f882,post_margin_call);patch(0x70ef39,post_direction_apply);patch(0x70ef71,post_direction_continue);')
    code=once(code,'patch(0x71019a,post_zero);','')
    code=once(code,'static int __cdecl post_rng(int bound){',
        'static unsigned post_depth;\nstatic int __cdecl post_rng(int bound){')
    code=once(code,'d->bound=bound;state(d->before);', 'd->bound=bound;d->padding=post_depth++;state(d->before);')
    code=once(code,'state(d->after);return d->result;', 'state(d->after);post_depth--;return d->result;')
    code=once(code,'post_count=0;', 'post_count=post_depth=0;')
    full=(ROOT/'tools/penalty_oracle/action_direction_complete.c').read_text()
    sites=once(re.search(r'const uint32_t sites\[\]=\{([^}]+)\}',full)[1],'0x6e9880,0x6e9909,0x6e9956,','')
    code=once(code,'0x6e9880,0x6e9909,0x6e9956};', '0x6e9880,0x6e9909,0x6e9956,0x70eef7,0x70fb78,'+sites+'};')
    code=once(code,'j<9;j++)call(sites[j]', 'j<sizeof(sites)/sizeof(*sites);j++)call(sites[j]')
    code=once(code,'arena[0xe05d]=v;', 'arena[0xe05c]=arena[0xe15c]=v%128;arena[0xe05d]=v;')
    code=once(code,'uint32_t baseline_values[24];','uint32_t baseline_values[30];')
    code=code.replace('24*4','30*4').replace('j<44;j++','j<50;j++')
    code=once(code,'j==26||j==36','j==26||j==36||j==49')
    # Unspecified upper register bytes in outgoing byte/word operands.
    code=once(code,'uint32_t mask=0xffffffff;', '''uint32_t mask=0xffffffff;
     if((row.v[23]==0x70fa6f||row.v[23]==0x70fbcc)&&(j>=39&&j<=42))mask=255;
     if(row.v[23]==0x71024e&&(j==41||j==42))mask=255;
     if(row.v[23]==0x70ef39){if(j==37)mask=65535;else if(j>=41&&j<=45)mask=255;}
     if(row.v[23]==0x70ef71&&(j==40||j==41||j==42||j==44))mask=255;''')
    at=code.index('  // Upper bytes of byte-valued')
    end=code.index('  if(fwrite',at)
    code=code[:at]+'''  if(row.v[23]==0x70fa6f||row.v[23]==0x70fbcc){for(unsigned j=39;j<=42;j++)row.v[j]&=255;}
  if(row.v[23]==0x71024e){for(unsigned j=39;j<=42;j++)if(row.v[j]!=0xffffffff)row.v[j]&=255;}
  if(row.v[23]==0x70eee4){row.v[39]&=255;row.v[40]&=255;}
  if(row.v[23]==0x7100ce)row.v[40]&=255;
  if(row.v[23]==0x70ef39){row.v[37]&=65535;for(unsigned j=41;j<=45;j++)row.v[j]&=255;}
  if(row.v[23]==0x70ef71){row.v[40]&=255;row.v[41]&=255;row.v[42]&=255;row.v[44]&=255;}
'''+code[end:]
    marker=' patch(0x70fbd3,post_switch);'
    extra='''
 const uint32_t extra[][2]={
  {0x70f86e,0x7102f8},{0x70f875,0x7102dc},{0x70f8cb,0x710358},{0x70f8d2,0x710328},
  {0x70fb9d,0x969584},{0x6c3a5e,0x9689a0},{0x6c3a72,0x968940}};
 for(unsigned j=0;j<sizeof(extra)/sizeof(*extra);j++)rebase(extra[j][0],extra[j][1]);
 for(unsigned table=0;table<2;table++){uint32_t base=table?0x710328:0x7102dc;unsigned count=table?12:7;for(unsigned j=0;j<count;j++){uint32_t target=get32(va(base+j*4));rebase(base+j*4,target);}}
 #include "action_direction_complete_relocations.inc"
 for(unsigned j=0;j<sizeof(complete_relocations)/sizeof(*complete_relocations);j++){uint32_t a=complete_relocations[j][0],b=complete_relocations[j][1],old=get32(va(a));if(old==b)put32(va(a),(uint32_t)va(b));else if(old!=(uint32_t)va(b))die("direction relocation");}
'''
    code=once(code,marker,extra+marker)
    path=ROOT/'build/action_post_direction.c';path.write_text(code)
    return path


if __name__=='__main__':
    print(prepare())
