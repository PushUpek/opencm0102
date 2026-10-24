package records
// Resource byte formatter, up to3 string arguments, explicit record argument
// ordering. Braced grammar is rejected. No UTF-8 conversion is performed.
localization_translated_multi :: proc(record:Language_LDB_Result,args:[3][]u8,leading_spaces:u32=0,literal_braces:bool=false)->(out:[1024]u8,length:u32,ok:bool){
 for &b in out[:] {b=0xa5}
 if leading_spaces>8 {return out,0,false};for j in 0..<leading_spaces {out[j]=' '};length=leading_spaces
 count:=len(record.format)/3;if count<1||count>3||len(record.format)!=count*3 {return out,0,false}
 for j in 0..<count {if string(record.format[j*3:j*3+3])!="%s~" {return out,0,false}}
 for arg in args {if len(arg)>63 {return out,0,false};for c in arg {if c==0||c<32||c=='~'||c=='{'||c=='}'||c=='['||c==']' {return out,0,false}}}
 used:=0;for used<10&&record.args[used]!= -1 {used+=1};if used>count {return out,0,false}
 for j in used..<10 {if record.args[j]!= -1 {return out,0,false}}
 slot:=0
 for j:=0;j<len(record.translated);j+=1 {c:=record.translated[j]
  if c=='\\'&&j+1<len(record.translated)&&record.translated[j+1]=='n' {c='\n';j+=1}
  if c==8 {
   if slot>=used||record.args[slot]<0||record.args[slot]>=3 {return out,length,false};arg:=args[record.args[slot]];slot+=1
   if int(length)+len(arg)>=1024 {return out,length,false};copy(out[length:],arg);length+=u32(len(arg))
  }else{
   if !literal_braces&&(c=='{'||c=='}') {return out,length,false};if c=='%'&&j>0&&record.translated[j-1]=='%' {continue};if length>=1023 {return out,length,false};out[length]=c;length+=1
  }
 };if slot!=used {return out,length,false};out[length]=0;return out,length,true
}
