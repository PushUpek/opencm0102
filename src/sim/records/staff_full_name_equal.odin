package records

Staff_Full_Name_Input :: struct {
 staff_present,session_present,current_human_present:bool,
 alias_table:u32,
 first,last,common,literal:[]u8,
}
Staff_Full_Name_Result :: struct {name:[500]u8,length:int,equal:bool}
//0053DBA0 mode1 and0084B8B0, no alias lookup when the selected raw table
//is NULL. A populated alias table is unknown, never an assumed missing alias.
staff_full_name_equal :: proc(input:Staff_Full_Name_Input)->(o:Staff_Full_Name_Result,ok:bool){
 i:=input;ok=true;if !i.staff_present{return}
 if i.session_present&&i.current_human_present&&i.alias_table!=0{return {},false}
 parts:[3][]u8;names:=[3][]u8{i.first,i.last,i.common}
 for name,j in names{
  if len(name)==0{continue};end:=-1
  for b,k in name{if b==0{end=k;break}}
  if end<0||end>255{return {},false};parts[j]=name[:end]
 }
 first,last,common:=parts[0],parts[1],parts[2]
 if len(common)>0{copy(o.name[:],common);o.length=len(common)
 }else if len(first)>0&&len(last)>0{
  if len(first)+len(last)+1>=len(o.name){return {},false}
  copy(o.name[:],first);o.name[len(first)]=' ';copy(o.name[len(first)+1:],last);o.length=len(first)+len(last)+1
 }else if len(last)>0{copy(o.name[:],last);o.length=len(last)
 }else{copy(o.name[:],first);o.length=len(first)}
 end:=-1;for b,j in i.literal{if b==0{end=j;break}}
 if end<0{return {},false}
 if end!=o.length{return};o.equal=true
 for j in 0..<end{if o.name[j]!=i.literal[j]{o.equal=false;break}}
 return
}
