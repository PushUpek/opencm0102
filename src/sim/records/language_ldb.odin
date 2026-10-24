package records
Language_LDB_Result :: struct {english,format,translated:[]u8,args:[10]i32,index,language_id:u32}
ldb_word :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
ldb_z :: proc(b:[]u8)->(text:[]u8,ok:bool){for value,j in b {if value==0 {return b[:j],true}};return nil,false}
// Exact file-mode key normalization: input strips braces/spaces and unescapes
// newline/quote; stored English strips spaces and unescapes newline only.
ldb_key :: proc(text:[]u8,input:bool)->(out:[2048]u8,n:int,ok:bool){
 for j:=0;j<len(text);j+=1 {c:=text[j];if c==' '||(input&&(c=='{'||c=='}')) {continue}
  if c=='\\'&&j+1<len(text) {if text[j+1]=='n' {c='\n';j+=1} else if input&&text[j+1]=='"' {c='"';j+=1}}
  if n>=2047||c==0 {return out,n,false};out[n]=c;n+=1
 };return out,n,true
}
language_ldb_lookup :: proc(data,key:[]u8,ordinal:u32)->(out:Language_LDB_Result,found,valid:bool){
 if len(data)<12||ldb_word(data)!=1 {return out,false,false}
 count,languages:=ldb_word(data[4:]),ldb_word(data[8:]);if count>1000000||languages<2||languages>32||ordinal==0||ordinal>=languages {return out,false,false}
 header:=12+int(languages)*4;stride:=2078+(int(languages)-1)*2088
 if len(data)!=header+int(count)*stride {return out,false,false}
 wanted,wn,wok:=ldb_key(key,true);if !wok {return out,false,false}
 for index in 0..<int(count) {
  start:=header+index*stride;english,eok:=ldb_z(data[start:start+2048]);if !eok {return out,false,false}
  actual,an,aok:=ldb_key(english,false);if !aok {return out,false,false};if an!=wn {continue};equal:=true;for j in 0..<wn {if wanted[j]!=actual[j] {equal=false;break}};if !equal {continue}
  format,fok:=ldb_z(data[start+2048:start+2078]);if !fok {return out,false,false}
  offset:=start+2078+(int(ordinal)-1)*2088;translated,tok:=ldb_z(data[offset:offset+2048]);if !tok {return out,false,false}
  out.english=english;out.format=format;out.translated=translated;out.index=u32(index);out.language_id=ldb_word(data[12+int(ordinal)*4:])
  for &arg,j in out.args {arg=i32(ldb_word(data[offset+2048+j*4:]))}
  return out,true,true
 };return out,false,true
}
// Plain one-argument translated headlines only; no grammatical markers or
// character recoding. Bytes are preserved exactly from the resource.
localization_translated_headline :: proc(record:Language_LDB_Result,name:[]u8)->(out:[1024]u8,length:u32,ok:bool){
 for &b in out[:] {b=0xa5};if len(name)>63||string(record.format)!="%s~"||record.args[0]!=0 {return out,0,false}
 for j in 1..<10 {if record.args[j]!= -1 {return out,0,false}}
 for c in name {if c==0||c=='~'||c=='{'||c=='}'||c=='['||c==']' {return out,0,false}}
 for j:=0;j<len(record.translated);j+=1 {c:=record.translated[j]
  if c=='\\'&&j+1<len(record.translated)&&record.translated[j+1]=='n' {c='\n';j+=1}
  if c==8 {if int(length)+len(name)>=1024 {return out,length,false};copy(out[length:],name);length+=u32(len(name))}
  else {if c=='{'||c=='}' {return out,length,false};if c=='%'&&j>0&&record.translated[j-1]=='%' {continue};if length>=1023 {return out,length,false};out[length]=c;length+=1}
 };out[length]=0;return out,length,true
}
