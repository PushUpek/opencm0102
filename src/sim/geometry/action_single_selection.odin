package geometry
import n "../numeric"
import r "../random"

Action_Single_Selection :: struct {
 random:r.State,
 threshold:i32,
 selected:bool,
 code,severity:i8,
 trace:r.Draw_Trace,
}

// Single-player flagged branch, after the caller has established field4D>=4000.
// Stops at the outgoing 006D0980 call; this function does not register an event.
// Upper severity bytes in the original outgoing argument are intentionally ignored.
action_single_selection :: proc(factor:u32,kind,severity:i8,initial:r.State,table:[]i32,p:n.Precision)->(out:Action_Single_Selection,ok:bool){
 threshold,valid:=n.action_event_threshold(factor,p)
 if !valid||!r.valid(initial,table,p) {return {},false}
 out.random=initial;out.threshold=threshold
 draw,draw_ok:=r.bounded_traced(&out.random,table,50000,p,&out.trace,0x6d0120)
 if !draw_ok {return {},false}
 if draw>=threshold {return out,true}
 out.selected=true;out.severity=severity
 if kind>=1&&kind<=5 {out.code=kind;return out,true}
 choice,choice_ok:=r.bounded_traced(&out.random,table,11,p,&out.trace,0x6d0155)
 if !choice_ok||choice<0||choice>10 {return {},false}
 codes:=[11]i8{1,1,1,3,3,3,4,4,2,2,5};out.code=codes[choice]
 return out,true
}
