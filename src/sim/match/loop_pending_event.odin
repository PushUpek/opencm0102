package match
import r "../random"

// 006BBA80: resolve the commentary slot that 00713CAA hands to 00702050.
// The slot is skipped when it is empty or its pointer is null; it stays when
// the pending player is on the current match side or the slot position lies in
// the target box (type 8 skips that box test). Otherwise the hold expires on a
// 1-in-200 roll, which is the only RNG this function consumes.
loop_pending_event :: proc(s:^Match_State,table:[]i32) -> (code:u8, ok:bool) {
 a:=s.fixture.arena[:]
 if a[0x475A]==0 {return 1,true}
 pending,known:=loop_record(a,read_u32(a,0x4761),0x28);if !known {return 1,true}
 if pending[0x27]==a[0x8EAE] {return 2,true}
 if a[0x475A]!=8 {
  y:=i8(a[0x475C]);x:=i8(a[0x475B])
  if a[0x8EAE]==0 {
   if x>1&&x<7&&y>9&&y<12 {return 2,true}
  }else{
   if x>1&&x<7&&y> -1&&y<2 {return 2,true}
  }
 }
 draw,drawn:=r.bounded(&s.model.random,table,200,s.model.precision);if !drawn {return 0,false}
 if draw==0 {return 2,true}
 put_u16(a,0x475F,0xFFFF)
 put_u32(a,0x4761,0)
 put_u32(a,0x4765,0)
 a[0x4769]=0
 a[0x475A]=0
 a[0x475B]=0xFF;a[0x475C]=0xFF;a[0x475D]=0xFF;a[0x475E]=0xFF
 return 1,true
}
