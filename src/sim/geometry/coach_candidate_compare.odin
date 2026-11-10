package geometry
import n "../numeric"

Coach_Candidate :: struct {
 present,aux_present:bool,
 slot:i8,
 role:u16,
 goalkeeper:i8,
 performance:i16,
 energy_bits:u32,
}
// Original006E0FE0. Deliberately preserves its asymmetric early returns,
// including compare(-2,-2)=-1. No host sort ordering is substituted.
coach_candidate_compare :: proc(left,right:Coach_Candidate,pc:n.Precision)->(i32,bool) {
 if !left.present||!left.aux_present{return 1,true}
 if !right.present||!right.aux_present{return -1,true}
 if left.slot== -2{return -1,true}
 if right.slot== -2{return 1,true}
 if left.role==1&&left.goalkeeper<20{return -1,true}
 if right.role==1&&right.goalkeeper<20{return 1,true}
 le,lok:=n.sb_f32(left.energy_bits);re,rok:=n.sb_f32(right.energy_bits);if !lok||!rok{return 0,false}
 // FTOL occurs after each separate x87 integer+binary32 addition.
 l:=n.sb_ftol(n.sb_add(n.sb_int(i32(left.performance)),le,pc))
 r:=n.sb_ftol(n.sb_add(n.sb_int(i32(right.performance)),re,pc))
 return transmute(i32)(transmute(u32)l-transmute(u32)r),true
}

// Original00945333/00945487 specialized to candidate identities. Equal
// values keep the original swap permutation, rather than a host sort's.
coach_candidate_sort :: proc(candidates:[]Coach_Candidate,list:[]int,pc:n.Precision)->bool {
 for id in list{if id<0||id>=len(candidates){return false}}
 return coach_candidate_qsort(candidates,list,0,len(list)-1,pc)
}
@(private)
coach_candidate_qsort :: proc(candidates:[]Coach_Candidate,list:[]int,low,high:int,pc:n.Precision)->bool {
 if high<=low{return true}
 if high-low+1<=8 {
  for end:=high;end>low;end-=1{
   largest:=low
   for j in low+1..=end{cmp,valid:=coach_candidate_compare(candidates[list[j]],candidates[list[largest]],pc);if !valid{return false};if cmp>0{largest=j}}
   list[largest],list[end]=list[end],list[largest]
  };return true
 }
 mid:=low+(high-low+1)/2;list[mid],list[low]=list[low],list[mid];l,h:=low,high+1
 for {
  for{l+=1;if l>high{break};cmp,valid:=coach_candidate_compare(candidates[list[l]],candidates[list[low]],pc);if !valid{return false};if cmp>0{break}}
  for{h-=1;if h<=low{break};cmp,valid:=coach_candidate_compare(candidates[list[h]],candidates[list[low]],pc);if !valid{return false};if cmp<0{break}}
  if h<l{break};list[l],list[h]=list[h],list[l]
 }
 list[low],list[h]=list[h],list[low]
 return coach_candidate_qsort(candidates,list,low,h-1,pc)&&coach_candidate_qsort(candidates,list,l,high,pc)
}
