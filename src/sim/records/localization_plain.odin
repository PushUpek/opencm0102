package records
// Six fixed English fallback templates. Grammatical braces, translated language
// resources, name lookup and GUI construction are outside this contract.
localization_plain_3013 :: proc(key:u32,name:[]u8)->(out:[1024]u8,ok:bool){
 for &b in out[:] {b=0xa5}
 if len(name)>63 {return out,false}
 for c in name {if c<32||c>126||c=='{'||c=='}'||c=='['||c==']' {return out,false}}
 suffix:string
 switch key {
 case 0x988170:suffix=" goes AWOL"
 case 0x9881a0:suffix=" in transfer row"
 case 0x9881d4:suffix=" misses training"
 case 0x988208:suffix=" fails to return from leave"
 case 0x988248:suffix=" decided to report for training today and indicated a willingness to play for the club again.\n\nUnfortunately his return has caused some unrest among his team-mates."
 case 0x9884cc:suffix=" has failed to return for training after his leave of absence.\n\nHis agent has contacted the club and indicated that the player has no intention of returning in the immediate future."
 case:return out,false
 }
 copy(out[:],name);copy(out[len(name):],transmute([]u8)suffix);out[len(name)+len(suffix)]=0
 return out,true
}
