# Ghidra annotations

The plan `research/ghidra-engine-annotations.json` names functions that already
have an Odin port. It is applied through GhidraMCP on port 8089.

```bash
python3 tools/ghidra/apply_annotations.py --dry-run
python3 tools/ghidra/apply_annotations.py            # applies + saves project
python3 tools/ghidra/apply_annotations.py --only 006cfe10 --force
```

Each entry renames the function (if needed), sets a plate comment with the port
files and contract link, and adds the tags `ported` and `stage5`. The script is
idempotent and rewrites `status`/`warnings` in the plan file.

Before a bulk apply, archive the project:

```bash
curl -s -X POST -H 'Content-Type: application/json' \
  -d '{"output_dir":".../build","output_name":"ghidra-cm-pre-g0"}' \
  http://127.0.0.1:8089/archive_project
```

The pre-G0 archive is `build/ghidra-cm-pre-g0.gar` (Ghidra-native GAR).

## Decompiler note

On 2026-10-25 the MCP decompiler was wedged: `force_decompile` and
`get_function_pcode` returned `Decompilation did not complete` for every tested
function, while disassembly worked. Killing the `decompile` child and
closing/reopening the program did not fix it. Annotation and disassembly
endpoints still work.

Fallback: the read-only copy of the project in `/tmp/cm-stage5-ghidra-readonly`
was decompiled successfully with stock headless Ghidra 12.2 using
`tools/ghidra/CMReadDecompile.java`. Until the GUI decompiler is restarted,
use that path for decompilation and MCP only for names, comments, tags,
xrefs and disassembly.
