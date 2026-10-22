package geometry
import n "../numeric"

Action_Loop_Correction_Input :: struct {
 players:[2][446]u8,
 tokens:[2]u32,
 designated:u32, // match+F582
 side:u8,
 commands:[2]i16,
 factors:[2]u32,
 severity:[2]i8,
 precision:n.Precision,
}
Action_Loop_Correction_Result :: struct {factors:[2]u32,severity:[2]i8,other_adjusted,own_adjusted:bool}

// One present-player iteration before its threshold draw at 006D038F.
// The rest of the loop, event selection and mutations are deliberately outside.
action_loop_correction :: proc(input:Action_Loop_Correction_Input)->(out:Action_Loop_Correction_Result,ok:bool){
 if input.side>1||input.precision!=.Bits_24&&input.precision!=.Bits_53&&input.precision!=.Bits_64 {return {},false}
 side:=int(input.side);other:=1-side
 if input.tokens[side]==0 {return {},false}
 if input.tokens[0]!=0&&input.tokens[0]==input.tokens[1]&&input.players[0]!=input.players[1] {return {},false}
 out.factors=input.factors;out.severity=input.severity
 out.other_adjusted=input.tokens[side]==input.designated&&input.tokens[other]!=0
 out.own_adjusted=input.commands[side]==5
 raw,next,valid:=n.action_loop_correction(input.factors[side],input.severity[side],input.commands[other],input.commands[side],choice_u32(input.players[other],0xd9),choice_u32(input.players[side],0x79),out.other_adjusted,input.precision)
 if !valid {return {},false}
 out.factors[side]=raw;out.severity[side]=next
 return out,true
}
