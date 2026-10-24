package records
// English/default expansion of all17 current3013 keys, with up to3 string
// arguments. Native grammatical braces bind to the adjacent placeholder.
localization_english_multi :: proc(key:u32,args:[3][]u8,language:i32)->(out:[1024]u8,length,returned_offset:u32,ok:bool){
 for &b in out[:] {b=0xa5};if language!=0&&language!= -1 {return out,0,0,false}
 template,valid:=localization_3013_template(key);if !valid {return out,0,0,false}
 for arg in args {if len(arg)==0||len(arg)>63 {return out,0,0,false};for c in arg {if c<32||c>126||c=='{'||c=='}'||c=='['||c==']'||c=='~'||c=='\\' {return out,0,0,false}}}
 t:=transmute([]u8)template
 // The original first writes a sprintf result retaining nonempty markers,
 // then rewrites grammar in place. Bytes beyond the final NUL retain that
 // first pass, rather than reverting to the caller's fill pattern.
 initial,ai:=0,0
 for j:=0;j<len(t); {
  if t[j]=='{'&&j+1<len(t)&&t[j+1]=='}' {j+=2;continue}
  if j+3<=len(t)&&t[j]=='<'&&t[j+1]=='%'&&t[j+2]=='s' {
   for j<len(t)&&t[j]!='>' {j+=1};if j>=len(t)||ai>=3||initial+len(args[ai])>=1024 {return out,0,0,false};j+=1;copy(out[initial:],args[ai]);initial+=len(args[ai]);ai+=1
  }else{
   c:=t[j];j+=1;if c=='\\'&&j<len(t)&&t[j]=='n' {c='\n';j+=1};if initial>=1023 {return out,0,0,false};out[initial]=c;initial+=1
  }
 };out[initial]=0
 argument:=0
 for j:=0;j<len(t); {
  pre,post:string
  if t[j]=='{' {start:=j+1;j=start;for j<len(t)&&t[j]!='}' {j+=1};if j>=len(t) {return out,length,0,false};pre=string(t[start:j]);j+=1}
  if j+3<=len(t)&&t[j]=='<'&&t[j+1]=='%'&&t[j+2]=='s' {
   for j<len(t)&&t[j]!='>' {j+=1};if j>=len(t)||argument>=3 {return out,length,0,false};j+=1
   if j<len(t)&&t[j]=='{' {start:=j+1;j=start;for j<len(t)&&t[j]!='}' {j+=1};if j>=len(t) {return out,length,0,false};post=string(t[start:j]);j+=1}
   formatted,gok:=grammar_english(args[argument],pre,post,language);if !gok||!formatted.non_null||length+formatted.length>=1024 {return out,length,0,false};copy(out[length:],formatted.text[:formatted.length]);length+=formatted.length;argument+=1
  }else{
   if len(pre)!=0||j>=len(t)||length>=1023 {return out,length,0,false};c:=t[j];j+=1
   if c=='\\'&&j<len(t) {if t[j]=='n' {c='\n';j+=1}else if t[j]=='"' {c='"';j+=1}}
   out[length]=c;length+=1
  }
 };out[length]=0;for returned_offset<u32(len(t))&&t[returned_offset]==' ' {returned_offset+=1};return out,length,returned_offset,true
}
