package geometry
import n "../numeric"
import r "../random"

Action_Loop_Selection_Input :: struct {
 side:u8,
 tokens:[2]u32,
 commands:[2]i16,
 kind,severity:[2]i8,
 factor:u32, // Current factor after loop corrections.
 match_mode:u8, // match+8EA9
 random:r.State,
 precision:n.Precision,
}
Action_Loop_Selected_Event :: struct {code,severity:i8,source,other,site:u32}
Action_Loop_Selection_Result :: struct {
 random:r.State,
 threshold:i32,
 trace:r.Draw_Trace,
 events:[2]Action_Loop_Selected_Event,
 count:u32,
 early_return:bool, // Original parent return; false stops before loop increment.
}

action_loop_selection :: proc(input:Action_Loop_Selection_Input,table:[]i32)->(out:Action_Loop_Selection_Result,ok:bool){
 if input.side>1||input.tokens[input.side]==0||!r.valid(input.random,table,input.precision) {return {},false}
 threshold,valid:=n.action_event_threshold(input.factor,input.precision);if !valid {return {},false}
 out.threshold=threshold;out.random=input.random
 draw,draw_ok:=r.bounded_traced(&out.random,table,50000,input.precision,&out.trace,0x6d0394);if !draw_ok {return {},false}
 if draw>=threshold {return out,true}
 side:=int(input.side);other:=1-side;kind:=input.kind[side];code:i8;site:u32=0x6d055f;partner:u32
 if input.commands[side]==5 {
  switch kind {
  case 6:code=6;site=0x6d05dd;out.early_return=true
  case 9:code=9;site=0x6d05b9;out.early_return=true
  case 10:code=10;site=0x6d0595;out.early_return=true
  case:
   choice,choice_ok:=r.bounded_traced(&out.random,table,5,input.precision,&out.trace,0x6d03e0);if !choice_ok {return {},false}
   codes:=[5]i8{9,9,9,6,10};code=codes[choice]
  }
 }else if input.match_mode==4&&input.tokens[other]!=0 {
  code=11;partner=input.tokens[other]
 }else if input.tokens[other]==0 {
  if kind>=1&&kind<=5 {
   code=kind;out.early_return=true;sites:=[5]u32{0x6d0601,0x6d066d,0x6d0625,0x6d0649,0x6d0691};site=sites[kind-1]
  }else{
   choice,choice_ok:=r.bounded_traced(&out.random,table,11,input.precision,&out.trace,0x6d0474);if !choice_ok {return {},false}
   codes:=[11]i8{1,3,3,3,4,4,2,2,5,1,1};code=codes[choice]
   // Original 006D04C5 falls through to a second call with code 5.
   if code==2 {site=0x6d04c5}
  }
 }else{
  partner=input.tokens[other]
  if kind>=1&&kind<=9 {
   code=kind;out.early_return=true;sites:=[9]u32{0x6d06c1,0x6d0751,0x6d06f1,0x6d0721,0x6d0781,0x6d07b1,0x6d07e1,0x6d0811,0x6d0841};site=sites[kind-1]
  }else{
   choice,choice_ok:=r.bounded_traced(&out.random,table,9,input.precision,&out.trace,0x6d04e8);if !choice_ok {return {},false};code=i8(choice+1)
  }
 }
 out.events[0]={code,input.severity[side],input.tokens[side],partner,site};out.count=1
 if site==0x6d04c5 {out.events[1]={5,input.severity[side],input.tokens[side],0,0x6d055f};out.count=2}
 return out,true
}
