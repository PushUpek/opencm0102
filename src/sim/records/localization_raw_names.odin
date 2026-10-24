package records
// Original66F6F3 FF/FF bypass. Metadata is explicit; no gender or entity
// meaning is inferred. Only9 known LDB language IDs and string records.
localization_raw_name_metadata :: proc(record:Language_LDB_Result,args:[3][]u8,metadata:[2]i32,leading_spaces:u32=0)->(out:[1024]u8,length:u32,ok:bool){
 if record.language_id<2||record.language_id>10 {return out,0,false}
 for value in metadata {if value!= -1&&value!=255 {return out,0,false}}
 text:[2048]u8;length_text:=0
 for j:=0;j<len(record.translated);j+=1 {
  value:=record.translated[j]
  if value=='{'&&j>0&&record.translated[j-1]==8 {
   // FF/FF jumps over the suffix parser: braces immediately after the
   // placeholder reach the literal-copy path of this same iteration.
   for {if length_text>=len(text)||j>=len(record.translated) {return out,0,false};text[length_text]=record.translated[j];length_text+=1;if record.translated[j]=='}' {break};j+=1};continue
  }
  if value=='{' {
   j+=1
   for j<len(record.translated)&&record.translated[j]!='}' {if record.translated[j]=='{' {return out,0,false};j+=1}
   if j>=len(record.translated) {return out,0,false};continue
  }
  if value=='}'||length_text>=len(text) {return out,0,false}
  text[length_text]=value;length_text+=1
 }
 translated:=record;translated.translated=text[:length_text]
 return localization_translated_multi(translated,args,leading_spaces,true)
}
