package records
Grammar_English_Result :: struct {text:[2048]u8,length:u32,non_null:bool}
// Language0 English and -1 default; ASCII and caller markers only.
grammar_english :: proc(word:[]u8,pre,post:string,language:i32)->(o:Grammar_English_Result,ok:bool){
 for &b in o.text[:] {b=0xa5}
 if len(word)>63||(language!=0&&language!= -1)||(pre!=""&&pre!="upper"&&pre!="an"&&pre!="An")||(post!=""&&post!="s"&&post!="S") {return o,false}
 for b in word {if b<32||b>126 {return o,false}}
 if language==0&&post!=""&&len(word)==0 {return o,true}
 prefix,suffix:string
 if language==0 {
  if pre=="an"||pre=="An" {vowel:=len(word)>0&&(word[0]=='A'||word[0]=='E'||word[0]=='I'||word[0]=='O'||word[0]=='U'||word[0]=='a'||word[0]=='e'||word[0]=='i'||word[0]=='o'||word[0]=='u');prefix=pre=="An"?(vowel?"An ":"A "):(vowel?"an ":"a ")}
  if post!="" {last:=word[len(word)-1];suffix=last=='s'||last=='S'?"'":"'s"}
 }
 copy(o.text[:],transmute([]u8)prefix);copy(o.text[len(prefix):],word)
 if language==0&&pre=="upper"&&len(word)>0 {b:=&o.text[len(prefix)];if b^>='a'&&b^<='z' {b^-=32}}
 copy(o.text[len(prefix)+len(word):],transmute([]u8)suffix);o.length=u32(len(prefix)+len(word)+len(suffix));o.text[o.length]=0;o.non_null=true
 return o,true
}
