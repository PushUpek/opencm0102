package match

import g "../geometry"
import n "../numeric"
import r "../random"

Link_Candidate_Result :: struct {player: int, boundary: u32, ok: bool}

@(private)
link_distance :: proc(x, y, tx, ty: int) -> f32 {
	dx, dy := i8(abs(x-tx)), i8(abs(y-ty))
	if dx < 0 || dx > 8 || dy < 0 || dy > 11 {return 1000}
	bits := g.DISTANCE_BITS
	return transmute(f32)bits[int(dy)*9+int(dx)]
}

@(private)
link_pointer :: proc(a: []u8, field, size: int) -> (int, bool) {
	p := read_u32(a, field)
	if p < FIXTURE_BASE || u64(p-FIXTURE_BASE)+u64(size) > u64(len(a)) {return 0, false}
	return int(p-FIXTURE_BASE), true
}

@(private)
link_goal :: proc(s: ^Match_State, p: int) -> (u8, bool) {
	a := s.fixture.arena[:]
	side, x, y := a[p+0x27], i8(a[p+0x102]), i8(a[p+0x103])
	if side > 1 || x < 0 || x > 8 || y < 0 || y > 11 {return 0, false}
	if g.position_half(side, y) {return 0, true}
	bucket := i8(a[0x215E+(int(y)+int(x)*12)*90+0x58+int(side==0)])
	if bucket != 0 {return 0, true}
	if !s.angles_known {return 0, false}
	view := arena_state(a);if !view.ok {return 0, false}
	index := (4-int(x))*24+(side == 0 ? 11 : 0)-int(y)+203
	if index < 0 || index >= 407 {return 0, false}
	result, valid := g.goal_predicate({state = view.state, subject_index = u8((p-PLAYERS)/STRIDE), blocked_count = bucket, current_angle = i16(read_u16(a,p+0x19A)), target_angle = s.model.angles[index], precision = s.model.precision})
	return result.value, valid
}

@(private)
link_relation :: proc(a: []u8, p, candidate: int) -> (i32, bool) {
	source, source_ok := link_pointer(a,p+0x69,110)
	other, other_ok := link_pointer(a,candidate+0x69,110)
	aux, aux_ok := link_pointer(a,candidate+0x6D,70)
	if !source_ok || !other_ok || !aux_ok {return 0, false}
	field := 9
	if read_u32(a,source+0x1A) != read_u32(a,other+0x1A) {
		field = 13
		meta, meta_ok := link_pointer(a,0x4792,80);if !meta_ok {return 0, false}
		first, second := read_u32(a,meta+0x1C), read_u32(a,meta+0x20)
		if first != 0 && second != 0 {
			left, left_ok := link_pointer(a,meta+0x1C,0x57)
			right, right_ok := link_pointer(a,meta+0x20,0x57)
			if !left_ok || !right_ok {return 0, false}
			if read_u32(a,left+0x53) == read_u32(a,right+0x53) {field = 11}
		}
	}
	return i32(i16(read_u16(a,aux+field)))/100-50, true
}

// Both score blocks preserve each x87 operation and each __ftol separately.
@(private)
link_score :: proc(s: ^Match_State, table: []i32, p, q: int, own_goal, target_distance: f32, crowd: i32, carrier: bool) -> (score: i32, immediate, ok: bool) {
	a := s.fixture.arena[:];pc := s.model.precision
	d, _ := n.sb_f32(transmute(u32)own_goal)
	t, _ := n.sb_f32(transmute(u32)target_distance)
	draw, valid := r.bounded(&s.model.random,table,(21-i32(i8(a[p+0x10A])))*5,pc);if !valid {return 0,false,false}
	score = draw
	bonus := n.sb_ftol(n.sb_sub(n.sb_int(225),n.sb_mul(d,n.sb_int(10),pc),pc))
	if carrier && own_goal < 5 && a[q+0x109] != 0 {score += bonus}
	field := 0xAD;if carrier {field = 0xB1}
	draw, valid = r.bounded(&s.model.random,table,30,pc);if !valid {return 0,false,false}
	if f32(draw) < transmute(f32)read_u32(a,q+field) {
		draw, valid = r.bounded(&s.model.random,table,30,pc);if !valid {return 0,false,false}
		if f32(draw) < transmute(f32)read_u32(a,p+field) {score += bonus}
	}
	count := i32(i8(a[q+0x101]));score -= count*100
	goal, goal_ok := link_goal(s,q);if !goal_ok {return 0,false,false}
	previous := read_u32(a,p+0x1AA) == FIXTURE_BASE+u32(q)
	if goal != 0 {
		if previous {return 0,true,true};score += 175
	} else if previous {
		draw, valid = r.bounded(&s.model.random,table,count+1,pc);if !valid {return 0,false,false}
		if draw == 0 {
			if carrier || read_u32(a,0xF582) == FIXTURE_BASE+u32(q) || read_u32(a,0xF57A) == FIXTURE_BASE+u32(q) {return 0,true,true}
			score += 20
		}
	}
	score += (i32(a[q+0xB])+i32(a[q+0xA])+(carrier ? 20 : 10))*10
	score -= n.sb_ftol(n.sb_sub(n.sb_mul(d,d,pc),n.sb_int(100),pc))
	score -= n.sb_ftol(n.sb_mul(n.sb_int(i32(a[q+0x10])),n.sb_f64(0xC01E000000000000),pc))
	score -= n.sb_ftol(n.sb_mul(n.sb_mul(t,t,pc),n.sb_int(50),pc))
	condition := i32(i16(read_u16(a,q+0x35)))
	if carrier {
		score += condition/200-crowd*crowd*crowd
	} else {
		score -= crowd*crowd
		score -= n.sb_ftol(n.sb_sub(n.sb_int(180),n.sb_mul(n.sb_int(condition),n.sb_f64(0x3F9EB851EB851EB8),pc),pc))
		role := role_query(a,0,q)
		if role&0x20 != 0 && role&0x880 == 0 {
			aux, aux_ok := link_pointer(a,q+0x6D,70);if !aux_ok {return 0,false,false}
			score += i32(i8(a[aux+0x1A]))*10
		} else {
			secondary := role_query_secondary(a,0,q)
			// 006BCA33/59/77 skip the secondary bonus when the primary
			// already has one of these roles; only a secondary-only role adds 125.
			primary_special := role == 0x140 || role == 0x240 || role == 0x440
			if !primary_special && (secondary == 0x140 || secondary == 0x240 || secondary == 0x440) {score += 125
			} else {
				side := int(a[q+0x27])
				flag := a[6+side] != 0
				if read_u32(a,0x9766+side*0x18E3)&0x1000 == 0 {
					bits, bits_ok := tactic_role_bits(a,q);if !bits_ok {return 0,false,false};flag = bits&0x800000 != 0
				}
				if flag {score += 40}
			}
		}
	}
	relation, relation_ok := link_relation(a,p,q);if !relation_ok {return 0,false,false}
	return score+relation,false,true
}

@(private)
link_crowd :: proc(a: []u8, side, x, y: int) -> i32 {
	count := i8(0)
	for j in side*20..<side*20+20 {
		p := PLAYERS+j*STRIDE
		if i8(a[p+0x19]) < 0 || role_query(a,0,p) == 1 {continue}
		distance := link_distance(int(i8(a[p+0x102])),int(i8(a[p+0x103])),x,y)
		if distance == 0 {count = i8(i32(count)+3)} else if distance <= 1.5 {count = i8(i32(count)+1)}
	}
	return i32(count)
}

// Complete 006BC030 selection order: optional carrier candidate, then 3x3
// cells, each in its stored order. The maximum compares signed 16-bit scores.
link_candidate :: proc(s: ^Match_State, table: []i32, p: int) -> Link_Candidate_Result {
	a := s.fixture.arena[:]
	bits, bits_ok := role_bits_byte(a,0,p);if !bits_ok {return {boundary=0x005B57C0}}
	if bits&1 != 0 {return {player = -1,ok = true}}
	if bits&4 != 0 && !s.registry_known {return {boundary=0x007160F0}}
	identities: []Registry_Identity;if s.registry_known {identities = s.registry_identities[:]}
	direct, found, direct_ok := find_role_player(a,p,0,identities);if !direct_ok {return {boundary=0x007160F0}}
	if found && i8(a[direct+0x19]) >= 0 {return {player=direct,ok=true}}
	tx, ty, cell_ok := tactic_cell_resolve(a,p);if !cell_ok {return {boundary=0x006C2BE0}}
	side := int(a[p+0x27]);if side > 1 {return {boundary=0x006BC030}}
	opponent := 1-side
	best, best_score := -1,i16(0)
	carrier := -1
	if pointer := read_u32(a,0xF582);pointer != 0 {
		var_ok: bool;carrier,var_ok = link_pointer(a,0xF582,STRIDE);if !var_ok {return {boundary=0x006BC030}}
	}
	for row in int(i8(ty))-2..=int(i8(ty))+1 {
		if row != int(i8(ty))-2 && (row < 0 || row >= 12) {continue}
		for column in int(i8(tx))-1..=int(i8(tx))+1 {
			special := row == int(i8(ty))-2
			candidates: [11]int;count := 0
			x,y := column,row
			if special {
				if column != int(i8(tx))-1 || carrier < 0 {continue}
				if link_distance(int(i8(a[carrier+0x102])),int(i8(a[carrier+0x103])),int(i8(a[p+0x102])),int(i8(a[p+0x103]))) > 2 {continue}
				x,y = int(i8(a[carrier+0x102])),int(i8(a[carrier+0x103]))
				candidates[0] = carrier;count = 1
			} else {
				if column < 0 || column >= 9 {continue}
				cell := 0x215E+(row+column*12)*90
				count = int(i8(a[cell+0x58+opponent]));if count < 0 || count > 11 {return {boundary=0x006BC030}}
				for j in 0..<count {
					q, valid := link_pointer(a,cell+(opponent*11+j)*4,STRIDE);if !valid {return {boundary=0x006BC030}}
					candidates[j] = q
				}
			}
			distance := link_distance(x,y,int(i8(tx)),int(i8(ty)))
			crowd := link_crowd(a,opponent,x,y)
			goal_distance := link_distance(x,y,4,side == 0 ? 0 : 11)+f32(5)
			for q in candidates[:count] {
				if (!special && q == carrier) || i8(a[q+0x101]) == 3 {continue}
				if a[p+0x10A] != 0 && g.position_half(a[q+0x27],i8(a[q+0x103])) && (side == 0 ? i8(ty) < 6 : i8(ty) >= 6) {continue}
				if !special && q != carrier && read_u32(a,0xF57A) != FIXTURE_BASE+u32(q) {
					offset, valid := goal_side_offset(a,q);if !valid {return {boundary=0x00715F30}}
					limit := i8(1);if read_u32(a,0x9766+side*0x18E3)&0x400 != 0 && a[p+0x10A] != 0 {limit=0}
					if offset >= limit {continue}
				}
				score, immediate, valid := link_score(s,table,p,q,goal_distance,distance,crowd,special)
				if !valid {return {boundary=0x006BC030}}
				if immediate {return {player=q,ok=true}}
				if best < 0 || best_score < i16(score) {best,best_score = q,i16(score)}
			}
		}
	}
	return {player=best,ok=true}
}
