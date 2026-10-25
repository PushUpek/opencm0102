package geometry
import r "../random"

Commentary_Filter_Input :: struct {
 incoming,previous:[14]u8,
 match_present:bool,match_side:u8,x,y:i8,write_index,history_count:i16,
 random:r.State,precision:r.Precision,
}
Commentary_Filter_Result :: struct {incoming,previous:[14]u8,value:i16,random:r.State,draws:r.Draw_Trace}

// Exact 006CB960 helper used by 007103E0: two disjoint pitch bands.
commentary_gate_006cb960 :: proc(a, b, c: i8) -> bool {
	if a == 1 {
		return b > 1 && b < 7 && c > 9 && c < 12
	}
	return b > 1 && b < 7 && c >= 0 && c < 2
}

@(private)
commentary_filter_draw :: proc(o:^Commentary_Filter_Result,table:[]i32,p:r.Precision,bound:i32,site:u32)->(i32,bool){return r.bounded_traced(&o.random,table,bound,p,&o.draws,site)}
@(private)
commentary_replace :: proc(o:^Commentary_Filter_Result,value:i16,full:=true){
 if full{copy(o.incoming[5:13],o.previous[5:13])}else{copy(o.incoming[5:7],o.previous[5:7]);copy(o.incoming[9:13],o.previous[9:13])};o.value=value
}
// 006D60B0; pure geometry dependencies006D58F0/006CB960 read raw coordinates.
commentary_filter :: proc(input:Commentary_Filter_Input,table:[]i32)->(o:Commentary_Filter_Result,ok:bool){
 i:=input
 if !r.valid(i.random,table,i.precision){return {},false}
 o.incoming=i.incoming;o.previous=i.previous;o.random=i.random;ok=true
 if i.write_index==i.history_count{return}
 n:=commentary_word(i.incoming[:],0);p:=commentary_word(i.previous[:],0)
 if !i.match_present&&n==0x1f6f{return {},false}
 same:=i.incoming[5]==i.previous[5]&&i.incoming[6]==i.previous[6]
 box:=i8(0);if i.match_present&&i.x>=2&&i.x<=6{if i.y>=0&&i.y<=1{box=1}else if i.y>=10&&i.y<=11{box= -1}}
 if n==0x1f6f&&i.match_present&&i.incoming[6]==i.match_side{o.value=0x21bb;return}
 if n==0x1f92&&(p==0x1f6c||p==0x1f6e){o.value=-8092;return}
 if p==0x1f7d&&i.incoming[6]!=i.previous[6]&&n==0x1f46{o.value=-8605;return}
 if ((n>0x1f86&&n<0x1fbe)||(n==0x1f5f&&box!=0))&&p==0x1f7e {
  commentary_put(o.previous[:],0,0x219c);d,v:=commentary_filter_draw(&o,table,i.precision,2,0x6d61fd);if !v{return {},false};commentary_put(o.previous[:],2,i16(d));return
 }
 if n>0x1f86&&n<0x1fbe&&p==0x1f40{commentary_put(o.previous[:],0,0x219b);return}
 // Most replacement families either return immediately or jump to the common tail.
 common:=false
 switch p {
 case 0x1f44:if n==0x1f43{commentary_replace(&o,0x213f);return};common=true
 case 0x1f69:
  if n==0x1f9d{d,v:=commentary_filter_draw(&o,table,i.precision,3,0x6d628f);if !v{return {},false};if d==0{o.value=0x2198};return};common=true
 case 0x2111,0x210f,0x1fe6,0x1fe7:
  if n==0x1f46&&same{value:=i16(0x2142);if p==0x2111{value=0x2140}else if p==0x210f{value=0x2141};commentary_replace(&o,value);return};if n==0x1f46{return};common=true
 case 0x1f41:if n==0x1f46{commentary_replace(&o,n);return};common=true
 case 0x2113:
  if n>=0x1f86&&n<=0x1fbe{d,v:=commentary_filter_draw(&o,table,i.precision,3,0x6d6542);if !v{return {},false};if d==0&&same{commentary_replace(&o,n);return}}
  if n==0x1f62||n==0x2150{o.value=-8531;return};common=true
 case 0x1f47:
  if n==0x1f44||n==0x1f43{if same{commentary_replace(&o,n)};return}
  if (n==0x1f45||n==0x20de)&&same{commentary_replace(&o,n);return};common=true
 case 0x1f4d:
  if n==0x1f4a{d,v:=commentary_filter_draw(&o,table,i.precision,2,0x6d6653);if !v{return {},false};if d!=0&&same&&((i.incoming[7]==i.previous[7]&&i.incoming[8]==i.previous[8])||i.previous[7]==255||i.incoming[7]==255){commentary_replace(&o,0x1f4a)};return};common=true
 case 0x1f43:
  if n==0x1f9d{d,v:=commentary_filter_draw(&o,table,i.precision,2,0x6d66f6);if !v{return {},false};if d!=0{commentary_replace(&o,p)};return};common=true
 case 0x1f5d:if n==0x1f6f{commentary_replace(&o,0x2143);return};common=true
 case 0x1f60:if n==0x1f6f{commentary_replace(&o,n);return};common=true
 case 0x1f46:if n==0x1f70{commentary_replace(&o,n);return};common=true
 case 0x1f84,0x1f85:
  if n==0x1f75{site:=u32(0x6d68b8);if p==0x1f85{site=0x6d6908};d,v:=commentary_filter_draw(&o,table,i.precision,3,site);if !v{return {},false};if d!=0{commentary_replace(&o,p==0x1f84?0x2144:0x2145)};return};common=true
 case 0x1f80:
  if n==0x1f46{d,v:=commentary_filter_draw(&o,table,i.precision,2,0x6d6958);if !v{return {},false};if d!=0&&i.incoming[6]!=i.previous[6]{o.incoming[7]=i.incoming[5];o.incoming[8]=i.incoming[6];commentary_replace(&o,0x2146,false)}else{commentary_replace(&o,p)};return};common=true
 case 0x2148,0x214a,0x214c:if n==0x1f60||n==0x1f5f{commentary_replace(&o,p+1);return};common=true
 case 0x214f:if n==0x1f92{commentary_replace(&o,p);return};common=true
 case 0x1f40:if n==0x1f9d{commentary_replace(&o,n);return};common=true
 case 0x1f55:if n==0x1f40{o.value=-8530;return};common=true
 }
 if !common {
  if (p==0x213e||p==0x1f71)&&n==0x1f46&&same{commentary_replace(&o,n);return}
  if p==0x213e&&n==0x1f41{commentary_replace(&o,p);return}
  if p>=0x2021&&p<=0x20d0&&(n==0x1f46||n==0x213e||n==0x1f60||n==0x1f5f)&&i.incoming[6]!=i.previous[6]&&((box==1&&i.previous[6]==0)||(box== -1&&i.previous[6]==1)){o.value=-8568;return}
  if p==0x1f6f {
   if n==0x1f46&&i.incoming[6]!=i.previous[6]&&box!=0{o.incoming[7]=i.incoming[5];o.incoming[8]=i.incoming[6];copy(o.incoming[5:7],o.previous[5:7]);o.value=0x2177};return
  }
  if (p==0x1f62||p==0x1f63||p==0x2150)&&n==0x1f46&&same{commentary_replace(&o,p);return}
  if p>=0x2021&&p<=0x20d0&&n==0x1f46&&i.previous[7]==i.incoming[5]&&i.previous[8]==i.incoming[6]{commentary_replace(&o,p);return}
  if (p==0x1f5e||p==0x213e)&&n==0x1f46{d,v:=commentary_filter_draw(&o,table,i.precision,5,0x6d69af);if !v{return {},false};if d!=0&&i.previous[6]==i.incoming[6]&&i.previous[5]!=i.incoming[5]{o.incoming[7]=i.incoming[5];o.incoming[8]=i.incoming[6];commentary_replace(&o,0x2147,false);return}}
  if p>=0x2021&&p<=0x20d0 {
   a,b:=i32(choice_u32_from_slice(i.incoming[:],9)),i32(choice_u32_from_slice(i.previous[:],9))
   if n>=0x2021&&n<=0x20d0&&a>=1&&a<=20&&b>=1&&b<=20&&i.incoming[5]==i.previous[7]&&i.previous[5]==i.incoming[7]{commentary_replace(&o,0x214e);return}
   if n==0x1f47&&b>=1&&b<=20{d,v:=commentary_filter_draw(&o,table,i.precision,22-b,0x6d6b62);if !v{return {},false};if d!=0&&i.previous[7]==i.incoming[5]&&i.previous[8]==i.incoming[6]{commentary_replace(&o,p);return}}
  }
  if (p==0x213e||p==0x1f71||p==0x1f72)&&n==0x1f75{commentary_replace(&o,0x2151);return}
  if p==0x2021&&(n==0x1f62||n==0x1f63||n==0x2150){o.value=-8531;return}
  if p>=0x2021&&p<=0x20d0&&n==0x1f70&&i.previous[6]==i.incoming[6]{o.value=-8535;return}
 }
 // Shared tail006D6CDE, preserving side/player conditions and RNG order.
 if n>=0x2076&&n<=0x20d0&&p==0x2113{if same{o.value=-8537};return}
 if (p==0x215b||p==0x215c||p==0x215a||p==0x215e||p==0x215f||p==0x215d)&&n==0x1f70{o.value=-8535;return}
 if p==0x1f70{if n==0x1f76&&i.previous[6]!=i.incoming[6]{commentary_replace(&o,0x2165)};return}
 if p==0x2150{if n==0x1f75{commentary_replace(&o,0x2151)};return}
 flight_p:=p==0x1f4b||p==0x1f4c||p>=0x1f4e&&p<=0x1f53
 flight_n:=n==0x1f4b||n==0x1f4c||n>=0x1f4e&&n<=0x1f53
 if flight_p&&flight_n{d,v:=commentary_filter_draw(&o,table,i.precision,2,0x6d6e58);if !v{return {},false};if d!=0{o.value=-8553;return}}
 if p==0x216e{if n==0x1f44&&same{o.value=p};return}
 if (p==0x1f80||p==0x2131||p==0x2130)&&n==0x1f46{commentary_replace(&o,p);return}
 if (p==0x1f73||p>=0x20b9&&p<=0x20c4||p==0x20d0||p==0x1f80)&&(n==0x1f46||n==0x1f47){commentary_replace(&o,p);return}
 return
}

Commentary_Weather_Input :: struct {code:i16,weather:u32,pitch:u8,random:r.State,precision:r.Precision}
Commentary_Weather_Result :: struct {code:i16,random:r.State,draws:r.Draw_Trace}
commentary_weather :: proc(i:Commentary_Weather_Input,table:[]i32)->(o:Commentary_Weather_Result,ok:bool){
 if !r.valid(i.random,table,i.precision){return {},false};o.code=i.code;o.random=i.random
 d,v:=r.bounded_traced(&o.random,table,3,i.precision,&o.draws,0x6d5d8a);if !v{return {},false};if d!=0{return o,true}
 code:=i.code
 switch i.pitch {
 case 1,2,8:
  switch code{case 0x216f:o.code=0x2199;case 0x2150:o.code=0x2197;case 0x2112:o.code=0x2195;case 0x1fee:o.code=0x218d}
  if o.code!=code{return o,true}
  if i.pitch==1{switch code{case 0x1f49:o.code=0x2182;case 0x205a:o.code=0x2190;case 0x205b:o.code=0x2191;case 0x2079:o.code=0x2192}}
  if i.pitch==2{switch code{case 0x1fe6:o.code=0x2193;case 0x1f48:o.code=0x2181;case 0x1f41:o.code=0x2180;case 0x1f44:o.code=0x2187;case 0x1f86:o.code=0x2189;case 0x1fa2:o.code=0x218a}}
  if i.pitch==8{switch code{case 0x1fe6:o.code=0x2193;case 0x205a:o.code=0x218e;case 0x205b:o.code=0x218f;case 0x1f4b:o.code=0x2183;case 0x1f41:o.code=0x2184;case 0x1f4a:o.code=0x2188}}
 case 16:if code==0x1f48{o.code=0x2185}
 case 32:
  d,valid:=r.bounded_traced(&o.random,table,3,i.precision,&o.draws,0x6d5fcf);if !valid{return {},false}
  if d==0{switch code{case 0x216f:o.code=0x2199;case 0x1fee:o.code=0x218d;case 0x1f42:o.code=0x217c;case 0x1f4b:o.code=0x217d;case 0x1f48:o.code=0x2186}}
 }
 if o.code!=code{return o,true}
 weather:=u8(i.weather)
 if weather==2||weather==3||weather==4{switch code{case 0x2112:o.code=0x2196;case 0x1fa6:o.code=0x2194;case 0x1f8b:o.code=0x218b;case 0x1fbf:o.code=0x218c;case 0x211f:o.code=0x217f}}
 if o.code!=code{return o,true}
 temp:=u8(i.weather>>8);if (temp==3||temp==4||temp==5)&&code==0x1f4b{o.code=0x217e}
 return o,true
}
