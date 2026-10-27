package main

import "core:fmt"
import "core:encoding/json"
import "core:math/bits"
import "core:os"
import m "../../src/sim/match"
import r "../../src/sim/random"

u32le :: proc(b: []u8) -> u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fail :: proc(k: int, what: string) {fmt.eprintf("loop-prefix case=%d %s\n", k, what);os.exit(3)}

Observed :: struct {state: r.State, bound: i32, precision: r.Precision}
observed: [65536]Observed
observed_count: int
observe :: proc "contextless" (state: r.State, bound: i32, precision: r.Precision) {
	if observed_count < len(observed) {observed[observed_count] = {state, bound, precision}}
	observed_count += 1
}

show_rng_divergence :: proc(){
 if len(os.args)<4{return}
 trace,error:=os.read_entire_file(os.args[3],context.allocator);if error!=nil{return};defer delete(trace)
 if len(trace)<4{return};count:=int(u32le(trace));if len(trace)!=4+count*20{return}
 for j in 0..<min(observed_count,count){row:=trace[4+j*20:];v:=observed[j];expected:=r.State{crt=u32le(row),index=int(u32le(row[4:])),bias=u32le(row[8:])}
  if v.state!=expected||v.bound!=i32(u32le(row[12:]))||u32(v.precision)!=u32le(row[16:]){fmt.eprintln("first ordered RNG divergence",j,"port",v,"original",expected,"bound",i32(u32le(row[12:])));return}
 };fmt.eprintln("RNG shared prefix",min(observed_count,count),"port count",observed_count,"original count",count)
}

neighbor_word :: proc(s:^m.Match_State,at,size:int)->(value:u32,ok:bool){
 if at>=0xED0&&at<0xEE8&&size==4{return s.loop_receive_selected[(at-0xED0)/4],true}
 if at>=0xEB0&&at<0xED0&&size==4{return s.loop_receive_selector_values[(at-0xEB0)/4],true}
 if at==0xEA0&&size==1{return u32(s.loop_receive_event),true}
 if at>=0xE80&&at<0xEA0&&size==4{return s.loop_arrival_values[(at-0xE80)/4],true}
 if at>=0xE70&&at<0xE7C&&size==4{return s.loop_arrival_args[(at-0xE70)/4],true}
 if at==0xE68&&size==1{return u32(s.loop_dispatch_value),true}
 if at==0xE64&&size==4{return s.loop_return_source,true}
 if at==0xE60&&size==1{return u32(s.loop_action_accepted),true}
 if at>=0xE40&&at<0xE54&&size==4{return s.loop_intercept_args[(at-0xE40)/4],true}
 if at>=0xE54&&at<0xE64&&size==4{return s.loop_intercept_values[(at-0xE54)/4],true}
 if at>=0xE00&&at<0xE20&&size==4{return s.loop_action_message[(at-0xE00)/4],true}
 if at==0xEE0&&size==1{return u32(s.loop_action_flags),true}
 if at>=0xF00&&at<0xF60&&size==4{return s.loop_selector_values[(at-0xF00)/4],true}
 if at>=0xF60&&at<0xF74&&size==4{return s.loop_severity_args[(at-0xF60)/4],true}
 if at>=0xF80&&at<0xF98&&size==4{
  index:=(at-0xF80)/4
  if index<2{return transmute(u32)i32(s.loop_first_risk.severity[index]),true}
  if index<4{return transmute(u32)i32(s.loop_first_risk.injury_kind[index-2]),true}
  return s.loop_first_risk.factor_bits[index-4],true
 }
 if at>=0xFA0&&at<0xFC0&&size==4{return s.loop_accept_values[(at-0xFA0)/4],true}
 if at>=0xFC0&&at<0xFDC&&size==4{return s.loop_action_args[(at-0xFC0)/4],true}
 if at==0xFE4&&size==4{return transmute(u32)s.loop_dispatch_selected_score,true}
 if at==0xFE0&&size==4{return transmute(u32)s.loop_dispatch_rank,true}
 if at==0xFF0&&size==4{return u32(s.loop_neighbor_trace.event_count),true}
 if at<0x1000||size<1||size>4{return 0,false}
 offset:=at-0x1000;index,part:=offset/16,offset%16
 if index>=s.loop_neighbor_trace.event_count||part+size>16{return 0,false}
 event:=s.loop_neighbor_trace.events[index];raw:[16]u8;raw[0]=event.x;raw[1]=event.y
 number:=event.score
 if number.mantissa!=0{
  shift:=int(bits.leading_zeros(number.mantissa));mantissa:=number.mantissa<<uint(shift)
  exponent:=number.exponent+63-shift+16383;if exponent<=0||exponent>=32767{return 0,false}
  word:=u16(exponent);if number.negative{word|=0x8000}
  for j in 0..<8{raw[2+j]=u8(mantissa>>uint(8*j))};raw[10]=u8(word);raw[11]=u8(word>>8)
 }
 for j in 0..<4{raw[12+j]=u8(event.best_before>>uint(8*j))}
 for j in 0..<size{value|=u32(raw[part+j])<<uint(8*j)}
 return value,true
}

main :: proc() {
	if len(os.args) < 3 || len(os.args) > 6 {os.exit(1)}
	if len(os.args) >= 4 {r.bounded_entry_observer = observe}
	defer {r.bounded_entry_observer = nil}
	b, err := os.read_entire_file(os.args[1], context.allocator)
	if err != nil || len(b) < 12 || u32le(b) != 0x504C4D43 || u32le(b[8:]) != m.ARENA_LEN {os.exit(2)}
	defer delete(b)
	count := int(u32le(b[4:]));if count < 1 || count > 100000 || len(b) != 12+count*(36+2*m.ARENA_LEN) {os.exit(2)}
	tb, te := os.read_entire_file(os.args[2], context.allocator)
	if te != nil || len(tb) != 204000 {os.exit(2)}
	defer delete(tb)
	table: [51000]i32
	for &v, j in table {v = i32(u32le(tb[j*4:]))}
	s := new(m.Match_State)
	defer free(s)
	pos := 12
	energy_calls, advanced, completed := 0, 0, 0
	rng_mismatch := false
	for k in 0..<count {
		row := b[pos:pos+36];pos += 36
		if u32le(row) != u32(k) {os.exit(2)}
        s^={}
        if len(os.args)==6 {
            raw,error:=os.read_entire_file(os.args[5],context.allocator);if error!=nil{os.exit(2)}
            if err:=json.unmarshal(raw,&s.loop_choice_context);err!=nil{fmt.eprintln(err);os.exit(2)}
            delete(raw);s.loop_choice_known=true
        }
		copy(s.fixture.arena[:], b[pos:pos+m.ARENA_LEN]);pos += m.ARENA_LEN
		if u32le(row[32:]) == 0x007103E0 || u32le(row[32:]) == 0x006BC030 || m.read_u32(s.fixture.arena[:],0xFF000) == 0x314B4E4C {
			s.registry_known = true
			if m.read_u32(s.fixture.arena[:],0xFF000) == 0x314B4E4C {
				s.angles_known = true
				pointer := m.read_u32(s.fixture.arena[:],0xFF004)
				if pointer < m.FIXTURE_BASE || pointer-m.FIXTURE_BASE+814 > m.ARENA_LEN {os.exit(2)}
				for &angle, j in s.model.angles {angle = i16(m.read_u16(s.fixture.arena[:],int(pointer-m.FIXTURE_BASE)+j*2))}
			}
			for &identity, j in s.registry_identities {
				pointer := m.read_u32(s.fixture.arena[:], m.PLAYERS+j*m.STRIDE+0x69)
				if pointer == 0 {identity = {index = -1};continue}
				if pointer < m.FIXTURE_BASE || pointer-m.FIXTURE_BASE+4 > m.ARENA_LEN {os.exit(2)}
				identity = {index = i32(m.read_u32(s.fixture.arena[:], int(pointer-m.FIXTURE_BASE))), pointer = pointer}
			}
		}
		s.model.random = {crt = u32le(row[8:]), index = int(u32le(row[12:])), bias = u32le(row[16:])}
		switch (u32le(row[4:])>>8)&3 {
		case 0: s.model.precision = .Bits_24
		case 2: s.model.precision = .Bits_53
		case 3: s.model.precision = .Bits_64
		case: os.exit(2)
		}
		if u32le(row[4:])&0x80000000!=0{s.loop_checkpoint_caller=0x006FB512}
		s.loop_checkpoint_strong=u32le(row[4:])&0x40000000!=0
		budget:=1+int((u32le(row[4:])>>16)&255);if budget>55{os.exit(2)}
        got:m.Match_Loop_Result
        for attempt in 0..<budget {
            got=m.match_loop_step(s,table[:],u32le(row[32:]))
            energy_calls+=got.energy_calls;advanced+=int(got.unit_advanced)
            if got.ok&&got.boundary==0{completed+=1}
            if !got.ok||got.boundary!=0{if attempt+1!=budget{fmt.eprintln("early stop in continuous run",attempt,got);fail(k,"continuous invocation budget")};break}
        }
		if !got.ok || got.boundary != u32le(row[32:]) {fmt.eprintln(got,"observed",observed_count,"rank",s.loop_dispatch_rank,"state",s.fixture.arena[0x8ea9]);show_rng_divergence();fail(k, "boundary")}
		for v, j in s.fixture.arena {if v != b[pos+j] {
			fmt.eprintln("offset", j, "port", v, "x86", b[pos+j], "RNG",s.model.random,"observed",observed_count,"action args",s.loop_action_args,"arrival",s.loop_arrival_values,"receiver",s.loop_return_source)
			_ = os.write_entire_file("build/loop-prefix-mismatch.bin",s.fixture.arena[:])

			show_rng_divergence();fail(k, "whole arena")
		}}
		pos += m.ARENA_LEN
		expected := r.State{crt = u32le(row[20:]), index = int(u32le(row[24:])), bias = u32le(row[28:])}
		if s.model.random != expected {
			fmt.eprintln(s.model.random, expected)
			if len(os.args) == 3 {fail(k,"RNG")}
			rng_mismatch=true
		}
        if len(os.args) >= 5 {
            locals, error := os.read_entire_file(os.args[4],context.allocator)
            if error != nil || count != 1 {os.exit(2)}
            if len(locals)>=8 && u32le(locals)==0x31474C44 {
                n:=int(u32le(locals[4:]));if len(locals)!=8+n*12||(n>0&&((got.boundary<0x007109F0||got.boundary>0x00713CE0)&&got.boundary!=0x006FAD40&&got.boundary!=0x006FADD2&&got.boundary!=0x006FAF21&&got.boundary!=0x006FB4D2&&got.boundary!=0x006C8924&&got.boundary!=0x006C8B3C&&got.boundary!=0x006C913A&&got.boundary!=0x006FB4F9&&got.boundary!=0x006CFFBE&&got.boundary!=0x006FB517&&got.boundary!=0x006FCB11&&got.boundary!=0x006FCC27&&got.boundary!=0x006FCE73&&got.boundary!=0x006FD2A6&&got.boundary!=0x006FCF2C&&got.boundary!=0x006FD647&&got.boundary!=0x006FFAB7&&got.boundary!=0x006FFABC&&got.boundary!=0x006FFD85&&got.boundary!=0x006F5C30&&got.boundary!=0x006FFDBD&&got.boundary!=0x006F5C4E&&got.boundary!=0x006FFFD4&&got.boundary!=0x006FA28C&&got.boundary!=0x007137DF&&got.boundary!=0x00713BDE&&got.boundary!=0x006BA431&&got.boundary!=0x006F6C00&&got.boundary!=0x006F6E96&&got.boundary!=0x006F71E8&&got.boundary!=0x006F7237&&got.boundary!=0x006F724E&&got.boundary!=0x006C8CCC&&got.boundary!=0x006F72E6&&got.boundary!=0x006F7303&&got.boundary!=0x006F7974&&got.boundary!=0x006E996E&&got.boundary!=0x006F8DD1&&got.boundary!=0x006F9152&&got.boundary!=0x006F9DAD&&got.boundary!=0x006F6DAC&&got.boundary!=0x007130A9&&got.boundary!=0x006F6DAC&&got.boundary!=0x006F5E02&&got.boundary!=0x006F6028&&got.boundary!=0x006F6040&&got.boundary!=0x006D6F70)) {os.exit(2)}
                for j in 0..<n {at:=int(u32le(locals[8+j*12:]));size:=int(u32le(locals[12+j*12:]));value:=u32le(locals[16+j*12:]);actual:u32
                    if at>=0xE00{
                        valid:bool;actual,valid=neighbor_word(s,at,size);if !valid{fail(k,"neighbor event layout")}
                    }else{
                        if at<0||at+size>768||size<1||size>4 {os.exit(2)}
                        for k in 0..<size {actual|=u32(s.loop_dispatch_frame[at+k])<<uint(8*k)}
                    }
                    if actual!=value {fmt.eprintln("dispatch local",at,actual,value);fmt.eprintln("last RNG entries",observed[max(0,observed_count-4):min(observed_count,len(observed))]);fail(k,"dispatch frame")}
                }
            }else{
            if len(locals)!=24 || got.boundary!=0x006CFFBE {os.exit(2)}
            values := [6]u32{u32(i32(s.loop_first_risk.severity[0])),u32(i32(s.loop_first_risk.severity[1])),u32(i32(s.loop_first_risk.injury_kind[0])),u32(i32(s.loop_first_risk.injury_kind[1])),s.loop_first_risk.factor_bits[0],s.loop_first_risk.factor_bits[1]}
            for value,j in values {if value != u32le(locals[j*4:]) {fmt.eprintln("local",j,value,u32le(locals[j*4:]));fail(k,"first risk local")}}
            }
            delete(locals)
        }
		if got.boundary!=0 {
            before := m.match_digest(s)
            blocked := m.match_loop_step(s, table[:])
            if !blocked.blocked_before || blocked.boundary != got.boundary || blocked.unit_advanced || m.match_digest(s) != before {fail(k, "boundary latch")}
        }
		active := 0
		for j in 0..<40 {if i8(s.fixture.arena[m.PLAYERS+j*m.STRIDE+0x19]) >= 0 {active += 1}}
		if got.condition_calls != (u32le(row[32:]) == m.CONDITION_BOUNDARY ? 1 : active) {fail(k, "condition count")}
	}
	if len(os.args) >= 4 {
		trace, trace_error := os.read_entire_file(os.args[3], context.allocator)
		if trace_error != nil || len(trace) < 4 || len(trace) != 4+int(u32le(trace))*20 {os.exit(2)}
		defer delete(trace)
		for record, j in observed[:min(observed_count,int(u32le(trace)))] {
			row := trace[4+j*20:]
			expected := r.State{crt = u32le(row), index = int(u32le(row[4:])), bias = u32le(row[8:])}
			if record.state != expected || record.bound != i32(u32le(row[12:])) || u32(record.precision) != u32le(row[16:]) {fmt.eprintln("RNG index", j, record, expected);fail(0, "ordered RNG entry")}
		}
		if observed_count != int(u32le(trace)) {fmt.eprintln("observed RNG", observed_count, "expected", u32le(trace));fail(0, "ordered RNG count")}
		fmt.printf("ordered_rng=%d mismatches=0\n", observed_count)
	}
	if rng_mismatch {fail(0,"RNG")}
	// Unintegrated branches must stop before consuming the clock/RNG.
	for k in 0..<4 {
		s^ = {}
		for j in 0..<40 {s.fixture.arena[m.PLAYERS+j*m.STRIDE+0x19] = 255}
		expected: u32
		switch k {
		case 0: s.fixture.arena[0] = 1;expected = 0x006BEEB0
		case 1: s.fixture.arena[0x8EB4] = 1;expected = 0x006D1210
		case 2: s.fixture.arena[0x8EB2] = 8;expected = 0x006D6F70
		case 3: s.fixture.arena[0xF576] = 1;expected = 0x006B98C0
		}
		got := m.match_loop_step(s, table[:])
		if got.ok != (k < 3) || got.boundary != expected || got.unit_advanced || got.energy_calls != 0 {fail(36+k, "early boundary")}
	}
	fmt.printf("cases=%d guards=4 energy_calls=%d advanced=%d completed_ticks=%d full_arena=true boundary_latch=true mismatches=0\n", count, energy_calls, advanced, completed)
}
