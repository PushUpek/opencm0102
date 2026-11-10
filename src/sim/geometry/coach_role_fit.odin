package geometry
import records "../records"

// 006E3076..006E3623, after the player's actual role has been queried.
// This is the position component, not the complete006E2F20 rating.
Coach_Role_Fit_Input :: struct {
 attributes:[70]u8,
 role,other_role,actual_role:u16,
 policy:u32,
}

// Compatibility name for the raw player-record helper.
coach_actual_role :: records.player_actual_role

coach_role_fit :: proc(input:Coach_Role_Fit_Input)->(i32,bool) {
 a:=input.attributes
 // Original table indices come from signed bytes. Reject values outside
 // the known immutable21-entry table instead of reading adjacent data.
 for j in 0xF..=0x1A{if a[j]>20{return 0,false}}
 primary:i32=0;if input.actual_role==0{primary= -100}
 secondary:i32=0
 has_other:=input.other_role!=0&&input.other_role!=input.role
 if input.policy&0x400!=0{primary+=100}else{
  primary+=coach_role_position(a,input.role,input.actual_role,true)
  if has_other{secondary=coach_role_position(a,input.other_role,input.actual_role,false)}
 }
 if input.policy&0x200!=0{return primary+100,true}
 primary+=coach_role_side(a,input.role)
 if has_other{
  secondary+=coach_role_side(a,input.other_role)
  primary=(primary*2+secondary)/3
 }
 return primary,true
}

@(private)
coach_role_position :: proc(a:[70]u8,role,actual:u16,primary:bool)->i32 {
 weights:=[21]i32{-150,-124,-107,-84,-60,-50,-40,-30,-20,-10,0,10,20,30,40,50,60,70,80,90,100}
 if role&1!=0{return i32(a[0xF])*i32(a[0xF])-300}
 if actual&1!=0{return -200}
 index:int
 switch {
 case role&2!=0:index=int(a[0x10])
 case role&4!=0:index=int(a[0x11])
 case primary&&role==8:index=max(int(a[0x16]),int(a[0x11]),int(a[0x12]),int(a[0x13]))
 case role&8!=0:
  index=int(a[0x12]);if role&0x880!=0{index=int(a[0x16])}
 case role&0x10!=0:
  if primary&&role&0x880!=0{index=max(int(a[0x14]),int(a[0x13]))
  }else if primary&&role==0x10{index=max(int(a[0x14]),int(a[0x12]),int(a[0x13]))
  }else{index=max(int(a[0x14])-5,int(a[0x13]),int(a[0x12])-5)}
 case role&0x20!=0:
  index=int(a[0x14])
  if role&0x880==0{
   // x87 computes max(AM,(AM+free-role)/2), then CRT truncates.
   // All operands0..20 and halves are exact in PC24/53/64.
   index=max(index,(index+int(a[0x1A]))/2)
  }
 case role&0x40!=0:index=int(a[0x15])
 case:return 100
 }
 return weights[index]
}

@(private)
coach_role_side :: proc(a:[70]u8,role:u16)->i32 {
 switch {
 case role&0x1000!=0:return (i32(a[0x1A])-10)*10
 case role&0x80!=0:return (i32(a[0x18])-10)*10
 case role&0x100!=0:return i32(i8(a[0x30]))+(max(i32(a[0x18])/2,i32(a[0x19]))*5-60)*2
 case role&0x200!=0:return (i32(a[0x19])-10)*10
 case role&0x400!=0:return i32(i8(a[0x3B]))+(max(i32(a[0x17])/2,i32(a[0x19]))*5-60)*2
 case role&0x800!=0:return (i32(a[0x17])-10)*10
 }
 return 100
}
