package records
// Choice of original localization key and hyperlink targets. Name resolution,
// localization expansion and GUI allocation are external boundaries.
Render_3013_Input :: struct {body:bool,player:u32,kind,days,nation:i32,manager:u32,hide_second,player_exists:bool}
Render_3013_Plan :: struct {name_style,player,template_key,text_calls,lookup_calls,link_count:u32,links:[3][2]u32,second_club,first_club:u32}
render_3013_plan :: proc(i:Render_3013_Input)->(o:Render_3013_Plan,ok:bool){
 if i.player>5||i.manager>3 {return o,false}
 o.name_style=i.body?1:5;o.player=i.player;o.text_calls=1;o.lookup_calls=1;o.first_club=1;o.second_club=i.hide_second?0xffff_ffff:2
 if !i.body {
  switch i.kind {
  case 0:o.template_key=0x98811c
  case 1:o.template_key=i.player%3==0?0x9881d4:0x988170
  case 2:o.template_key=i.player%3==0?0x9881a0:i.player%3==1?0x9881d4:0x988170
  case 4:o.template_key=0x988208
  }
 } else if i.manager==2 {
  switch i.kind {
  case 0:o.template_key=0x988248
  case 1:o.template_key=0x988310
  case 2:o.template_key=0x9883e0
  case 4:o.template_key=i.days<7?0x988698:i.nation== -1?0x9884cc:0x9885a4
  }
 } else {
  switch i.kind {
  case 0:o.template_key=0x9887bc
  case 1:o.template_key=0x9888b4
  case 2:o.template_key=0x988990
  case 4:o.template_key=i.days<7?0x988ccc:i.nation== -1?0x988a88:0x988b9c
  }
 }
 add :: proc(o:^Render_3013_Plan,kind,id:u32){o.links[o.link_count]={kind,id};o.link_count+=1}
 if i.player_exists {add(&o,0x7da,i.player)}
 if i.body&&!i.hide_second {add(&o,0x7d5,2)}
 add(&o,0x7d5,1)
 return o,true
}
