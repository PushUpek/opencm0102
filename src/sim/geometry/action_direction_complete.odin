package geometry
import r "../random"
import n "../numeric"

Action_Direction_Complete_Input :: struct {
 prefix:Action_Direction_Prefix_Input,
 players:[2][446]u8,tokens:[2]u32, // target, source, in actual argument order
 outputs:[3]u8,argument4:i8,
 referee25,referee27:i8,
 match_penalty:[2]i8,team_counter:[2]u8,
 tactics:[2][11]u16,staff5c,staff5d:i8,
 // Raw graph read by005C6710: context, fixture club, context club and count.
 human_context,fixture_club:bool,club_token,context_club:u32,club_id,club_count:i32,
}
Action_Direction_Complete_Result :: struct {
 prefix:Action_Direction_Prefix_Result,
 players:[2][446]u8,outputs:[3]u8,value:u8,
 random:r.State,draws:struct{count:u32,records:[16]r.Draw_Record},
 factor_bits:u64,adjustment:i8,
 suffix_called,energy_called:bool,discipline_calls:u32,
 // An explicitly deferred score has both possible byte values. Only callers
 // proving that subsequent effects agree may consume this result.
 score_unknown:bool,alternative_score:u8,
}
@(private)
direction_draw :: proc(o:^Action_Direction_Complete_Result,i:^Action_Direction_Complete_Input,table:[]i32,bound:i32,site:u32)->(i32,bool){
 trace:r.Draw_Trace
 value,ok:=r.bounded_traced(&o.random,table,bound,i.prefix.precision,&trace,site)
 if !ok||o.draws.count+trace.count>16{return 0,false}
 for j in 0..<int(trace.count){o.draws.records[o.draws.count]=trace.records[j];o.draws.count+=1}
 return value,true
}
@(private)
direction_role :: proc(p:[446]u8,tactics:[2][11]u16)->u16 {
 if choice_u32(p,0x19e)==0{return 0};slot:=i8(p[0x19]);if slot<0||slot>=11{return 0};return tactics[p[0x27]][slot]
}
@(private)
direction_alias :: proc(o:^Action_Direction_Complete_Result,i:^Action_Direction_Complete_Input,changed:int){if i.tokens[0]==i.tokens[1]{o.players[1-changed]=o.players[changed]}}

// Complete006CFC60/006E9820 for the stated finite/valid-record domain. No
// captured helper return, bound or outcome is an input to this composition.
action_direction_complete :: proc(input:Action_Direction_Complete_Input,table:[]i32,before_context:bool=false,context_unknown:bool=false,defer_context_score:bool=false)->(o:Action_Direction_Complete_Result,ok:bool){
 i:=input
 if i.tokens[0]==0||i.players[0][0x27]>1||i.players[1][0x27]>1{return {},false}
 if i.tokens[0]==i.tokens[1]&&i.players[0]!=i.players[1]{return {},false}
 o.players=i.players;o.outputs=i.outputs;o.outputs[1]=0
 i.prefix.x=i8(i.players[0][0x102]);i.prefix.y=i8(i.players[0][0x103])
 o.prefix,ok=action_direction_prefix(i.prefix,table);if !ok{return {},false}
 o.random=o.prefix.random;o.draws.count=o.prefix.draws.count;for j in 0..<int(o.prefix.draws.count){o.draws.records[j]=o.prefix.draws.records[j]}
 if o.prefix.boundary==0{return o,true}
 if i.tokens[1]==0||choice_u32(i.players[1],0x69)==0||i.staff5c<0{return {},false}
 if i.prefix.referee_present&&(i.referee27<0||i.referee27>20){return {},false}
 o.suffix_called=true;o.prefix.boundary=0;p:=i.prefix.precision
 target:=&o.players[0];source:=&o.players[1]
 own_box:=position_box_target(target[0x27],i8(target[0x102]),i8(target[0x103]))
 bound,power_ok:=n.action_direction_power(i.staff5c,own_box,choice_u32(source^,0x1a6)==i.tokens[0],p);if !power_ok{return {},false}
 draw,valid:=direction_draw(&o,&i,table,bound,0x6e99cc);if !valid{return {},false}
 o.outputs[2]=u8(draw==0)
 if draw==0{event_put16(source[:],0x31,u16(choice_i16(source^,0x31))-4);direction_alias(&o,&i,1)}
 factor:=n.sb_int(1)
 if i.prefix.referee_present {
  if i.referee25>10{factor=n.sb_mul(n.sb_int(i32(i.referee25)),n.sb_f64(0x3fb999999999999a),p)}else{factor=n.sb_add(n.sb_mul(n.sb_int(i32(i.referee25)-10),n.sb_f64(0x3fa999999999999a),p),n.sb_int(1),p)}
  factor=n.action_direction_stored(factor)
  denominator:=n.sb_add(n.sb_mul(n.sb_int(i32(i.referee27)),n.sb_f64(0x3fe0000000000000),p),n.sb_int(3),p)
  term,div_ok:=n.sb_div(n.sb_int(i32(i.match_penalty[target[0x27]])),denominator,p);if !div_ok{return {},false}
  factor=n.action_direction_stored(n.sb_add(term,factor,p))
  if target[0x24]!=0{d,v:=direction_draw(&o,&i,table,21-i32(i.referee25),0x6e9a90);if !v{return {},false};o.outputs[1]+=u8(-d/5)}
  if o.outputs[2]!=0{d,v:=direction_draw(&o,&i,table,i32(i.prefix.referee28),0x6e9ac2);if !v{return {},false};factor=n.action_direction_stored(n.sb_mul(n.sb_sub(n.sb_f64(0x3ff8000000000000),n.sb_mul(n.sb_int(d),n.sb_f64(0x3fa999999999999a),p),p),factor,p))}
  switch {case i.referee25==20:o.adjustment=2;case i.referee25>17:o.adjustment=1;case i.referee25>9:o.adjustment=0;case i.referee25>4:o.adjustment= -1;case i.referee25>2:o.adjustment= -2;case:o.adjustment= -3}
  if i32(i.team_counter[target[0x27]])>i32(i.referee27)+5 {
   o.prefix.balance=i16(u16(o.prefix.balance)-150);o.adjustment=i8(u8(o.adjustment)+1)
   d,v:=direction_draw(&o,&i,table,4,0x6e9b5c);if !v{return {},false}
   term:=n.sb_add(n.sb_mul(n.sb_sub(n.sb_int(6),n.sb_int(d),p),n.sb_f64(0x3fb999999999999a),p),n.sb_int(1),p)
   factor=n.action_direction_stored(n.sb_mul(term,factor,p))
  }
 }
 // The loop can validate this prefix without inventing uncaptured globals.
 if before_context{o.prefix.boundary=0x006E9B8A;o.factor_bits=n.action_direction_double_bits(factor);return o,true}
 if !context_unknown&&i.human_context&&i.fixture_club&&(i.club_token==i.context_club||i.club_id>=i.club_count-127){o.adjustment=i8(u8(o.adjustment)-1)}
 floor:=n.sb_f64(0x3fb999999999999a);if n.sb_compare(factor,floor)<0{factor=floor};if n.sb_compare(factor,n.sb_int(10))>0{factor=n.sb_int(10)}
 o.factor_bits=n.action_direction_double_bits(factor)
 command:=i.prefix.command;minute:=o.prefix.minute;adj:=o.adjustment
 // Each case retains the original RNG sites, byte arithmetic and ordering.
 switch command {
 case 42,43,44,45,46,47,48,49,50,95,96,97:
  scale,penalty,site:=6,4,u32(0x6e9c36)
  switch command{case 43:scale=14;penalty=3;site=0x6e9c88;case 44:scale=10;penalty=12;site=0x6e9cdc;case 45:scale=20;penalty=4;site=0x6e9d60;case 46:scale=6;penalty=1;site=0x6e9dd9;case 47:scale=10;penalty=9;site=0x6e9e77;case 48:scale=500;penalty=100;site=0x6e9fbf;case 49:scale=1000;penalty=200;site=0x6ea00e;case 50:scale=1000;penalty=60;site=0x6ea05f;case 95:scale=10;penalty=12;site=0x6e9eed;case 96:scale=20;penalty=25;site=0x6e9f3e;case 97:scale=2;penalty=25;site=0x6e9f71}
  value:=n.sb_mul(factor,n.sb_int(i32(scale)),p)
  if command==44&&n.sb_compare(value,n.sb_int(50))<=0{value=n.sb_int(50)}
  if command==47&&n.sb_compare(value,n.sb_int(100))<=0{value=n.sb_int(100)}
  event_put16(target[:],0x31,u16(choice_i16(target^,0x31))-u16(penalty));direction_alias(&o,&i,0)
  d,v:=direction_draw(&o,&i,table,n.sb_ftol(value),site);if !v{return {},false}
  success:=d!=0
  if command==46&&!success&&direction_role(source^,i.tactics)==1{d,v=direction_draw(&o,&i,table,100,0x6e9e04);if !v{return {},false};success=d!=0}
  if command==45&&success&&own_box{d,v=direction_draw(&o,&i,table,18,0x6e9d81);if !v{return {},false};success=d==0}
  if success {
   // 005C6710 has no writes or RNG: its only effect here is adjustment-1.
   // An unsuccessful action, or a command without that term, needs no graph.
   if context_unknown&&command!=42&&command!=43{o.prefix.boundary=0x006E9B8A;return o,true}
   o.value=1;if command==43{o.value=7}
   bound=i32(target[0x14]);add,kind:=1,u8(4);draw_site:=u32(0x6e9e1f)
   switch command{case 42:add=4;draw_site=0x6e9c51;case 43:add=3;draw_site=0x6e9ca3;case 44:bound+=20;add=9+int(adj);kind=10;draw_site=0x6e9cfa;case 45:add=4+int(adj);kind=7;draw_site=0x6e9d98;case 46:add=1+int(adj);case 47:add=9+int(adj);kind=5;draw_site=0x6e9e92;case 48:add=20+int(adj);kind=11;draw_site=0x6e9fda;case 49:bound+=10;add=20+int(adj);kind=11;draw_site=0x6ea02c;case 50:add=18+int(adj);kind=11;draw_site=0x6ea07a;case 95:bound+=7;add=3+int(adj);kind=5;draw_site=0x6e9f0b;case 96:bound+=20;add=9+int(adj);kind=5;draw_site=0x6e9e92;case 97:add=20+int(adj);kind=5;draw_site=0x6e9f8c}
   d,v=direction_draw(&o,&i,table,bound,draw_site);if !v{return {},false};o.outputs[1]+=u8(d+i32(add));o.outputs[0]=kind
   if (command==44||command==47||command==96)&&o.outputs[2]!=0{bonus:=0;if command==44{if i.staff5c==1{bonus=3}else if i.staff5c<6{bonus=2}else if i.staff5c<10{bonus=1}}else{if i.staff5c==1{bonus=5}else if i.staff5c<6{bonus=3}else if i.staff5c<10{bonus=1}};o.outputs[1]+=u8(bonus)}
  }
  resample:=success&&((command==42||command==46)&&minute<10||command==43&&minute<15)||command==45&&minute<6&&d!=0
  //45 shares the resample tail even when its box RNG suppressed the event.
  if command==45{resample=minute<6&&(success||own_box&&d!=0)}
  if resample{d,v=direction_draw(&o,&i,table,i32(i8(o.outputs[1])),0x6ea39c);if !v{return {},false};o.outputs[1]=u8(d)}
 case 1,12,19,21,33,34,35,36,41,56:
  amount,site:=150,u32(0x6ea298)
  switch command{case 1:amount=10000;site=0x6ea362;case 12:site=0x6ea1cd;case 19,33,34:amount=75;site=0x6ea0a8;case 35:site=0x6ea188;case 36:site=0x6ea214;case 41:amount=100;site=0x6ea316}
  value,div_ok:=n.sb_div(n.sb_int(i32(amount)),factor,p);if !div_ok{return {},false}
  d,v:=direction_draw(&o,&i,table,n.sb_ftol(value),site);if !v{return {},false};success:=d==0
  if (command==21||command==56)&&!success&&direction_role(source^,i.tactics)==1{d,v=direction_draw(&o,&i,table,5,0x6ea2c3);if !v{return {},false};success=d==0}
  if (command==19||command==33||command==34)&&!success&&i.argument4==108{bound=6;if o.outputs[2]!=0{bound=2};d,v=direction_draw(&o,&i,table,bound,0x6ea0cd);if !v{return {},false};success=d==0}
  if (command==19||command==33||command==34)&&success&&own_box{value,div_ok=n.sb_div(n.sb_int(18),factor,p);if !div_ok{return {},false};d,v=direction_draw(&o,&i,table,n.sb_ftol(value),0x6ea0fc);if !v{return {},false};success=d==0}
  if success {
   if context_unknown&&(command==19||command==33||command==34){
    if !defer_context_score{o.prefix.boundary=0x006E9B8A;return o,true}
    // These commands have no energy suffix. The context changes only the
    // byte score by -1; all writes and RNG remain common to both alternatives.
    o.score_unknown=true
   }
   o.value=1;if command==12{o.value=7}
   draw_site:=u32(0x6ea2de);switch command{case 1:draw_site=0x6ea379;case 12:draw_site=0x6ea1e8;case 19,33,34:draw_site=0x6ea117;case 35:draw_site=0x6ea1a1;case 36:draw_site=0x6ea22f;case 41:draw_site=0x6ea331}
   d,v=direction_draw(&o,&i,table,i32(target[0x14]),draw_site);if !v{return {},false}
   add,kind:=1,u8(4)
   switch command{case 19,33,34:second,valid:=direction_draw(&o,&i,table,5,0x6ea120);if !valid{return {},false};add=int(second)+int(adj);kind=7;case 41:add=2;kind=7}
   o.outputs[1]+=u8(d+i32(add));o.outputs[0]=kind
   if (command==19||command==33||command==34||command==36)&&o.outputs[2]!=0{bonus:=0;if command==36{if i.staff5c==1{bonus=3}else if i.staff5c<6{bonus=2}else if i.staff5c<10{bonus=1}}else{if i.staff5c==1{bonus=5}else if i.staff5c<6{bonus=3}else if i.staff5c<10{bonus=1}};o.outputs[1]+=u8(bonus)}
   if o.score_unknown{o.alternative_score=o.outputs[1]-1}
   if (command==1||command==41)&&minute<10||(command==21||command==56)&&minute<15{d,v=direction_draw(&o,&i,table,i32(i8(o.outputs[1])),0x6ea39c);if !v{return {},false};o.outputs[1]=u8(d)}
  }
 }
 if action_post_special(command) {
  energy,energy_ok:=n.action_direction_energy(choice_u32(source^,0x1a2),i8(o.outputs[1]),i.staff5d,p);if !energy_ok{return {},false}
  o.energy_called=true;event_put32(source[:],0x1a2,energy);direction_alias(&o,&i,1)
  loaded,loaded_ok:=n.action_direction_load(energy);if !loaded_ok{return {},false};bound=110-i32(i8(n.sb_ftol(loaded)))
  first,v:=direction_draw(&o,&i,table,bound,0x716573);if !v{return {},false};o.discipline_calls+=1
  if first<1{source[0xff]+=1;direction_alias(&o,&i,1);second,valid:=direction_draw(&o,&i,table,bound,0x716573);if !valid{return {},false};o.discipline_calls+=1;if second<1{event_put32(source[:],0x1a6,i.tokens[0]);direction_alias(&o,&i,1)}}
 }
 return o,true
}
