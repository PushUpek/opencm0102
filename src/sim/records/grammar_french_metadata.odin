package records
// Original French6701F0 article branches671DF1..67297C, empty suffix.
// Metadata is a raw byte, not an inferred gender/entity category. Other
// prefixes, suffixes, entity lookup and the GUI are outside this contract.
grammar_french_metadata :: proc(word:[]u8,pre:string,metadata:[2]i32)->(o:Grammar_English_Result,ok:bool){
 for &b in o.text {b=0xa5}
 if len(word)>63||(pre!="la"&&pre!="le"&&pre!="La") {return o,false}
 for b in word {if b<32||b>126 {return o,false}}
 prefixes:=[6]string{"","la ","le ","les ","l'","l'"}
 if pre=="La" {prefixes={"","La ","Le ","Les ","L'","L'"}}
 key:=u8(metadata[0]);prefix:=" ";if key<=5 {prefix=prefixes[key]}
 copy(o.text[:],transmute([]u8)prefix);copy(o.text[len(prefix):],word)
 o.length=u32(len(prefix)+len(word));o.text[o.length]=0;o.non_null=true
 return o,true
}
