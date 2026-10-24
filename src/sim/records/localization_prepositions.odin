package records
// Bounded metadata100/100 inserts one space; paired byte FF bypasses
// grammar and copies the raw name. Only literal -1/255 FF encodings are
// accepted here. Other entity metadata and prefixes remain unsupported.
localization_prepositions :: proc(record:Language_LDB_Result,args:[3][]u8,metadata:[2]i32,leading_spaces:u32=0)->(out:[1024]u8,length:u32,ok:bool){
 raw_name:=(metadata[0]== -1||metadata[0]==255)&&(metadata[1]== -1||metadata[1]==255)
 if raw_name {return localization_raw_name_metadata(record,args,metadata,leading_spaces)}
 if (!raw_name&&(metadata[0]!=100||metadata[1]!=100))||(record.language_id!=2&&record.language_id!=4) {return out,0,false}
 text:[2048]u8;n:=0
 for j:=0;j<len(record.translated);j+=1 {
  c:=record.translated[j]
  if c=='{' {start:=j+1;j=start;for j<len(record.translated)&&record.translated[j]!='}' {j+=1};if j>=len(record.translated) {return out,0,false};prefix:=string(record.translated[start:j]);if !((record.language_id==2&&(prefix=="\xe0 la"||prefix=="la"))||(record.language_id==4&&prefix=="alla")) {return out,0,false};if raw_name {continue};c=' '
  }else if c=='}' {return out,0,false}
  if n>=len(text) {return out,0,false};text[n]=c;n+=1
 }
 translated:=record;translated.translated=text[:n]
 return localization_translated_multi(translated,args,leading_spaces)
}
