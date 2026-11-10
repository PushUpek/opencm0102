package geometry

Coach_Assignment_Input :: struct {
 count,positions:int,
 valid:[20]bool,
 ratings:[20][20]i32,
 rating_context:rawptr,
 rating_observer:proc(ctx:rawptr,candidate,column:int)->bool,
}
Coach_Assignment_Result :: struct {selected:[20]int,returned:u32}
// 006E2000, candidate count >= position count, no reserve recursion.
// Ratings must be computed by006E2F20 for each candidate/position; this
// module computes only the original assignment and swap permutation.
coach_assignment :: proc(i:Coach_Assignment_Input)->(o:Coach_Assignment_Result,ok:bool){
 if i.count<0||i.count>20||i.positions<0||i.positions>20||i.count<i.positions{return {},false}
 for &v in o.selected{v= -1}
 if i.count==0||i.positions==0{return o,true}
 valid_count:=0;for j in 0..<i.count{if i.valid[j]{valid_count+=1}}
 if valid_count<i.positions{return {},false}
 used:[20]i32;duplicates:=0
 for col in 0..<i.positions{
  best:=-1;score:=i32(0)
  for j in 0..<i.count{if !i.valid[j]{continue};v,call_ok:=coach_assignment_score(i,j,col);if !call_ok{return {},false};if best<0||v>score{best=j;score=v}}
  o.selected[col]=best
  if best>=0{used[best]+=1;if used[best]>1{duplicates+=1}}
 }
 difference:=i32(10000)
 for iteration:=0;duplicates>0&&iteration<10000;iteration+=1{
  for candidate in 0..<i.count{
   replacement,best_col,best_index:=-1,-1,-1
   for col in 0..<i.positions{
    if !i.valid[candidate]||used[candidate]<2{break}
    if o.selected[col]!=candidate{continue}
    score,call_ok:=coach_assignment_score(i,candidate,col);if !call_ok{return {},false};alternative:=-1;alternative_score:=i32(0)
    for j in 0..<i.count{
     if !i.valid[j]||j==candidate{continue};value,value_ok:=coach_assignment_score(i,j,col);if !value_ok{return {},false}
     if alternative>=0&&value<=alternative_score{continue}
     if score<=value&&used[j]!=0{continue}
     alternative=j;alternative_score=value
    }
    if alternative<0{return {},false}
    if replacement<0||score-alternative_score<difference{
     best_col=col;replacement=alternative;difference=i32(i16(u16(score)-u16(alternative_score)));best_index=alternative
    }
   }
   if replacement>=0{
    used[best_index]+=1;if used[best_index]>1{duplicates+=1}
    o.selected[best_col]=replacement;duplicates-=1;used[candidate]-=1
   }
  }
 }
 for pass in 0..<100{
  changed:=false
  for left in 0..<i.positions{
   if changed{break};p:=o.selected[left];if p<0||!i.valid[p]{continue}
   score,score_ok:=coach_assignment_score(i,p,left);if !score_ok{return {},false}
   for right in left+1..<i.positions{
    q:=o.selected[right];if q<0||!i.valid[q]{continue}
    // The original evaluates the right addend (q,left) before (p,right).
    second,second_ok:=coach_assignment_score(i,q,left);if !second_ok{return {},false}
    first,first_ok:=coach_assignment_score(i,p,right);if !first_ok{return {},false}
    crossed:=transmute(i32)(transmute(u32)first+transmute(u32)second)
    third,third_ok:=coach_assignment_score(i,q,right);if !third_ok{return {},false}
    current:=transmute(i32)(transmute(u32)third+transmute(u32)score)
    if crossed>current{o.selected[left],o.selected[right]=q,p;changed=true;break}
   }
  }
  if !changed{break}
 }
 o.returned=1;return o,true
}

@(private)
coach_assignment_score :: proc(i:Coach_Assignment_Input,candidate,column:int)->(i32,bool){
 if i.rating_observer!=nil&&!i.rating_observer(i.rating_context,candidate,column){return 0,false}
 return i.ratings[candidate][column],true
}
