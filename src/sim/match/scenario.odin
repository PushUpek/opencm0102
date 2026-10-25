package match

import "core:fmt"

import g "../geometry"
import n "../numeric"
import r "../random"
import rec "../records"

@(private)
arena_offset :: proc(s: ^Match_State, pointer: u32, size: int) -> (int, bool) {
	if pointer < FIXTURE_BASE {
		s.init.error = fmt.aprintf("pointer %#x below fixture base", pointer)
		return 0, false
	}
	at := int(pointer - FIXTURE_BASE)
	if at < 0 || at+size > ARENA_LEN {
		s.init.error = fmt.aprintf("pointer %#x size %d outside arena", pointer, size)
		return 0, false
	}
	return at, true
}

@(private)
read_u64 :: proc(b: []u8, at: int) -> u64 {
	return u64(read_u32(b, at)) | u64(read_u32(b, at+4))<<32
}

// Build the validated Choice_Caller_Input from the raw arena. This is an
// adapter for a captured decision-case snapshot, not a port of match creation.
// Missing optional sections are reported; invalid mandatory pointers fail.
build_model :: proc(s: ^Match_State) -> bool {
	a := s.fixture.arena[:]
	h := s.fixture.header[:]
	subject_ptr := read_u32(a, 0xf582)
	subject_at, subject_ok := arena_offset(s, subject_ptr, STRIDE)
	if !subject_ok {return false}
	if subject_at < PLAYERS || (subject_at-PLAYERS)%STRIDE != 0 || (subject_at-PLAYERS)/STRIDE >= 40 {
		s.init.error = fmt.aprintf("subject pointer %#x is not a roster slot", subject_ptr)
		return false
	}
	s.model.subject = u8((subject_at - PLAYERS) / STRIDE)
	s.model.match_side = a[0x8eae]
	s.model.state = i8(a[0x8ea9])
	s.model.source_x = i8(read_u32(h, 8))
	s.model.source_y = i8(read_u32(h, 12))
	s.model.selector = i8(read_u32(h, 16))
	s.model.random = r.State{crt = read_u32(h, 28), index = int(read_u32(h, 32)), bias = u32(read_u32(h, 36))}
	s.model.precision = n.Precision(read_u32(h, 4))
	if s.model.precision != .Bits_24 && s.model.precision != .Bits_53 && s.model.precision != .Bits_64 {
		s.init.error = fmt.aprintf("unsupported precision %v", s.model.precision)
		return false
	}
	outputs := read_u32(h, 20)
	s.model.initial_outputs = {u8(outputs), u8(outputs>>8), u8(outputs>>16), u8(outputs>>24)}
	s.model.line_af = a[0x8eaf]
	s.model.line_b0 = a[0x8eb0]
	s.model.match_angle = i16(read_u16(a, 0x8ed8))

	for &v, i in s.model.angles {v = i16(((i+203)*17) % 360)}
	s.model.class_ids = {101, 102, 103, 104, 105, 106, 201, 202, 203}

	for &player, i in s.model.players {
		at := PLAYERS + i*STRIDE
		copy(player.data[:], a[at:at+STRIDE])
		record_ptr := read_u32(a, at+0x69)
		if record_ptr == 0 {
			player.record = 0
			continue
		}
		record_at, record_ok := arena_offset(s, record_ptr, 110)
		if !record_ok {return false}
		if record_at < 0x14000 || (record_at-0x14000)%110 != 0 || (record_at-0x14000)/110 >= 40 {
			s.init.error = fmt.aprintf("record pointer %#x is not a record slot", record_ptr)
			return false
		}
		player.record = u32((record_at - 0x14000) / 110 + 1)
	}

	aux_ptr := read_u32(a, subject_at+0x6d)
	if aux_ptr != 0 {
		aux_at, aux_ok := arena_offset(s, aux_ptr, 0x3c)
		if aux_ok {
			s.model.players[s.model.subject].aux30 = i8(a[aux_at+0x30])
			s.model.players[s.model.subject].aux3b = i8(a[aux_at+0x3b])
		}
	}
	record_ptr := read_u32(a, subject_at+0x69)
	if record_ptr != 0 {
		record_at, _ := arena_offset(s, record_ptr, 110)
		s.model.source_trait = i8(a[record_at+0x5b])
		class_ptr := read_u32(a, record_at+0x1a)
		if class_ptr != 0 {
			class_at, class_ok := arena_offset(s, class_ptr, 4)
			if class_ok {
				s.model.class_present = true
				s.model.class_id = i32(read_u32(a, class_at))
			}
		}
		relation_ptr := read_u32(a, record_at+0x65)
		if relation_ptr != 0 {
			rel_at, rel_ok := arena_offset(s, relation_ptr, 0x34)
			if rel_ok {
				s.model.relations.present = true
				for j in 0..<3 {
					pos_ptr := read_u32(a, rel_at+0x1c+j*4)
					neg_ptr := read_u32(a, rel_at+0x28+j*4)
					if pos_ptr != 0 {
						if at, ok := arena_offset(s, pos_ptr, 110); ok {
							s.model.relations.positive[j] = u32((at-0x14000)/110 + 1)
						}
					}
					if neg_ptr != 0 {
						if at, ok := arena_offset(s, neg_ptr, 110); ok {
							s.model.relations.negative[j] = u32((at-0x14000)/110 + 1)
						}
					}
				}
			}
		}
	}

	for side in 0..<2 {
		tactics_ptr := read_u32(a, 0x8ebc+side*4)
		tactics_at, tactics_ok := arena_offset(s, tactics_ptr, 22)
		if !tactics_ok {return false}
		for j in 0..<11 {
			s.model.tactics[side][j] = read_u16(a, tactics_at+j*2)
		}
		for j in 0..<256 {
			s.model.flags[side][j] = read_u64(a, 0xaa6d+side*0x18e3+(j-128)*8)
		}
		s.model.match_tactics[side] = read_u32(a, 0x9766+side*0x18e3)

		roster_ptr := read_u32(a, 0x9032+side*208+0x23)
		roster_at, roster_ok := arena_offset(s, roster_ptr, 20*STRIDE)
		if roster_ok {
			for j in 0..<20 {
				at := roster_at + j*STRIDE
				record := read_u32(a, at+0x69)
				if record != 0 {
					if rec_at, ok := arena_offset(s, record, 110); ok {
						s.model.roster_records[side][j] = u32((rec_at-0x14000)/110 + 1)
					}
				}
				s.model.roster_slots[side][j] = i8(a[at+0x19])
			}
		} else {
			s.init.missing[s.init.missing_count] = "roster"
			s.init.missing_count += 1
		}

		for j in 0..<108 {
			base := 0x215e + j*90
			count := i8(a[base+0x58+side])
			s.model.cells[side][j].count = count
			for t in 0..<max(0, min(11, int(count))) {
				pointer := read_u32(a, base+side*44+t*4)
				at, ok := arena_offset(s, pointer, STRIDE)
				if !ok {return false}
				if at < PLAYERS || (at-PLAYERS)%STRIDE != 0 || (at-PLAYERS)/STRIDE >= 40 {
					s.init.error = fmt.aprintf("cell %d pointer %#x is not a roster slot", j, pointer)
					return false
				}
				s.model.cells[side][j].ids[t] = u8((at - PLAYERS) / STRIDE)
			}
		}
	}

	// Two base clubs and the shared entry table; the captured case is not the
	// generated-club variant used by some corpus rows.
	for i in 0..<2 {
		at := 0x16000 + i*581
		s.clubs[i].id = i32(read_u32(a, at))
		parent := read_u32(a, at+0x53)
		if parent != 0 {
			if parent_at, ok := arena_offset(s, parent, 4); ok {
				s.clubs[i].parent_id = i32(read_u32(a, parent_at))
			}
		}
		s.clubs[i].competition = -1
	}
	for &v, i in s.mapping {v = u32(i) + 2}
	entries_ptr := read_u32(a, 0x10801)
	entries_at, entries_ok := arena_offset(s, entries_ptr, 96*145)
	if entries_ok {
		for &v, i in s.entries {
			v = {i32(read_u32(a, entries_at+i*145+0x56)), i32(read_u32(a, entries_at+i*145+0x5a))}
		}
	} else {
		s.init.missing[s.init.missing_count] = "entries"
		s.init.missing_count += 1
	}

	meta_ptr := read_u32(a, 0x4792)
	meta_at, meta_ok := arena_offset(s, meta_ptr, 0x42)
	if meta_ok {
		context_ptr := read_u32(a, meta_at+0x14)
		if context_ptr != 0 {
			if context_at, ok := arena_offset(s, context_ptr, 0x6b); ok {
				s.model.has_context = true
				s.model.context_word = i16(read_u16(a, context_at+0x69))
			}
		}
	} else {
		s.init.missing[s.init.missing_count] = "meta"
		s.init.missing_count += 1
	}

	for side in 0..<2 {
		subject := u32(0)
		if meta_ok {
			club_ptr := read_u32(a, meta_at+0x1c+side*4)
			if club_ptr >= 0x16000 && (club_ptr-0x16000)%581 == 0 && (club_ptr-0x16000)/581 < 2 {
				subject = (club_ptr - 0x16000) / 581
			}
		}
		mode: i32 = 0
		if meta_ok && a[meta_at+0x40+side] == 0 {mode = 1}
		s.model.external[side] = rec.External_Input{
			clubs = s.clubs[:2],
			competitions = s.competitions[:0],
			availability = s.availability[:0],
			generated = s.mapping[:0],
			entries = s.entries[:],
			record_count = 40,
			base_count = 64,
			generated_count = 0,
			year = 2026,
			subject = subject,
			selector = 0,
			mode = mode,
		}
	}
	return true
}
