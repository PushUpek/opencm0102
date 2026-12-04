#+build !js
package legacy_iso

import "core:compress/deflate"
import "core:encoding/endian"
import "core:fmt"
import "core:os"
import "core:path/filepath"
import "core:strings"

// Pure-Odin ISO 9660 + InstallShield 5.x CAB extractor for Championship Manager 01/02.
// Reads only the required ISO headers, data1.hdr (~85 KB), and the subset of files
// inside data1.cab actually used by OpenCM0102 via random-access file reads (no full
// ISO buffering, zero external dependencies).

ISO_SECTOR_SIZE :: 2048
IS5_MAGIC       :: u32(0x28635349) // "ISc("
IS5_FLAG_COMPRESSED :: u16(0x04)
IS5_FLAG_INVALID    :: u16(0x08)

Progress_Callback :: proc(done, total: int, current_file: string, user_data: rawptr)

Extract_Options :: struct {
	include_qstart: bool,
	progress_cb:    Progress_Callback,
	user_data:      rawptr,
}

Extract_Result :: struct {
	ok:              bool,
	files_extracted: int,
	bytes_extracted: u64,
	error_msg:       string,
}

destroy_extract_result :: proc(res: ^Extract_Result) {
	delete(res.error_msg)
	res^ = {}
}

is_iso_path :: proc(path: string) -> bool {
	trimmed := strings.trim_space(path)
	trimmed = strings.trim(trimmed, "\"'")
	if len(trimmed) < 4 {return false}
	low := strings.to_lower(trimmed[len(trimmed)-4:], context.temp_allocator)
	return low == ".iso"
}

@(private)
u16_le :: proc(b: []u8, off: int) -> u16 {
	v, _ := endian.get_u16(b[off:off+2], .Little)
	return v
}

@(private)
u32_le :: proc(b: []u8, off: int) -> u32 {
	v, _ := endian.get_u32(b[off:off+4], .Little)
	return v
}

@(private)
cstr_at :: proc(b: []u8, off: int) -> (s: string, ok: bool) {
	if off < 0 || off >= len(b) {return "", false}
	end := off
	for end < len(b) && b[end] != 0 {
		end += 1
	}
	return string(b[off:end]), true
}

@(private)
read_exact_at :: proc(f: ^os.File, buf: []u8, offset: i64) -> bool {
	total := 0
	for total < len(buf) {
		n, err := os.read_at(f, buf[total:], offset + i64(total))
		if n <= 0 || err != nil {
			return false
		}
		total += n
	}
	return true
}

@(private)
ISO_Entry :: struct {
	offset: i64,
	size:   u32,
	found:  bool,
}

@(private)
find_iso_root_entries :: proc(f: ^os.File) -> (hdr_ent, cab_ent: ISO_Entry, err_msg: string) {
	pvd: [ISO_SECTOR_SIZE]u8
	if !read_exact_at(f, pvd[:], 16 * ISO_SECTOR_SIZE) {
		return {}, {}, "Failed to read ISO 9660 Primary Volume Descriptor."
	}
	if pvd[0] != 1 || string(pvd[1:6]) != "CD001" {
		return {}, {}, "Not a valid ISO 9660 CD-ROM image (missing CD001 signature)."
	}

	root_lba := u32_le(pvd[:], 156 + 2)
	root_len := u32_le(pvd[:], 156 + 10)
	if root_len == 0 || root_len > 16 * 1024 * 1024 {
		return {}, {}, "Invalid ISO 9660 root directory length."
	}

	dir_data := make([]u8, int(root_len), context.temp_allocator)
	if !read_exact_at(f, dir_data, i64(root_lba) * ISO_SECTOR_SIZE) {
		return {}, {}, "Failed to read ISO 9660 root directory."
	}

	pos := 0
	for pos < len(dir_data) {
		rec_len := int(dir_data[pos])
		if rec_len == 0 {
			pos = ((pos / ISO_SECTOR_SIZE) + 1) * ISO_SECTOR_SIZE
			continue
		}
		if pos + 33 > len(dir_data) || pos + rec_len > len(dir_data) {
			break
		}
		lba := u32_le(dir_data, pos + 2)
		size := u32_le(dir_data, pos + 10)
		name_len := int(dir_data[pos + 32])
		if pos + 33 + name_len <= len(dir_data) {
			raw_name := string(dir_data[pos+33 : pos+33+name_len])
			if semi := strings.index_byte(raw_name, ';'); semi >= 0 {
				raw_name = raw_name[:semi]
			}
			low := strings.to_lower(raw_name, context.temp_allocator)
			if low == "data1.hdr" {
				hdr_ent = ISO_Entry{offset = i64(lba) * ISO_SECTOR_SIZE, size = size, found = true}
			} else if low == "data1.cab" {
				cab_ent = ISO_Entry{offset = i64(lba) * ISO_SECTOR_SIZE, size = size, found = true}
			}
		}
		pos += rec_len
	}

	if !hdr_ent.found || !cab_ent.found {
		return {}, {}, "ISO does not contain InstallShield data1.hdr / data1.cab (not a CM 01/02 CD image)."
	}
	return hdr_ent, cab_ent, ""
}

@(private)
USED_PICTURES := [?]string{
	"boro3.rgn",
	"emp_397043.rgn",
	"board1.rgn",
	"team.rgn",
	"training.rgn",
	"transfer.rgn",
	"trophy.rgn",
	"referee.rgn",
}

@(private)
USED_SOUNDS := [?]string{
	"kickoff.wav",
	"goalmono.wav",
	"goal10.wav",
	"whist3.wav",
	"card.wav",
	"badfoul.wav",
	"chant50.wav",
}

@(private)
USED_DATA_EXACT := [?]string{
	"index.dat",
	"colour.dat",
	"player_setup.cfg",
	"fancluburls.txt",
	"game.mbr",
	"match.mbr",
	"logo.rgn",
	"default_pic.rgn",
}

@(private)
in_list :: proc(name_lower: string, list: []string) -> bool {
	for item in list {
		if name_lower == item {return true}
	}
	return false
}

@(private)
group_to_subdir :: proc(group_name: string) -> string {
	low := strings.to_lower(group_name, context.temp_allocator)
	if low == "cm3 data" || low == "si data" || low == "tactics" {
		return "Data"
	}
	if strings.has_prefix(low, "pictures") {
		return "Pictures"
	}
	if low == "sounds" {
		return "Sounds"
	}
	if strings.has_prefix(low, "~qs") {
		return "qstart"
	}
	return ""
}

@(private)
classify_cab_file :: proc(subdir, fname: string, include_qstart: bool) -> (dest_rel: string, keep: bool) {
	if len(fname) == 0 {return "", false}
	fl := strings.to_lower(fname, context.temp_allocator)

	// Explicitly skip unused/heavy files
	if fl == "language.ldb" || strings.has_suffix(fl, ".lng") || strings.has_suffix(fl, ".exe") || strings.has_suffix(fl, ".dll") {
		return "", false
	}

	if subdir == "Data" || subdir == "" {
		if in_list(fl, USED_DATA_EXACT[:]) || strings.has_suffix(fl, ".dat") || strings.has_suffix(fl, ".fnt") || strings.has_suffix(fl, ".pct") {
			return fmt.tprintf("Data/%s", fname), true
		}
	}
	if subdir == "Pictures" || subdir == "" {
		if in_list(fl, USED_PICTURES[:]) {
			return fmt.tprintf("Pictures/%s", fname), true
		}
	}
	if subdir == "Sounds" || subdir == "" {
		if in_list(fl, USED_SOUNDS[:]) {
			return fmt.tprintf("Sounds/%s", fname), true
		}
	}
	if include_qstart && (subdir == "qstart" || subdir == "") {
		if strings.has_suffix(fl, ".qst") {
			return fmt.tprintf("qstart/%s", fname), true
		}
	}
	return "", false
}

@(private)
Extract_Job :: struct {
	dest_rel:  string,
	flags:     u16,
	exp_size:  u32,
	comp_size: u32,
	data_off:  u32,
}

@(private)
decompress_is5_chunks :: proc(comp: []u8, expected_size: int, out_buf: ^[dynamic]u8, chunk_buf: ^[dynamic]u8) -> bool {
	clear(out_buf)
	reserve(out_buf, expected_size)

	pos := 0
	for pos + 2 <= len(comp) {
		clen := int(u16_le(comp, pos))
		pos += 2
		if clen == 0 {
			continue
		}
		if pos + clen > len(comp) {
			return false
		}
		chunk := comp[pos : pos+clen]
		pos += clen

		clear(chunk_buf)
		if err := deflate.decompress_raw_from_bytes(chunk_buf, chunk); err != nil {
			return false
		}
		append(out_buf, ..chunk_buf[:])
	}
	return len(out_buf) == expected_size
}

extract_cm0102_iso :: proc(iso_path, out_dir: string, opts: Extract_Options = {}, allocator := context.allocator) -> (res: Extract_Result) {
	f, open_err := os.open(iso_path, os.O_RDONLY)
	if open_err != nil {
		res.error_msg = fmt.aprintf("Cannot open ISO file: %s", iso_path, allocator = allocator)
		return res
	}
	defer os.close(f)

	hdr_ent, cab_ent, iso_err := find_iso_root_entries(f)
	if len(iso_err) > 0 {
		res.error_msg = strings.clone(iso_err, allocator)
		return res
	}

	if hdr_ent.size < 0x40 || hdr_ent.size > 16 * 1024 * 1024 {
		res.error_msg = strings.clone("Invalid data1.hdr size in ISO.", allocator)
		return res
	}

	hdr := make([]u8, int(hdr_ent.size))
	defer delete(hdr)
	if !read_exact_at(f, hdr, hdr_ent.offset) {
		res.error_msg = strings.clone("Failed to read data1.hdr from ISO.", allocator)
		return res
	}

	sig := u32_le(hdr, 0)
	ver := u32_le(hdr, 4)
	cab_ofs := int(u32_le(hdr, 12))
	if sig != IS5_MAGIC {
		res.error_msg = strings.clone("Invalid InstallShield cabinet signature in data1.hdr.", allocator)
		return res
	}
	major_ver := (ver >> 12) & 0xF
	if major_ver != 5 {
		res.error_msg = fmt.aprintf("Unsupported InstallShield version (0x%08x, expected v5.x).", ver, allocator = allocator)
		return res
	}
	if cab_ofs <= 0 || cab_ofs + 0x160 > len(hdr) {
		res.error_msg = strings.clone("Corrupted InstallShield CabDescriptor offset.", allocator)
		return res
	}

	cd := hdr[cab_ofs:]
	ft_ofs := int(u32_le(cd, 0x0C))
	dir_count := int(u32_le(cd, 0x1C))
	file_count := int(u32_le(cd, 0x28))
	ft_base := cab_ofs + ft_ofs
	if file_count <= 0 || file_count > 100000 || ft_base + (dir_count + file_count) * 4 > len(hdr) {
		res.error_msg = strings.clone("Corrupted InstallShield file table.", allocator)
		return res
	}

	// Map each file index to its InstallShield File Group destination subdir
	file_subdirs := make([]string, file_count)
	defer delete(file_subdirs)

	for bucket in 0..<71 {
		cur := int(u32_le(cd, 0x3E + bucket * 4))
		guard := 0
		for cur > 0 && cur + 12 <= len(cd) && guard < 256 {
			guard += 1
			name_ofs := int(u32_le(cd, cur))
			desc_ofs := int(u32_le(cd, cur + 4))
			next_ofs := int(u32_le(cd, cur + 8))
			if gname, ok := cstr_at(cd, name_ofs); ok && desc_ofs + 0x54 <= len(cd) {
				sub := group_to_subdir(gname)
				if len(sub) > 0 {
					first_f := int(u32_le(cd, desc_ofs + 0x4C))
					last_f := int(u32_le(cd, desc_ofs + 0x50))
					if first_f >= 0 && last_f >= first_f && last_f < file_count {
						for fi in first_f..=last_f {
							file_subdirs[fi] = sub
						}
					}
				}
			}
			cur = next_ofs
		}
	}

	// Collect files to extract
	jobs := make([dynamic]Extract_Job, 0, 128)
	defer {
		for j in jobs {delete(j.dest_rel)}
		delete(jobs)
	}

	for i in 0..<file_count {
		fd_rel := int(u32_le(hdr, ft_base + (dir_count + i) * 4))
		fd_off := ft_base + fd_rel
		if fd_off < 0 || fd_off + 0x2A > len(hdr) {
			continue
		}
		flags := u16_le(hdr, fd_off + 8)
		if (flags & IS5_FLAG_INVALID) != 0 {
			continue
		}
		exp_sz := u32_le(hdr, fd_off + 10)
		comp_sz := u32_le(hdr, fd_off + 14)
		data_off := u32_le(hdr, fd_off + 0x26)
		if exp_sz == 0 && comp_sz == 0 {
			continue
		}
		name_off := int(u32_le(hdr, fd_off))
		fname, ok := cstr_at(hdr, ft_base + name_off)
		if !ok || len(fname) == 0 {
			continue
		}

		dest_rel, keep := classify_cab_file(file_subdirs[i], fname, opts.include_qstart)
		if !keep {
			continue
		}
		append(&jobs, Extract_Job{
			dest_rel  = strings.clone(dest_rel),
			flags     = flags,
			exp_size  = exp_sz,
			comp_size = comp_sz,
			data_off  = data_off,
		})
	}

	if len(jobs) == 0 {
		res.error_msg = strings.clone("No Championship Manager 01/02 game files found inside data1.cab.", allocator)
		return res
	}

	// Ensure destination directories exist
	subdirs := [?]string{"Data", "Pictures", "Sounds", "qstart"}
	for sd in subdirs {
		if sd == "qstart" && !opts.include_qstart {continue}
		full_sub, _ := filepath.join({out_dir, sd}, context.temp_allocator)
		if err := os.make_directory_all(full_sub); err != nil {
			res.error_msg = fmt.aprintf("Failed to create output directory: %s", full_sub, allocator = allocator)
			return res
		}
	}

	comp_buf := make([dynamic]u8, 0, 256 * 1024)
	defer delete(comp_buf)
	out_buf := make([dynamic]u8, 0, 512 * 1024)
	defer delete(out_buf)
	chunk_buf := make([dynamic]u8, 0, 64 * 1024)
	defer delete(chunk_buf)

	for job, idx in jobs {
		if opts.progress_cb != nil {
			opts.progress_cb(idx, len(jobs), job.dest_rel, opts.user_data)
		}

		compressed := (job.flags & IS5_FLAG_COMPRESSED) != 0
		read_sz := int(compressed ? job.comp_size : job.exp_size)
		if u64(job.data_off) + u64(read_sz) > u64(cab_ent.size) {
			res.error_msg = fmt.aprintf("CAB read out of bounds for %s.", job.dest_rel, allocator = allocator)
			return res
		}

		resize(&comp_buf, read_sz)
		if !read_exact_at(f, comp_buf[:read_sz], cab_ent.offset + i64(job.data_off)) {
			res.error_msg = fmt.aprintf("Failed to read %s from data1.cab.", job.dest_rel, allocator = allocator)
			return res
		}

		payload: []u8
		if compressed {
			if !decompress_is5_chunks(comp_buf[:read_sz], int(job.exp_size), &out_buf, &chunk_buf) {
				res.error_msg = fmt.aprintf("Failed to decompress %s (expected %d bytes).", job.dest_rel, job.exp_size, allocator = allocator)
				return res
			}
			payload = out_buf[:]
		} else {
			payload = comp_buf[:read_sz]
		}

		dest_full, _ := filepath.join({out_dir, job.dest_rel}, context.temp_allocator)
		if err := os.write_entire_file(dest_full, payload); err != nil {
			res.error_msg = fmt.aprintf("Failed to write extracted file: %s", dest_full, allocator = allocator)
			return res
		}

		res.files_extracted += 1
		res.bytes_extracted += u64(len(payload))
	}

	if opts.progress_cb != nil {
		opts.progress_cb(len(jobs), len(jobs), "", opts.user_data)
	}
	res.ok = true
	return res
}
