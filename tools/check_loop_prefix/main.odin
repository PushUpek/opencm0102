package main

import "core:fmt"
import "core:encoding/json"
import "core:math/bits"
import "core:os"
import g "../../src/sim/geometry"
import m "../../src/sim/match"
import r "../../src/sim/random"
import rec "../../src/sim/records"

u32le :: proc(b: []u8) -> u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
live_root_returns := -1
live_queue_samples, live_queue_matches: int
live_physical_diagnostics: bool
live_physical_samples: int
fail :: proc(k: int, what: string) {
    if live_root_returns>=0{fmt.eprintf("live_root_returns_matched=%d\n",live_root_returns)}
    if live_queue_samples>0{fmt.printf("live-queue samples %d %d\n",live_queue_samples,live_queue_matches)}
    if live_physical_diagnostics{fmt.printf("live-physical samples %d\n",live_physical_samples)}
    fmt.eprintf("loop-prefix case=%d %s\n",k,what)
    os.exit(3)
}

Observed :: struct {state: r.State, bound: i32, precision: r.Precision}
observed: []Observed
observed_count: int
expected_rng_trace: []u8
observe :: proc "contextless" (state: r.State, bound: i32, precision: r.Precision) {
	if observed_count < len(observed) {observed[observed_count] = {state, bound, precision}}
	observed_count += 1
}

action_root: int
observe_action :: proc(returned: bool, actor, carrier: u32, args: [7]u32, result: bool, ball: [2]u8) {
    if returned {
        fmt.printf("live-action return %d %d %d %d %d %d\n",action_root,actor,carrier,int(result),i8(ball[0]),i8(ball[1]))
    } else {
        fmt.printf("live-action entry %d %d %d %d %d %d %d %d %d\n",action_root,actor,carrier,args[2],args[4],i8(args[0]),i8(args[1]),i8(args[5]),i8(args[6]))
    }
}

show_rng_divergence :: proc(){
 trace:=expected_rng_trace
 if len(trace)<4{return};count:=int(u32le(trace))
 for j in 0..<min(observed_count,count,len(observed)){row:=trace[4+j*20:];v:=observed[j];expected:=r.State{crt=u32le(row),index=int(u32le(row[4:])),bias=u32le(row[8:])}
  if v.state!=expected||v.bound!=i32(u32le(row[12:]))||u32(v.precision)!=u32le(row[16:]){fmt.eprintln("first ordered RNG divergence",j,"port",v,"original",expected,"bound",i32(u32le(row[12:])));return}
 };fmt.eprintln("RNG shared prefix",min(observed_count,count,len(observed)),"port count",observed_count,"original count",count)
}

neighbor_word :: proc(s:^m.Match_State,at,size:int)->(value:u32,ok:bool){
 if at==0x13E0&&size==4{return s.loop_carrier_event_taker,true}
 if at>=0x13C0&&at<0x13D4&&size==4{return s.loop_carrier_apply[(at-0x13C0)/4],true}
 if at>=0x1380&&at<0x13A8&&size==4{
  token:=s.loop_carrier_selected[0];q:=int(token-m.FIXTURE_BASE);a:=s.fixture.arena[:];if q<0||q+m.STRIDE>len(a){return 0,false}
  values:=[10]u32{s.loop_carrier_values[0],token,u32(m.read_u16(a,q+0x198)),u32(a[q+4]),u32(m.read_u16(a,q+0x35)),u32(m.read_u16(a,q+0x19C)),m.read_u32(a,0xF582),u32(a[0x8EA7]),u32(a[0x8EA8]),u32(a[q+0x2B])}
  return values[(at-0x1380)/4],true
 }
 if at>=0x126C&&at<0x1278&&size==4{return s.loop_restart_selection_args[(at-0x126C)/4],true}
 if at>=0x1254&&at<0x126C&&size==4{return s.loop_dribble_selected[(at-0x1254)/4],true}
 if at>=0x1240&&at<0x1254&&size==4{return s.loop_dribble_values[(at-0x1240)/4],true}
 if at==0x1224&&size==4{return u32(s.loop_receive_clear_seen),true}
 if at>=0x1200&&at<0x1224&&size==4{return s.loop_receive_second_args[(at-0x1200)/4],true}
 if at>=0x1160&&at<0x1184&&size==4{return s.loop_carrier_candidate[(at-0x1160)/4],true}
 if at>=0xD24&&at<0xD3C&&size==4{return s.loop_carrier_args[(at-0xD24)/4],true}
 if at==0x1324&&size==4{return s.loop_receiver_notice_source,true}
 if at==0x1328&&size==4{p:=int(s.loop_receiver_notice_source-m.FIXTURE_BASE);if p<0||p+m.STRIDE>len(s.fixture.arena){return 0,false};return u32(m.read_u16(s.fixture.arena[:],p+0x35)),true}
 if at>=0x1300&&at<0x1314&&size==4{return s.loop_receive_skip_args[(at-0x1300)/4],true}
 if at>=0x1314&&at<0x1324&&size==4{return s.loop_receive_skip_values[(at-0x1314)/4],true}
 if at==0x12F8&&size==4{return s.loop_nested_target,true}
 if at==0x12EC&&size==4{return u32(s.loop_restart7_side),true}
 if at==0x12F0&&size==4{return u32(s.fixture.arena[0x8EA7]),true}
 if at==0x12F4&&size==4{return u32(s.fixture.arena[0x8EA8]),true}
 if at==0x12E4&&size==4{q:=int(s.loop_dribble_direction_args[0]-m.FIXTURE_BASE);if q<0||q+m.STRIDE>len(s.fixture.arena){return 0,false};return u32(s.fixture.arena[q+0x2B]),true}
 if at==0x12E8&&size==4{return s.loop_contest_busy_flag,true}
 if at>=0x12C8&&at<0x12E4&&size==4{return s.loop_contest_ball_args[(at-0x12C8)/4],true}
 if at==0x12C0&&size==4{return s.loop_dribble_direction_args[0],true}
 if at==0x12C4&&size==4{q:=int(s.loop_dribble_direction_args[0]-m.FIXTURE_BASE);if q<0||q+m.STRIDE>len(s.fixture.arena){return 0,false};return u32(m.read_u16(s.fixture.arena[:],q+0x19C)),true}
 if at>=0x12B0&&at<0x12C0&&size==4{return s.loop_dribble_direction_values[(at-0x12B0)/4],true}
 if at>=0x129C&&at<0x12B0&&size==4{return s.loop_dribble_direction_args[(at-0x129C)/4],true}
 if at>=0x1280&&at<0x129C&&size==4{return s.loop_action_args[(at-0x1280)/4],true}
 if at==0x1278&&size==4{return transmute(u32)s.loop_restart_choice_score,true}
 if at>=0xE2C&&at<0xE40&&size==4{return s.loop_restart_choice[(at-0xE2C)/4],true}
 if at>=0xED0&&at<0xEE8&&size==4{return s.loop_receive_selected[(at-0xED0)/4],true}
 if at>=0xEB0&&at<0xED0&&size==4{return s.loop_receive_selector_values[(at-0xEB0)/4],true}
 if at==0xEA0&&size==1{return u32(s.loop_receive_event),true}
 if at>=0xE80&&at<0xEA0&&size==4{return s.loop_arrival_values[(at-0xE80)/4],true}
 if at>=0xE70&&at<0xE7C&&size==4{return s.loop_arrival_args[(at-0xE70)/4],true}
 if at>=0xDB0&&at<0xDC4&&size==4{return s.loop_rating_args[(at-0xDB0)/4],true}
 if at==0xDEC&&size==4{return u32(s.loop_restart_tactical_value),true}
 if at==0xDF0&&size==4{return u32(s.loop_restart_tactical_value>>32),true}
 if at==0xD8C&&size==4{return s.loop_restart_notify,true}
 if at>=0xD80&&at<0xD8C&&size==4{return s.loop_restart_calendar_args[(at-0xD80)/4],true}
 if at==0xDF8&&size==4{return u32(s.loop_restart_manager_value),true}
 if at==0xDFC&&size==4{return u32(s.loop_restart_manager_value>>32),true}
 if at==0xDF4&&size==1{return u32(s.loop_restart_tactical_result),true}
 if at==0xDE0&&size==4{return u32(s.loop_restart_factor),true}
 if at==0xDE4&&size==4{return u32(s.loop_restart_factor>>32),true}
 if at==0xDE8&&size==1{return u32(u8(s.loop_restart_count_delta)),true}
 if at>=0xDD0&&at<0xDD6&&size==1{return u32(s.loop_rating_context[at-0xDD0]),true}
 if at>=0x1100&&at<0x1150&&size==2{return u32(u16(s.loop_rating_values[(at-0x1100)/2])),true}
 if at==0x1150&&size==4{return s.loop_rating_count,true}
 if at==0xDC8&&size==4{return transmute(u32)s.loop_rating_totals[0],true}
 if at==0xDCC&&size==4{return transmute(u32)s.loop_rating_totals[1],true}
 if at==0xDC4&&size==2{return u32(s.loop_rating_clubs[0]),true}
 if at==0xDC6&&size==2{return u32(s.loop_rating_clubs[1]),true}
 if at==0xDA8&&size==1{return u32(s.loop_restart_changed[0]),true}
 if at==0xDA9&&size==1{return u32(s.loop_restart_changed[1]),true}
 if at==0xDAA&&size==1{return u32(s.loop_restart_previous[0]),true}
 if at==0xDAB&&size==1{return u32(s.loop_restart_previous[1]),true}
 if at==0xDA0&&size==4{return s.loop_restart_team,true}
 if at==0xDA4&&size==1{return u32(s.loop_restart_flags[0]),true}
 if at==0xDA5&&size==1{return u32(s.loop_restart_flags[1]),true}
 if at==0xDA6&&size==1{return u32(u8(s.loop_restart_minute)),true}
 if at==0xD98&&size==4{return s.loop_pre_event_opponent,true}
 if at==0xD9C&&size==1{return u32(s.loop_pre_event_attempt),true}
 if at==0xD94&&size==4{return s.loop_pre_event_player,true}
 if at==0xD6C&&size==4{return s.loop_restart_thrower,true}
 if at==0xD90&&size==2{return u32(m.read_u16(s.fixture.arena[:],0x8ED0)),true}
 if at==0xD92&&size==1{return u32(s.fixture.arena[0x8EB2]),true}
 if at>=0xD70&&at<0xD73&&size==1{return u32(s.loop_receive_direction_values[at-0xD70]),true}
 if at==0xD7D&&size==1{return u32(s.loop_receive_direction_result),true}
 if at==0xD74&&size==4{return u32(s.loop_receive_direction_factor),true}
 if at==0xD78&&size==4{return u32(s.loop_receive_direction_factor>>32),true}
 if at==0xD7C&&size==1{return u32(u8(s.loop_receive_direction_adjustment)),true}
 if at==0xE68&&size==1{return u32(s.loop_dispatch_value),true}
 if at==0xE64&&size==4{return s.loop_return_source,true}
 if at==0xE60&&size==1{return u32(s.loop_action_accepted),true}
 if at>=0xE40&&at<0xE54&&size==4{return s.loop_intercept_args[(at-0xE40)/4],true}
 if at>=0xE54&&at<0xE64&&size==4{return s.loop_intercept_values[(at-0xE54)/4],true}
 if at>=0xD60&&at<0xD68&&size==4{return s.loop_unclaimed_args[(at-0xD60)/4],true}
 if at==0xD50&&size==4{return s.loop_lookup_result,true}
 if at>=0xD40&&at<0xD50&&size==4{return s.loop_lookup_args[(at-0xD40)/4],true}
 if at==0xD30&&size==1{return u32(u8(s.loop_selector_values[0])),true}
 if at==0xD20&&size==4{return u32(s.loop_intercept_event),true}
 if at>=0x1340&&at<0x1354&&size==4{return s.loop_carrier_direction_args[(at-0x1340)/4],true}
 if at>=0x1354&&at<0x1364&&size==4{return s.loop_carrier_direction_values[(at-0x1354)/4],true}
 if at>=0xD00&&at<0xD18&&size==4{return s.loop_carrier_selected[(at-0xD00)/4],true}
 if at>=0xE20&&at<0xE2C&&size==4{return s.loop_carrier_values[(at-0xE20)/4],true}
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

series_sample_matches :: proc(s: ^m.Match_State, expected: []u8) -> bool {
    a := s.fixture.arena[:]
    actual := [6]u32{
        u32(m.read_u16(a,0x8ED0)), u32(m.read_u16(a,0x8ED4)), m.read_u32(a,0xF582),
        s.model.random.crt, u32(s.model.random.index), s.model.random.bias,
    }
    for value, j in actual {
        if value != u32le(expected[j*4:]) {
            fmt.eprintln("series sample", j, "port", value, "live", u32le(expected[j*4:]))
            return false
        }
    }
    if live_physical_diagnostics {
        offset:=24+g.COMMENTARY_RING_BYTES
        for j in 0..<40 {
            value:=a[m.PLAYERS+j*m.STRIDE+0x10A]
            if value!=expected[offset+j]{fmt.eprintln("series physical player10a",j,"port",value,"live",expected[offset+j]);return false}
        }
        offset+=40
        for cell in 0..<108 {for side in 0..<2 {
            value:=a[0x215E+cell*0x5A+0x58+side]
            if value!=expected[offset+cell*2+side]{fmt.eprintln("series physical cellcount",cell,side,"port",value,"live",expected[offset+cell*2+side]);return false}
        }}
        live_physical_samples+=1
    }
    return true
}

// Report the physical display ring independently of the engine sample.
observe_series_queue :: proc(s: ^m.Match_State, expected: []u8, root: int, returned: bool) {
    a := s.fixture.arena[:]
    pointer := m.read_u32(a,0x8F7A)
    offset := int(pointer-m.FIXTURE_BASE)
    if pointer<m.FIXTURE_BASE || offset+g.COMMENTARY_RING_BYTES>len(a) {
        if live_queue_samples==live_queue_matches {fmt.printf("live-queue missing %d %d\n",root,int(returned))}
        live_queue_samples += 1
        return
    }
    for byte, j in expected {
        if byte!=a[offset+j] {
            if live_queue_samples==live_queue_matches {
                fmt.printf("live-queue difference %d %d %d %d %d\n",root,int(returned),j,a[offset+j],byte)
            }
            live_queue_samples += 1
            return
        }
    }
    live_queue_matches += 1
    live_queue_samples += 1
}

main :: proc() {
	if v, ok := os.lookup_env("DSH_DRAW", context.allocator); ok && len(v)>0 {r.Debug_Draws = true}
	if len(os.args) < 3 || len(os.args) > 10 {os.exit(1)}
	if len(os.args) >= 4 {
		trace, trace_error := os.read_entire_file(os.args[3], context.allocator)
		if trace_error != nil || len(trace) < 4 || len(trace) != 4+int(u32le(trace))*20 {os.exit(2)}
		expected_rng_trace = trace
		// Caller display temporarily records draws beyond the last root draw.
		observed = make([]Observed, int(u32le(trace))+4096)
		r.bounded_entry_observer = observe
	}
	defer delete(expected_rng_trace)
	defer delete(observed)
	defer {r.bounded_entry_observer = nil}
	b, err := os.read_entire_file(os.args[1], context.allocator)
	if err != nil || len(b) < 12 || u32le(b[8:]) != m.ARENA_LEN {os.exit(2)}
    prefix_only:=u32le(b)==0x31504D43
    if !prefix_only&&u32le(b)!=0x504C4D43{os.exit(2)}
	defer delete(b)
	arena_count:=prefix_only?1:2
	count := int(u32le(b[4:]));if count < 1 || count > 100000 || len(b) != 12+count*(36+arena_count*m.ARENA_LEN) {os.exit(2)}
    series: []u8
    sample_size := 24
    series_full := false
    series_partial := false
    defer delete(series)
    if len(os.args) >= 7 {
        series, err = os.read_entire_file(os.args[6], context.allocator)
        if err != nil || count != 1 || len(series) < 8 {os.exit(2)}
        switch u32le(series) {
        case 0x31533247:
        case 0x32533247: sample_size += g.COMMENTARY_RING_BYTES
        case 0x33533247:
            // Full-match series carry the real root count in the header.
            sample_size += g.COMMENTARY_RING_BYTES
            series_full = true
        case 0x34533247:
            sample_size += g.COMMENTARY_RING_BYTES+40+216
            series_full = true
            live_physical_diagnostics = true
        case 0x35533247:
            // Real entries/returns, ending at the entry of an incomplete root.
            sample_size += g.COMMENTARY_RING_BYTES+40+216
            series_full = true
            series_partial = true
            live_physical_diagnostics = true
        case: os.exit(2)
        }
    }
    if prefix_only&&len(series)==0{os.exit(2)}
    registry:^rec.Event_Registry
    registry_bytes,registry_end:[]u8
    defer delete(registry_bytes)
    defer {if registry!=nil{_ = rec.delete_event_registry(&registry)}}
    if len(os.args)>=8 && os.args[7]!="" {
        registry_bytes,err=os.read_entire_file(os.args[7],context.allocator)
        if err!=nil||len(registry_bytes)<8||u32le(registry_bytes)!=0x31474552{os.exit(2)}
        split:=8+int(u32le(registry_bytes[4:]))
        if split>len(registry_bytes){os.exit(2)}
        registry_end=registry_bytes[split:]
        start:=registry_bytes[8:split]
        if (!prefix_only&&!registry_shape(registry_end))||!restore_registry(start,&registry)||!registry_matches(start,registry){os.exit(2)}
        fmt.printf("live_event_registry_loaded=%d\n",u32le(start[8:]))
    }
    display: Live_Display
    defer close_display(&display)
    if len(os.args)>=9 && os.args[8]!="" && (len(series)==0 || !load_display(os.args[8],&display)){os.exit(2)}
    refresh:m.Loop_Refresh_Context
    defer m.loop_refresh_context_close(&refresh)
    if len(os.args)==10 && (count!=1 || !load_refresh(os.args[9],&refresh)){os.exit(2)}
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
        if len(os.args)>=6 {
            raw,error:=os.read_entire_file(os.args[5],context.allocator);if error!=nil{os.exit(2)}
            if err:=json.unmarshal(raw,&s.loop_choice_context);err!=nil{fmt.eprintln(err);os.exit(2)}
            delete(raw);s.loop_choice_known=true
        }
		copy(s.fixture.arena[:], b[pos:pos+m.ARENA_LEN]);pos += m.ARENA_LEN
        if len(os.args)==10 {
            if !m.loop_refresh_context_init(s,&refresh){fmt.eprintln("refresh context does not bind to this arena");os.exit(2)}
            s.loop_refresh_context=&refresh
        }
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
		s.loop_checkpoint_selection=u32le(row[4:])&0x20000000!=0
		s.loop_checkpoint_low_angle=u32le(row[4:])&0x10000000!=0
		s.loop_checkpoint_selection_phase4=u32le(row[4:])&0x08000000!=0
		s.loop_checkpoint_mid_phase=u32le(row[4:])&0x04000000!=0
        s.loop_checkpoint_restart_team1=u32le(row[4:])&0x02000000!=0
		budget:=1+int((u32le(row[4:])>>16)&255)
        if series_full {
            budget=int(u32le(series[4:]))
            if budget<1 || budget>1200 {os.exit(2)}
        } else if budget>(len(series)>0?165:55) {os.exit(2)}
        if series_partial&&(!prefix_only||u32le(row[32:])==0){os.exit(2)}
        if len(series)>0 && ((!series_partial&&u32le(row[32:])!=0) || (!series_full && u32le(series[4:])!=u32(budget)) || len(series)!=8+sample_size*(2*budget-int(series_partial))){os.exit(2)}
        if len(series)>0{s.loop_action_observer=observe_action;live_root_returns=0}
        if len(registry_bytes)>0{s.loop_event_registry=&registry}
        got:m.Match_Loop_Result
        terminal_last := false
        for attempt in 0..<budget {
            sample_at := 8+2*sample_size*attempt
            if len(series)>0 && !series_sample_matches(s,series[sample_at:]){show_rng_divergence();fail(attempt,"live root entry")}
            if sample_size>24 {observe_series_queue(s,series[sample_at+24:sample_at+24+g.COMMENTARY_RING_BYTES],attempt,false)}
            checkpoint:=u32le(row[32:])
            // This partial window ends when the unknown human context is
            // actually needed. Forcing the old pre-context probe would stop
            // earlier calls whose results are independent of that context.
            if series_partial&&checkpoint==0x006E9B8A&&m.read_u32(s.fixture.arena[:],0xFF324)>=110{checkpoint=0}
            // Capability 111 partials validate the natural missing-dependency
            // stop. Their expected endpoint must not steer earlier callers.
            if series_partial&&m.read_u32(s.fixture.arena[:],0xFF324)>=111{checkpoint=0}
            // Retain the archived pre-keeper prefix as an explicit probe only
            // in its final root; newer windows follow the natural continuation.
            if series_partial&&u32le(row[32:])==0x00706CBA&&attempt+1==budget{checkpoint=0x00706CBA}
            // Archived pre-notice partial: probe only its final root.
            if series_partial&&u32le(row[32:])==0x00706A32&&attempt+1==budget{checkpoint=0x00706A32}
            // Archived goal partials are explicit final-root probes. The
            // full replay keeps checkpoint0 and runs the own continuation.
            if series_partial&&attempt+1==budget&&(u32le(row[32:])==0x00707582||u32le(row[32:])==0x00708A46){checkpoint=u32le(row[32:])}
            if ((checkpoint==0x00712EFE && m.read_u32(s.fixture.arena[:],0xFF324)>=100)||checkpoint==0x006F9D13||(checkpoint==0x006FD2A1&&m.read_u32(s.fixture.arena[:],0xFF324)>=107))&&attempt+1<budget{checkpoint=0}
            action_root=attempt
            got=m.match_loop_step(s,table[:],checkpoint)
            energy_calls+=got.energy_calls;advanced+=int(got.unit_advanced)
            if got.ok&&got.boundary==0{completed+=1}
            if series_partial&&attempt+1==budget {
                if !got.ok||got.boundary!=u32le(row[32:]){show_rng_divergence();fail(attempt,"partial root boundary")}
                fmt.printf("live-partial-boundary %08X complete_roots=%d\n",got.boundary,completed)
                break
            }
            terminal := series_full && attempt+1==budget && got.ok &&
                (got.boundary==0x00896290 || got.boundary==0x006D26B0 || got.boundary==0x006D1CC0)
            if !got.ok||(got.boundary!=0&&!terminal){if attempt+1!=budget{fmt.eprintln("early stop in continuous run",attempt,got,"observed",observed_count,"arrival",s.loop_arrival_values,"dispatch rank",s.loop_dispatch_rank,"phase",s.fixture.arena[0x8EA9],"action args",s.loop_action_args,"carrier event",s.loop_carrier_apply,"carrier selected",s.loop_carrier_selected);show_rng_divergence();fail(k,"continuous invocation budget")};break}
            if terminal {
                fmt.printf("live-terminal-boundary %08X\n",got.boundary)
                return_at := sample_at+sample_size
                if !series_sample_matches(s,series[return_at:]){show_rng_divergence();fail(attempt,"live root return")}
                if sample_size>24 {observe_series_queue(s,series[return_at+24:return_at+24+g.COMMENTARY_RING_BYTES],attempt,true)}
                if got.return_code!=0 {fmt.printf("live-root-status %d %d\n",attempt,got.return_code)}
                live_root_returns+=1
                terminal_last = true
                break
            }
            if len(series)>0 {
                return_at := sample_at+sample_size
                if !series_sample_matches(s,series[return_at:]){show_rng_divergence();fail(attempt,"live root return")}
                if sample_size>24 {observe_series_queue(s,series[return_at+24:return_at+24+g.COMMENTARY_RING_BYTES],attempt,true)}
                if got.return_code!=0 {fmt.printf("live-root-status %d %d\n",attempt,got.return_code)}
                live_root_returns+=1
                if attempt+1<budget && len(display.templates)>0 {
                    if !display_between_roots(&display,s,table[:],attempt+1){show_rng_divergence();fail(attempt,"live caller display")}
                }
            }
        }
		if len(series) > 0 && !prefix_only && (got.boundary == 0x00896290 || got.boundary == 0x006D26B0) {
			observe_regulation_projection(s.fixture.arena[:], b[pos:pos+m.ARENA_LEN])
		}
		if !got.ok || (got.boundary != u32le(row[32:]) && !terminal_last) {fmt.eprintln(got,"observed",observed_count,"rank",s.loop_dispatch_rank,"state",s.fixture.arena[0x8ea9],"action args",s.loop_action_args);show_rng_divergence();fail(k, "boundary")}
        if len(registry_end)>0&&!registry_matches(registry_end,registry){fail(k,"live event registry")}
		if !prefix_only {
		for v, j in s.fixture.arena {if v != b[pos+j] {
			fmt.eprintln("offset", j, "port", v, "x86", b[pos+j], "RNG",s.model.random,"observed",observed_count,"action args",s.loop_action_args,"arrival",s.loop_arrival_values,"dispatch rank",s.loop_dispatch_rank,"phase",s.fixture.arena[0x8EA9],"receiver",s.loop_return_source,"accept",s.loop_accept_values,"extra",s.fixture.arena[0x8EAA])
			_ = os.write_entire_file("build/loop-prefix-mismatch.bin",s.fixture.arena[:])

			show_rng_divergence();fail(k, "whole arena")
		}}
		pos += m.ARENA_LEN
		}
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
                n:=int(u32le(locals[4:]));if len(locals)!=8+n*12||(n>0&&((got.boundary<0x007109F0||got.boundary>0x00713CE0)&&got.boundary!=0x006FAD40&&got.boundary!=0x006FADD2&&got.boundary!=0x006FAF21&&got.boundary!=0x006FB4D2&&got.boundary!=0x006FB4BC&&got.boundary!=0x006BA3B9&&got.boundary!=0x006BA3E2&&got.boundary!=0x006F329C&&got.boundary!=0x006F9CC9&&got.boundary!=0x006F979B&&got.boundary!=0x006F9AED&&got.boundary!=0x006F9934&&got.boundary!=0x006F7AC7&&got.boundary!=0x006F7ACC&&got.boundary!=0x006F7A8F&&got.boundary!=0x006F7AAD&&got.boundary!=0x006F79CF&&got.boundary!=0x006F7A25&&got.boundary!=0x006C8DE5&&got.boundary!=0x006C8DD2&&got.boundary!=0x006C8F0A&&got.boundary!=0x006C8964&&got.boundary!=0x006C8924&&got.boundary!=0x006C8B3C&&got.boundary!=0x006C913A&&got.boundary!=0x006FB4F9&&got.boundary!=0x006CFFBE&&got.boundary!=0x006FB517&&got.boundary!=0x006FCB11&&got.boundary!=0x006FCC27&&got.boundary!=0x006FCE73&&got.boundary!=0x006FD2A1&&got.boundary!=0x006FD2A6&&got.boundary!=0x006FCF2C&&got.boundary!=0x006FD647&&got.boundary!=0x006FFAB7&&got.boundary!=0x006FFABC&&got.boundary!=0x006FFD85&&got.boundary!=0x006F5C30&&got.boundary!=0x006FFDBD&&got.boundary!=0x006F5C4E&&got.boundary!=0x006FFFD4&&got.boundary!=0x006FA482&&got.boundary!=0x006FA3CF&&got.boundary!=0x006FA3FB&&got.boundary!=0x006FA28C&&got.boundary!=0x007137DF&&got.boundary!=0x00713BDE&&got.boundary!=0x006BA431&&got.boundary!=0x006F6C00&&got.boundary!=0x006F6E96&&got.boundary!=0x006F71E8&&got.boundary!=0x006F7109&&got.boundary!=0x006F7237&&got.boundary!=0x006F724E&&got.boundary!=0x006C8CCC&&got.boundary!=0x006F72E6&&got.boundary!=0x006F7303&&got.boundary!=0x006F7974&&got.boundary!=0x006E996E&&got.boundary!=0x006E9B8A&&got.boundary!=0x006F8DD1&&got.boundary!=0x006F9152&&got.boundary!=0x006F9D13&&got.boundary!=0x006F9DAD&&got.boundary!=0x006F6DAC&&got.boundary!=0x007130A9&&got.boundary!=0x006F6DAC&&got.boundary!=0x006F5E02&&got.boundary!=0x006F6028&&got.boundary!=0x006F6040&&got.boundary!=0x006D6F70&&got.boundary!=0x006F0E2D&&got.boundary!=0x006F1AF2&&got.boundary!=0x006F1B43&&got.boundary!=0x00713B87&&got.boundary!=0x006F17C2&&got.boundary!=0x006F1462&&got.boundary!=0x006F161E&&got.boundary!=0x006F124F&&got.boundary!=0x006F0EA9&&got.boundary!=0x00713BB5&&got.boundary!=0x006F1EA6&&got.boundary!=0x006F235A&&got.boundary!=0x006F23CD&&got.boundary!=0x006F2685&&got.boundary!=0x006F131F&&got.boundary!=0x006F0E7A&&got.boundary!=0x006F1296&&got.boundary!=0x006F0E5D&&got.boundary!=0x006F39A5&&got.boundary!=0x006F39AF&&got.boundary!=0x0070030D&&got.boundary!=0x006FD2A1&&got.boundary!=0x006F605B&&got.boundary!=0x006F6ACC&&got.boundary!=0x006CDA13&&got.boundary!=0x006CD5DF&&got.boundary!=0x006B9BEC&&got.boundary!=0x006E86D0&&got.boundary!=0x006DF59D&&got.boundary!=0x006DF5C4&&got.boundary!=0x006DF7E4&&got.boundary!=0x006DFE06&&got.boundary!=0x006DFEA4&&got.boundary!=0x006C5985&&got.boundary!=0x006C598A&&got.boundary!=0x006C6297&&got.boundary!=0x006C626A&&got.boundary!=0x006C68D6&&got.boundary!=0x006C49E4&&got.boundary!=0x006C49DF&&got.boundary!=0x006C486B&&got.boundary!=0x006C4820&&got.boundary!=0x006C4290&&got.boundary!=0x006C6420&&got.boundary!=0x006C66A3&&got.boundary!=0x00540AF6&&got.boundary!=0x006C68D1&&got.boundary!=0x006C4316&&got.boundary!=0x006C68F3&&got.boundary!=0x00710AAF&&got.boundary!=0x00710BD1&&got.boundary!=0x00710C54&&got.boundary!=0x00712828&&got.boundary!=0x00713989&&got.boundary!=0x006F0CCF&&got.boundary!=0x00713AC8&&got.boundary!=0x00713B82&&got.boundary!=0x00713BB0&&got.boundary!=0x006C668E&&got.boundary!=0x0084B8B0&&got.boundary!=0x006E019D&&got.boundary!=0x006C56C6&&got.boundary!=0x006DF460&&got.boundary!=0x006C55DB&&got.boundary!=0x006C56F1&&got.boundary!=0x006C54A0&&got.boundary!=0x006D1210&&got.boundary!=0x007166D5&&got.boundary!=0x0071677C&&got.boundary!=0x0071691F&&got.boundary!=0x006F402E&&got.boundary!=0x006F40D9&&got.boundary!=0x0070FFE7&&got.boundary!=0x0070FF38&&got.boundary!=0x0070FC7B&&got.boundary!=0x0070FC80&&got.boundary!=0x0070FC0A&&got.boundary!=0x0070FBCC&&got.boundary!=0x0070EE33&&got.boundary!=0x0070EE2E&&got.boundary!=0x0070EC80&&got.boundary!=0x0070EDA6&&got.boundary!=0x0070ED8C&&got.boundary!=0x0071024E&&got.boundary!=0x0070ED5F&&got.boundary!=0x006FAB59&&got.boundary!=0x006CFD70&&got.boundary!=0x006FAB89&&got.boundary!=0x006C9CD0)) {os.exit(2)}
                for j in 0..<n {at:=int(u32le(locals[8+j*12:]));size:=int(u32le(locals[12+j*12:]));value:=u32le(locals[16+j*12:]);actual:u32
                    if at>=0xD00{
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
		expected_conditions:=u32le(row[32:]) == m.CONDITION_BOUNDARY ? 1 : active
        //006E1AA0 is reached within restart preparation after substitution
        // notices/captain update, before this root's energy/condition pass.
        if u32le(row[32:])==0x006E1AA0 {
            expected_conditions=0
            if got.energy_calls!=0||got.unit_advanced{fail(k,"coach boundary advanced the unit")}
        }
        // 006B9F5F can spend the remaining root time after a ball-adjust
        // exit and return before player condition preparation. Recorded clock,
        // RNG and physical/queue samples still have to match the native root.
        if series_full&&got.boundary==0&&got.unit_advanced&&got.energy_calls==active&&got.player_calls==0&&got.condition_calls==0&&s.fixture.arena[0x8EB2]!=0&&i32(got.clock_after)>i32(got.clock_before)+1{expected_conditions=0}
        if u32le(row[32:])==0x006DF460||u32le(row[32:])==0x006E1090||u32le(row[32:])==0x006E1415||u32le(row[32:])==0x006E1318 {
            expected_conditions=0
            if got.energy_calls!=0||got.unit_advanced{fail(k,"restart boundary advanced the unit")}
        }
        if u32le(row[32:])==0x006C486B||u32le(row[32:])==0x006C49E4||u32le(row[32:])==0x006C49DF||u32le(row[32:])==0x006C68D6||u32le(row[32:])==0x006C4820||u32le(row[32:])==0x006B9BEC||u32le(row[32:])==0x006E86D0||u32le(row[32:])==0x006DF59D||u32le(row[32:])==0x006DF5C4||u32le(row[32:])==0x006DF7E4||u32le(row[32:])==0x006DF8A0||u32le(row[32:])==0x006DFE06||u32le(row[32:])==0x006DFEA4||u32le(row[32:])==0x006C5985||u32le(row[32:])==0x006C598A||u32le(row[32:])==0x006C6297||u32le(row[32:])==0x006C626A||u32le(row[32:])==0x006C4290||u32le(row[32:])==0x006C6420||u32le(row[32:])==0x006C66A3||u32le(row[32:])==0x00540AF6||u32le(row[32:])==0x006C68D1||u32le(row[32:])==0x006C4316||u32le(row[32:])==0x006C68F3||u32le(row[32:])==0x006C668E||u32le(row[32:])==0x0084B8B0||u32le(row[32:])==0x0069EB50||u32le(row[32:])==0x006E019D||u32le(row[32:])==0x006C56C6||u32le(row[32:])==0x006DF460||u32le(row[32:])==0x006C55DB||u32le(row[32:])==0x006C56F1||u32le(row[32:])==0x006C54A0||u32le(row[32:])==0x006D1210||u32le(row[32:])==0x007166D5||u32le(row[32:])==0x0071677C||u32le(row[32:])==0x0071691F {
            // This root stops before clock/energy/condition preparation.
            expected_conditions=0
            if got.energy_calls!=0||got.unit_advanced{fail(k,"pre-clock boundary advanced the unit")}
        }
        if series_full&&got.return_code==2&&got.boundary==0{expected_conditions=0;if got.energy_calls!=0||got.condition_calls!=0{fail(k,"FT entered ordinary condition pass")}}
		if got.condition_calls != expected_conditions {fail(k, "condition count")}
	}
	if len(os.args) >= 4 {
		if observed_count>len(observed){fail(0,"RNG observation capacity")}
		trace := expected_rng_trace
		for record, j in observed[:min(observed_count,int(u32le(trace)))] {
			row := trace[4+j*20:]
			expected := r.State{crt = u32le(row), index = int(u32le(row[4:])), bias = u32le(row[8:])}
			if record.state != expected || record.bound != i32(u32le(row[12:])) || u32(record.precision) != u32le(row[16:]) {fmt.eprintln("RNG index", j, record, expected);fail(0, "ordered RNG entry")}
		}
		if observed_count != int(u32le(trace)) {fmt.eprintln("observed RNG", observed_count, "expected", u32le(trace));fail(0, "ordered RNG count")}
		fmt.printf("ordered_rng=%d mismatches=0\n", observed_count)
	}
	if rng_mismatch {fail(0,"RNG")}
    if len(series)>0{fmt.printf("live_root_returns_matched=%d\n",live_root_returns)}
    if live_queue_samples>0{fmt.printf("live-queue samples %d %d\n",live_queue_samples,live_queue_matches)}
    if live_physical_diagnostics{fmt.printf("live-physical samples %d\n",live_physical_samples)}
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
	fmt.printf("cases=%d guards=4 energy_calls=%d advanced=%d completed_ticks=%d full_arena=%v boundary_latch=true mismatches=0\n", count, energy_calls, advanced, completed, !prefix_only)
}

// Compare fields written by the regulation transition to the physical final
// arena. The full comparison still requires the remainder of the last root.
observe_regulation_projection :: proc(port, original: []u8) {
	pointer := m.read_u32(port, 0x4792)
	assert(pointer >= m.FIXTURE_BASE && pointer == m.read_u32(original, 0x4792))
	meta := int(pointer - m.FIXTURE_BASE)
	assert(meta + 0x44 < len(port))
	fmt.printf("live-regulation period %v\n", m.read_u16(port, 0x8ED4) == m.read_u16(original, 0x8ED4))
	fmt.printf("live-regulation score %v\n", port[meta+0x43] == original[meta+0x43] && port[meta+0x44] == original[meta+0x44])
	fmt.printf("live-regulation best_player %v\n", m.read_u32(port, 0x477A) == m.read_u32(original, 0x477A))
	fmt.printf("live-regulation reset_factors %v\n", m.read_u32(port, 0xF628) == m.read_u32(original, 0xF628) &&
		m.read_u32(port, 0xF62C) == m.read_u32(original, 0xF62C) &&
		m.read_u32(port, 0xF630) == m.read_u32(original, 0xF630))
	reserves := 0
	for player in 0..<40 {
		at := m.PLAYERS + player*m.STRIDE + 0x51
		if m.read_u32(port, at) == m.read_u32(original, at) {reserves += 1}
	}
	fmt.printf("live-regulation reserve_words %d\n", reserves)
}
