"use strict";

(function () {
  const DB_NAME = "OpenCM0102_DB";
  const DB_VERSION = 1;

  const USED_PICTURES = new Set([
    "boro3.rgn",
    "emp_397043.rgn",
    "board1.rgn",
    "team.rgn",
    "training.rgn",
    "transfer.rgn",
    "trophy.rgn",
    "referee.rgn",
  ]);

  const USED_SOUNDS = new Set([
    "kickoff.wav",
    "goalmono.wav",
    "goal10.wav",
    "whist3.wav",
    "card.wav",
    "badfoul.wav",
    "chant50.wav",
  ]);

  const USED_DATA_EXACT = new Set([
    "index.dat",
    "colour.dat",
    "player_setup.cfg",
    "fancluburls.txt",
    "game.mbr",
    "match.mbr",
    "logo.rgn",
    "default_pic.rgn",
  ]);

  let dbPromise = null;
  let cachedFolderLabel = "";

  function setOverlay(visible, title, detail, pct) {
    const el = document.getElementById("loading-overlay");
    if (!el) return;
    el.style.display = visible ? "flex" : "none";
    const tEl = document.getElementById("loading-title");
    const dEl = document.getElementById("loading-detail");
    const bEl = document.getElementById("loading-bar-fill");
    if (tEl && title !== undefined) tEl.textContent = title;
    if (dEl && detail !== undefined) dEl.textContent = detail;
    if (bEl && pct !== undefined) bEl.style.width = Math.max(0, Math.min(100, pct)) + "%";
  }

  function openDB() {
    if (dbPromise) return dbPromise;
    dbPromise = new Promise((resolve, reject) => {
      const req = indexedDB.open(DB_NAME, DB_VERSION);
      req.onupgradeneeded = (ev) => {
        const db = ev.target.result;
        if (!db.objectStoreNames.contains("meta")) db.createObjectStore("meta");
        if (!db.objectStoreNames.contains("game_files")) db.createObjectStore("game_files");
        if (!db.objectStoreNames.contains("saves")) db.createObjectStore("saves");
      };
      req.onsuccess = () => resolve(req.result);
      req.onerror = () => reject(req.error);
    });
    return dbPromise;
  }

  async function idbGet(storeName, key) {
    const db = await openDB();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(storeName, "readonly");
      const req = tx.objectStore(storeName).get(key);
      req.onsuccess = () => resolve(req.result);
      req.onerror = () => reject(req.error);
    });
  }

  async function idbPut(storeName, key, value) {
    const db = await openDB();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(storeName, "readwrite");
      tx.objectStore(storeName).put(value, key);
      tx.oncomplete = () => resolve();
      tx.onerror = () => reject(tx.error);
    });
  }

  async function idbPutBatch(storeName, entries) {
    if (!entries || entries.length === 0) return;
    const db = await openDB();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(storeName, "readwrite");
      const store = tx.objectStore(storeName);
      for (const [key, value] of entries) {
        store.put(value, key);
      }
      tx.oncomplete = () => resolve();
      tx.onerror = () => reject(tx.error);
      tx.onabort = () => reject(tx.error || new Error("IndexedDB batch transaction aborted"));
    });
  }

  async function idbDelete(storeName, key) {
    const db = await openDB();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(storeName, "readwrite");
      tx.objectStore(storeName).delete(key);
      tx.oncomplete = () => resolve();
      tx.onerror = () => reject(tx.error);
    });
  }

  async function idbClear(storeName) {
    const db = await openDB();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(storeName, "readwrite");
      tx.objectStore(storeName).clear();
      tx.oncomplete = () => resolve();
      tx.onerror = () => reject(tx.error);
    });
  }

  async function idbGetAllEntries(storeName) {
    const db = await openDB();
    return new Promise((resolve, reject) => {
      const entries = [];
      const tx = db.transaction(storeName, "readonly");
      const req = tx.objectStore(storeName).openCursor();
      req.onsuccess = (ev) => {
        const cursor = ev.target.result;
        if (cursor) {
          entries.push([cursor.key, cursor.value]);
          cursor.continue();
        } else {
          resolve(entries);
        }
      };
      req.onerror = () => reject(req.error);
    });
  }

  function ensureFSDir(FS, dirPath) {
    const parts = dirPath.split("/").filter(Boolean);
    let cur = "";
    for (const p of parts) {
      cur += "/" + p;
      try {
        FS.mkdir(cur);
      } catch (_) {
        // Already exists
      }
    }
  }

  function writeFSFile(FS, fullPath, bytes) {
    const idx = fullPath.lastIndexOf("/");
    if (idx > 0) {
      ensureFSDir(FS, fullPath.slice(0, idx));
    }
    const u8 = bytes instanceof Uint8Array ? bytes : new Uint8Array(bytes);
    FS.writeFile(fullPath, u8);
  }

  function removeFSRecursive(FS, path) {
    let stat;
    try {
      stat = FS.stat(path);
    } catch (_) {
      return;
    }
    if (FS.isDir(stat.mode)) {
      for (const name of FS.readdir(path)) {
        if (name === "." || name === "..") continue;
        removeFSRecursive(FS, path + "/" + name);
      }
      try {
        FS.rmdir(path);
      } catch (_) {}
    } else {
      try {
        FS.unlink(path);
      } catch (_) {}
    }
  }

  // Filter original CM 01/02 folder to only the ~75 MB needed by OpenCM0102
  // (skips qstart/, patch/, History/, language.ldb, .exe, unused pictures & sounds).
  function classifyGameFile(relPath) {
    const clean = relPath.replace(/\\/g, "/").replace(/^\/+/, "");
    const parts = clean.split("/").filter(Boolean);
    if (parts.length === 0) return null;

    // Case A: User picked Data/ directory directly (e.g. "index.dat", "club.dat")
    if (parts.length === 1) {
      const f = parts[0];
      const fl = f.toLowerCase();
      if (USED_DATA_EXACT.has(fl)) return "Data/" + fl;
      if (fl.endsWith(".dat") || fl.endsWith(".fnt") || fl.endsWith(".pct")) {
        return "Data/" + f;
      }
      return null;
    }

    // Case B: User picked CM0102 root folder (e.g. "Data/club.dat", "Pictures/Boro3.RGN")
    // Also tolerate one extra wrapper folder (e.g. "CM0102/Data/club.dat")
    let sub = parts[0].toLowerCase();
    let rest = parts.slice(1);
    if (sub !== "data" && sub !== "pictures" && sub !== "sounds" && parts.length >= 3) {
      sub = parts[1].toLowerCase();
      rest = parts.slice(2);
    }
    if (rest.length !== 1) return null;

    const fname = rest[0];
    const fl = fname.toLowerCase();

    if (sub === "data") {
      if (fl === "language.ldb" || fl.endsWith(".lng") || fl.endsWith(".exe")) return null;
      if (USED_DATA_EXACT.has(fl)) return "Data/" + fl;
      if (fl.endsWith(".dat") || fl.endsWith(".fnt") || fl.endsWith(".pct")) {
        return "Data/" + fname;
      }
      return null;
    }
    if (sub === "pictures") {
      if (USED_PICTURES.has(fl)) return "Pictures/" + fname;
      return null;
    }
    if (sub === "sounds") {
      if (USED_SOUNDS.has(fl)) return "Sounds/" + fname;
      return null;
    }
    return null;
  }

  async function requestPersistentStorage() {
    try {
      if (navigator.storage && navigator.storage.persist) {
        await navigator.storage.persist();
      }
    } catch (_) {}
  }

  async function checkQuota(estimatedBytes) {
    try {
      if (navigator.storage && navigator.storage.estimate) {
        const est = await navigator.storage.estimate();
        if (est && typeof est.quota === "number" && typeof est.usage === "number") {
          const avail = est.quota - est.usage;
          if (avail < estimatedBytes) {
            const availMB = Math.round(avail / (1024 * 1024));
            const needMB = Math.round(estimatedBytes / (1024 * 1024));
            alert(
              `Not enough browser storage space (available: ${availMB} MB, needed: ~${needMB} MB).\n` +
                "If you are in Private/Incognito mode, try a normal browser window."
            );
            return false;
          }
        }
      }
    } catch (_) {}
    return true;
  }

  async function hydrateAll(FS) {
    ensureFSDir(FS, "/config");
    ensureFSDir(FS, "/saves");
    ensureFSDir(FS, "/databases");
    await requestPersistentStorage();

    try {
      const label = await idbGet("meta", "folder_label");
      if (typeof label === "string") cachedFolderLabel = label;

      const cfg = await idbGet("meta", "config_ini");
      if (typeof cfg === "string" && cfg.length > 0) {
        writeFSFile(FS, "/config/config.ini", new TextEncoder().encode(cfg));
      }

      const hof = await idbGet("meta", "hof_txt");
      if (typeof hof === "string" && hof.length > 0) {
        writeFSFile(FS, "/config/opencm0102-hof.txt", new TextEncoder().encode(hof));
      }

      const gameEntries = await idbGetAllEntries("game_files");
      if (gameEntries.length > 0) {
        setOverlay(true, "Loading CM 01/02 from Browser Storage...", `0 / ${gameEntries.length} files`, 15);
        ensureFSDir(FS, "/game");
        for (let i = 0; i < gameEntries.length; i++) {
          const [relPath, buf] = gameEntries[i];
          const fsTarget = relPath.startsWith("databases/") ? "/" + relPath : "/game/" + relPath;
          writeFSFile(FS, fsTarget, buf);
          if (i % 15 === 0 || i === gameEntries.length - 1) {
            const pct = 15 + Math.round(((i + 1) / gameEntries.length) * 75);
            setOverlay(true, "Loading CM 01/02 from Browser Storage...", `${i + 1} / ${gameEntries.length} files`, pct);
          }
        }
      }

      const saveEntries = await idbGetAllEntries("saves");
      for (const [name, rec] of saveEntries) {
        if (rec && rec.data) {
          writeFSFile(FS, "/saves/" + name, rec.data);
        }
      }
    } catch (err) {
      console.error("[OpenCMStorage] hydrateAll failed:", err);
    }
  }

  async function importFilePairs(folderLabel, pairs) {
    // pairs: Array<{ destPath: string, getBuffer: () => Promise<ArrayBuffer>, size?: number }>
    if (!pairs || pairs.length === 0) {
      alert(
        "No valid Championship Manager 01/02 files found in the selected folder.\n" +
          "Please select your CM 01/02 installation folder containing Data/index.dat and Data/*.dat."
      );
      return;
    }

    const totalSize = pairs.reduce((acc, p) => acc + (p.size || 0), 0);
    if (totalSize > 0 && !(await checkQuota(totalSize + 10 * 1024 * 1024))) {
      return;
    }

    const FS = window.Module && window.Module.FS;
    if (!FS) return;

    setOverlay(true, "Importing CM 01/02 Files to IndexedDB...", `Preparing ${pairs.length} files...`, 5);
    try {
      await requestPersistentStorage();
      await idbClear("game_files");
      removeFSRecursive(FS, "/game");
      ensureFSDir(FS, "/game");

      const IDB_BATCH_FILES = 24;
      const IDB_BATCH_BYTES = 16 * 1024 * 1024;
      let pendingBatch = [];
      let pendingBatchBytes = 0;
      let totalBytes = 0;

      for (let i = 0; i < pairs.length; i++) {
        const item = pairs[i];
        const ab = await item.getBuffer();
        const u8 = new Uint8Array(ab);
        totalBytes += u8.byteLength;
        writeFSFile(FS, "/game/" + item.destPath, u8);
        pendingBatch.push([item.destPath, ab]);
        pendingBatchBytes += u8.byteLength;

        const isLast = i === pairs.length - 1;
        if (pendingBatch.length >= IDB_BATCH_FILES || pendingBatchBytes >= IDB_BATCH_BYTES || isLast) {
          await idbPutBatch("game_files", pendingBatch);
          pendingBatch = [];
          pendingBatchBytes = 0;
        }

        if (i % 4 === 0 || isLast) {
          const pct = 5 + Math.round(((i + 1) / pairs.length) * 90);
          const mb = (totalBytes / (1024 * 1024)).toFixed(1);
          setOverlay(
            true,
            "Caching CM 01/02 Files in Browser IndexedDB...",
            `${i + 1} / ${pairs.length} files (${mb} MB)`,
            pct
          );
        }
      }

      cachedFolderLabel = folderLabel || "CM 01/02";
      await idbPutBatch("meta", [
        ["folder_label", cachedFolderLabel],
        ["imported_at", Date.now()],
      ]);

      setOverlay(false);
      if (window.Module && window.Module._web_on_game_files_ready) {
        window.Module._web_on_game_files_ready(0);
      }
    } catch (err) {
      setOverlay(false);
      console.error("[OpenCMStorage] import failed:", err);
      alert("Failed to cache game files in IndexedDB: " + (err && err.message ? err.message : String(err)));
    }
  }

  async function collectFromDirectoryHandle(dirHandle, prefix, out) {
    for await (const [name, handle] of dirHandle.entries()) {
      const rel = prefix ? prefix + "/" + name : name;
      if (handle.kind === "directory") {
        const low = name.toLowerCase();
        // Only descend into relevant directories (skip qstart, patch, History, Editor)
        if (
          prefix === "" ||
          low === "data" ||
          low === "pictures" ||
          low === "sounds"
        ) {
          if (low !== "qstart" && low !== "patch" && low !== "history" && low !== "editor") {
            await collectFromDirectoryHandle(handle, rel, out);
          }
        }
      } else if (handle.kind === "file") {
        const dest = classifyGameFile(rel);
        if (dest) {
          const file = await handle.getFile();
          out.push({
            destPath: dest,
            size: file.size,
            getBuffer: () => file.arrayBuffer(),
          });
        }
      }
    }
  }

  function pickGameFolderFallbackInput() {
    const input = document.createElement("input");
    input.type = "file";
    input.webkitdirectory = true;
    input.setAttribute("webkitdirectory", "");
    input.setAttribute("directory", "");
    input.multiple = true;
    input.style.position = "fixed";
    input.style.left = "-9999px";
    input.style.top = "-9999px";
    document.body.appendChild(input);
    const cleanup = () => {
      if (input.parentNode) input.parentNode.removeChild(input);
    };
    input.addEventListener("change", async () => {
      const files = Array.from(input.files || []);
      cleanup();
      if (files.length === 0) return;

      const firstRel = files[0].webkitRelativePath || "";
      const rootName = firstRel.includes("/") ? firstRel.split("/")[0] : "CM 01/02";
      const pairs = [];
      for (const f of files) {
        const rel = f.webkitRelativePath || f.name;
        const stripped = rel.includes("/") ? rel.slice(rel.indexOf("/") + 1) : rel;
        const dest = classifyGameFile(stripped) || classifyGameFile(rel);
        if (dest) {
          pairs.push({
            destPath: dest,
            size: f.size,
            getBuffer: () => f.arrayBuffer(),
          });
        }
      }
      await importFilePairs(rootName, pairs);
    });
    input.addEventListener("cancel", cleanup);
    input.click();
  }

  async function openFolderPickerNow() {
    if (typeof window.showDirectoryPicker === "function") {
      try {
        const dirHandle = await window.showDirectoryPicker({ mode: "read" });
        setOverlay(true, "Scanning CM 01/02 Folder...", dirHandle.name, 2);
        const pairs = [];
        await collectFromDirectoryHandle(dirHandle, "", pairs);
        await importFilePairs(dirHandle.name, pairs);
        return true;
      } catch (err) {
        setOverlay(false);
        if (err && err.name === "AbortError") return true;
        if (err && (err.name === "SecurityError" || err.name === "NotAllowedError")) {
          return false;
        }
        console.warn("[OpenCMStorage] showDirectoryPicker failed, using fallback:", err);
      }
    }
    pickGameFolderFallbackInput();
    return true;
  }

  // Browsers (especially Safari & Firefox) block file/folder pickers called from
  // requestAnimationFrame (WASM main loop) because rAF is not a direct user gesture.
  // Strategy:
  //   1. Arm a synchronous DOM click/pointerup listener on #canvas (triggers immediately
  //      when the user releases the mouse button from clicking the raylib button!).
  //   2. If the tap already completed before rAF ran (150ms timeout), show a native HTML
  //      button modal whose click event is always a valid browser user gesture.
  let pendingAction = null;
  let pendingTimer = null;

  function hidePickerModal() {
    const modal = document.getElementById("picker-modal");
    if (modal) modal.style.display = "none";
  }

  function showPickerModal(kind) {
    const modal = document.getElementById("picker-modal");
    const title = document.getElementById("picker-title");
    const desc = document.getElementById("picker-desc");
    const confirmBtn = document.getElementById("picker-confirm");
    const cancelBtn = document.getElementById("picker-cancel");
    if (!modal || !confirmBtn || !cancelBtn) return;

    if (kind === "save") {
      title.textContent = "Import Saved Game (*.cmsv)";
      desc.textContent = "Click below to choose a .cmsv save file from your computer.";
      confirmBtn.textContent = "Choose .cmsv File...";
    } else if (kind === "iso") {
      title.textContent = "Import Championship Manager 01/02 ISO";
      desc.textContent = "Click below to choose your CM0102.iso CD image. Only the ~75 MB of required game files will be extracted and cached locally in IndexedDB.";
      confirmBtn.textContent = "Choose .ISO File...";
    } else {
      title.textContent = "Select Championship Manager 01/02 Folder";
      desc.textContent = "Click below to choose your CM 01/02 folder (containing Data/). Required files (~75 MB) will be cached locally in IndexedDB.";
      confirmBtn.textContent = "Choose Folder...";
    }

    confirmBtn.onclick = () => {
      hidePickerModal();
      if (kind === "save") openSavePickerNow();
      else if (kind === "iso") openIsoPickerNow();
      else openFolderPickerNow();
    };
    cancelBtn.onclick = () => {
      hidePickerModal();
    };
    modal.style.display = "flex";
  }

  function consumePendingGesture() {
    if (!pendingAction) return;
    const action = pendingAction;
    pendingAction = null;
    if (pendingTimer) {
      clearTimeout(pendingTimer);
      pendingTimer = null;
    }
    hidePickerModal();
    if (action === "folder") {
      openFolderPickerNow().then((ok) => {
        if (!ok) showPickerModal("folder");
      });
    } else if (action === "iso") {
      openIsoPickerNow();
    } else if (action === "save") {
      openSavePickerNow();
    }
  }

  window.addEventListener("click", consumePendingGesture, true);

  function armPickerGesture(kind) {
    pendingAction = kind;
    if (pendingTimer) clearTimeout(pendingTimer);
    // Fallback: if the click event already fired before rAF ran (fast trackpad tap),
    // present the native HTML button modal so the user can trigger the picker cleanly.
    pendingTimer = setTimeout(() => {
      if (pendingAction === kind) {
        pendingAction = null;
        pendingTimer = null;
        showPickerModal(kind);
      }
    }, 180);
  }

  function pickGameFolder() {
    armPickerGesture("folder");
  }

  function pickGameIso() {
    armPickerGesture("iso");
  }

  // =========================================================================
  // Streaming ISO 9660 + InstallShield 5.x CAB Extractor (CM0102.iso)
  // Uses File.slice() random-access reads + native DecompressionStream("deflate-raw")
  // so the 290 MB ISO is never loaded into RAM.
  // =========================================================================

  function readCString(u8, off) {
    let end = off;
    while (end < u8.length && u8[end] !== 0) end++;
    let s = "";
    for (let i = off; i < end; i++) s += String.fromCharCode(u8[i]);
    return s;
  }

  function isoGroupToSubdir(groupName) {
    const low = groupName.toLowerCase();
    if (low === "cm3 data" || low === "si data" || low === "tactics") return "Data";
    if (low.startsWith("pictures")) return "Pictures";
    if (low === "sounds") return "Sounds";
    return "";
  }

  function classifyIsoCabFile(subdir, fname) {
    if (!fname) return null;
    const fl = fname.toLowerCase();
    if (fl === "language.ldb" || fl.endsWith(".lng") || fl.endsWith(".exe") || fl.endsWith(".dll")) {
      return null;
    }
    if (subdir === "Data" || subdir === "") {
      if (USED_DATA_EXACT.has(fl)) return "Data/" + fl;
      if (fl.endsWith(".dat") || fl.endsWith(".fnt") || fl.endsWith(".pct")) {
        return "Data/" + fname;
      }
    }
    if (subdir === "Pictures" || subdir === "") {
      if (USED_PICTURES.has(fl)) return "Pictures/" + fname;
    }
    if (subdir === "Sounds" || subdir === "") {
      if (USED_SOUNDS.has(fl)) return "Sounds/" + fname;
    }
    return null;
  }

  async function inflateRawChunk(chunkU8) {
    const ds = new DecompressionStream("deflate-raw");
    const writer = ds.writable.getWriter();
    writer.write(chunkU8);
    writer.close();
    const ab = await new Response(ds.readable).arrayBuffer();
    return new Uint8Array(ab);
  }

  async function decompressIS5Chunks(compU8, expectedSize) {
    const dv = new DataView(compU8.buffer, compU8.byteOffset, compU8.byteLength);
    const out = new Uint8Array(expectedSize);
    let pos = 0;
    let outPos = 0;
    while (pos + 2 <= compU8.byteLength) {
      const clen = dv.getUint16(pos, true);
      pos += 2;
      if (clen === 0) continue;
      if (pos + clen > compU8.byteLength) {
        throw new Error("Truncated InstallShield compressed chunk.");
      }
      const inflated = await inflateRawChunk(compU8.subarray(pos, pos + clen));
      pos += clen;
      if (outPos + inflated.byteLength > expectedSize) {
        throw new Error("Decompressed data exceeds expected file size.");
      }
      out.set(inflated, outPos);
      outPos += inflated.byteLength;
    }
    if (outPos !== expectedSize) {
      throw new Error(`Decompressed size mismatch (${outPos} != ${expectedSize}).`);
    }
    return out.buffer;
  }

  async function importFromIsoFile(isoFile) {
    if (typeof DecompressionStream !== "function") {
      alert(
        "Your browser does not support native DecompressionStream('deflate-raw').\n" +
          "Please update your browser or select an already-extracted CM 01/02 folder instead."
      );
      return;
    }

    const SECTOR = 2048;
    setOverlay(true, "Inspecting CM 01/02 ISO Image...", isoFile.name, 2);
    try {
      // 1. Read ISO 9660 Primary Volume Descriptor at sector 16
      const pvdBuf = await isoFile.slice(16 * SECTOR, 17 * SECTOR).arrayBuffer();
      const pvd = new Uint8Array(pvdBuf);
      const pvdDv = new DataView(pvdBuf);
      if (
        pvd.length < SECTOR ||
        pvd[0] !== 1 ||
        pvd[1] !== 0x43 ||
        pvd[2] !== 0x44 ||
        pvd[3] !== 0x30 ||
        pvd[4] !== 0x30 ||
        pvd[5] !== 0x31
      ) {
        throw new Error("Not a valid ISO 9660 CD-ROM image (missing CD001 signature).");
      }

      const rootLba = pvdDv.getUint32(156 + 2, true);
      const rootLen = pvdDv.getUint32(156 + 10, true);
      const dirBuf = await isoFile.slice(rootLba * SECTOR, rootLba * SECTOR + rootLen).arrayBuffer();
      const dirU8 = new Uint8Array(dirBuf);
      const dirDv = new DataView(dirBuf);

      let hdrEnt = null;
      let cabEnt = null;
      let pos = 0;
      while (pos < dirU8.length) {
        const recLen = dirU8[pos];
        if (recLen === 0) {
          pos = (Math.floor(pos / SECTOR) + 1) * SECTOR;
          continue;
        }
        if (pos + 33 > dirU8.length || pos + recLen > dirU8.length) break;
        const lba = dirDv.getUint32(pos + 2, true);
        const size = dirDv.getUint32(pos + 10, true);
        const nameLen = dirU8[pos + 32];
        let rawName = "";
        for (let i = 0; i < nameLen; i++) rawName += String.fromCharCode(dirU8[pos + 33 + i]);
        const semi = rawName.indexOf(";");
        if (semi >= 0) rawName = rawName.slice(0, semi);
        const low = rawName.toLowerCase();
        if (low === "data1.hdr") hdrEnt = { offset: lba * SECTOR, size };
        else if (low === "data1.cab") cabEnt = { offset: lba * SECTOR, size };
        pos += recLen;
      }

      if (!hdrEnt || !cabEnt) {
        throw new Error("ISO does not contain InstallShield data1.hdr / data1.cab.");
      }

      // 2. Read & parse InstallShield 5.x data1.hdr (~85 KB)
      const hdrBuf = await isoFile.slice(hdrEnt.offset, hdrEnt.offset + hdrEnt.size).arrayBuffer();
      const hdrU8 = new Uint8Array(hdrBuf);
      const hdrDv = new DataView(hdrBuf);

      const sig = hdrDv.getUint32(0, true);
      const ver = hdrDv.getUint32(4, true);
      const cabOfs = hdrDv.getUint32(12, true);
      if (sig !== 0x28635349) {
        throw new Error("Invalid InstallShield cabinet signature in data1.hdr.");
      }
      if (((ver >>> 12) & 0xf) !== 5) {
        throw new Error(`Unsupported InstallShield version (0x${ver.toString(16)}).`);
      }

      const ftOfs = hdrDv.getUint32(cabOfs + 0x0c, true);
      const dirCount = hdrDv.getUint32(cabOfs + 0x1c, true);
      const fileCount = hdrDv.getUint32(cabOfs + 0x28, true);
      const ftBase = cabOfs + ftOfs;

      const fileSubdirs = new Array(fileCount).fill("");
      for (let b = 0; b < 71; b++) {
        let cur = hdrDv.getUint32(cabOfs + 0x3e + b * 4, true);
        let guard = 0;
        while (cur > 0 && cabOfs + cur + 12 <= hdrU8.length && guard < 256) {
          guard++;
          const nameOfs = hdrDv.getUint32(cabOfs + cur, true);
          const descOfs = hdrDv.getUint32(cabOfs + cur + 4, true);
          const nextOfs = hdrDv.getUint32(cabOfs + cur + 8, true);
          const gname = readCString(hdrU8, cabOfs + nameOfs);
          const sub = isoGroupToSubdir(gname);
          if (sub && cabOfs + descOfs + 0x54 <= hdrU8.length) {
            const firstF = hdrDv.getUint32(cabOfs + descOfs + 0x4c, true);
            const lastF = hdrDv.getUint32(cabOfs + descOfs + 0x50, true);
            for (let fi = firstF; fi <= lastF && fi < fileCount; fi++) {
              fileSubdirs[fi] = sub;
            }
          }
          cur = nextOfs;
        }
      }

      // 3. Build lazy extraction pairs for only the ~75 MB needed by OpenCM0102
      const pairs = [];
      for (let i = 0; i < fileCount; i++) {
        const fdRel = hdrDv.getUint32(ftBase + (dirCount + i) * 4, true);
        const fdOff = ftBase + fdRel;
        if (fdOff + 0x2a > hdrU8.length) continue;
        const flags = hdrDv.getUint16(fdOff + 8, true);
        if (flags & 0x08) continue; // FILE_INVALID
        const expSize = hdrDv.getUint32(fdOff + 10, true);
        const compSize = hdrDv.getUint32(fdOff + 14, true);
        const dataOff = hdrDv.getUint32(fdOff + 0x26, true);
        if (expSize === 0 && compSize === 0) continue;

        const nameOfs = hdrDv.getUint32(fdOff, true);
        const fname = readCString(hdrU8, ftBase + nameOfs);
        const dest = classifyIsoCabFile(fileSubdirs[i], fname);
        if (!dest) continue;

        const compressed = (flags & 0x04) !== 0;
        const readSize = compressed ? compSize : expSize;
        const absStart = cabEnt.offset + dataOff;

        pairs.push({
          destPath: dest,
          size: expSize,
          getBuffer: async () => {
            const rawAb = await isoFile.slice(absStart, absStart + readSize).arrayBuffer();
            if (!compressed) return rawAb;
            return decompressIS5Chunks(new Uint8Array(rawAb), expSize);
          },
        });
      }

      await importFilePairs(isoFile.name, pairs);
    } catch (err) {
      setOverlay(false);
      console.error("[OpenCMStorage] ISO import failed:", err);
      alert("Failed to extract CM 01/02 from ISO: " + (err && err.message ? err.message : String(err)));
    }
  }

  function openIsoPickerNow() {
    const input = document.createElement("input");
    input.type = "file";
    input.accept = ".iso,.ISO";
    input.style.position = "fixed";
    input.style.left = "-9999px";
    input.style.top = "-9999px";
    document.body.appendChild(input);
    const cleanup = () => {
      if (input.parentNode) input.parentNode.removeChild(input);
    };
    input.addEventListener("change", async () => {
      const file = input.files && input.files[0];
      cleanup();
      if (!file) return;
      await importFromIsoFile(file);
    });
    input.addEventListener("cancel", cleanup);
    input.click();
  }

  async function clearGameFiles() {
    const FS = window.Module && window.Module.FS;
    try {
      await idbClear("game_files");
      await idbDelete("meta", "folder_label");
      await idbDelete("meta", "config_ini");
      cachedFolderLabel = "";
      if (FS) {
        removeFSRecursive(FS, "/game");
        try {
          FS.unlink("/config/config.ini");
        } catch (_) {}
      }
      if (window.Module && window.Module._web_on_game_files_ready) {
        window.Module._web_on_game_files_ready(1);
      }
    } catch (err) {
      console.error("[OpenCMStorage] clearGameFiles failed:", err);
    }
  }

  async function persistConfigFromFS() {
    const FS = window.Module && window.Module.FS;
    if (!FS) return;
    try {
      const bytes = FS.readFile("/config/config.ini");
      const text = new TextDecoder().decode(bytes);
      await idbPut("meta", "config_ini", text);
    } catch (_) {}
  }

  async function persistSaveFromFS(filename) {
    const FS = window.Module && window.Module.FS;
    if (!FS || !filename) return;
    try {
      const bytes = FS.readFile("/saves/" + filename);
      const copy = new Uint8Array(bytes.length);
      copy.set(bytes);
      await idbPut("saves", filename, {
        data: copy,
        size: copy.byteLength,
        updatedAt: Date.now(),
      });
    } catch (err) {
      console.error("[OpenCMStorage] persistSaveFromFS failed:", filename, err);
    }
  }

  async function deleteSaveFromIDB(filename) {
    if (!filename) return;
    try {
      await idbDelete("saves", filename);
    } catch (err) {
      console.error("[OpenCMStorage] deleteSaveFromIDB failed:", filename, err);
    }
  }

  function exportSaveFromFS(filename) {
    const FS = window.Module && window.Module.FS;
    if (!FS || !filename) return;
    try {
      const bytes = FS.readFile("/saves/" + filename);
      const blob = new Blob([bytes], { type: "application/octet-stream" });
      const url = URL.createObjectURL(blob);
      const a = document.createElement("a");
      a.href = url;
      a.download = filename.endsWith(".cmsv") ? filename : filename + ".cmsv";
      document.body.appendChild(a);
      a.click();
      document.body.removeChild(a);
      setTimeout(() => URL.revokeObjectURL(url), 5000);
    } catch (err) {
      console.error("[OpenCMStorage] exportSaveFromFS failed:", filename, err);
    }
  }

  async function importSaveBytes(rawName, ab) {
    const u8 = new Uint8Array(ab);
    // Validate CMSV magic header ("CMSV")
    if (u8.byteLength < 16 || u8[0] !== 0x43 || u8[1] !== 0x4d || u8[2] !== 0x53 || u8[3] !== 0x56) {
      alert("Invalid save file: expected a valid OpenCM0102 (*.cmsv) file.");
      return;
    }
    let safeName = (rawName || "imported.cmsv").replace(/[^a-zA-Z0-9._-]/g, "_");
    if (!safeName.toLowerCase().endsWith(".cmsv")) safeName += ".cmsv";

    const FS = window.Module && window.Module.FS;
    if (!FS) return;
    ensureFSDir(FS, "/saves");
    writeFSFile(FS, "/saves/" + safeName, u8);
    await idbPut("saves", safeName, {
      data: u8,
      size: u8.byteLength,
      updatedAt: Date.now(),
    });
    if (window.Module && window.Module.ccall) {
      window.Module.ccall("web_on_save_imported", null, ["string"], [safeName]);
    }
  }

  function openSavePickerNow() {
    const input = document.createElement("input");
    input.type = "file";
    input.accept = ".cmsv";
    input.style.position = "fixed";
    input.style.left = "-9999px";
    input.style.top = "-9999px";
    document.body.appendChild(input);
    const cleanup = () => {
      if (input.parentNode) input.parentNode.removeChild(input);
    };
    input.addEventListener("change", async () => {
      const file = input.files && input.files[0];
      cleanup();
      if (!file) return;
      const ab = await file.arrayBuffer();
      await importSaveBytes(file.name, ab);
    });
    input.addEventListener("cancel", cleanup);
    input.click();
  }

  function importSaveFile() {
    armPickerGesture("save");
  }

  // Recursive WebKit Entry traversal for Drag & Drop folders
  function readAllDirectoryEntries(dirReader) {
    return new Promise((resolve, reject) => {
      const all = [];
      function readNext() {
        dirReader.readEntries(
          (batch) => {
            if (batch.length === 0) resolve(all);
            else {
              all.push(...batch);
              readNext();
            }
          },
          (err) => reject(err)
        );
      }
      readNext();
    });
  }

  async function collectFromEntry(entry, prefix, out) {
    if (entry.isFile) {
      const rel = prefix ? prefix + "/" + entry.name : entry.name;
      const dest = classifyGameFile(rel);
      if (dest) {
        const file = await new Promise((res, rej) => entry.file(res, rej));
        out.push({
          destPath: dest,
          size: file.size,
          getBuffer: () => file.arrayBuffer(),
        });
      }
    } else if (entry.isDirectory) {
      const low = entry.name.toLowerCase();
      if (low === "qstart" || low === "patch" || low === "history" || low === "editor") return;
      const rel = prefix ? prefix + "/" + entry.name : entry.name;
      const children = await readAllDirectoryEntries(entry.createReader());
      for (const ch of children) {
        await collectFromEntry(ch, rel, out);
      }
    }
  }

  async function handleDrop(ev) {
    ev.preventDefault();
    const dt = ev.dataTransfer;
    if (!dt) return;

    // 1. Check for dropped .cmsv save file(s)
    const files = Array.from(dt.files || []);
    const cmsvFiles = files.filter((f) => f.name.toLowerCase().endsWith(".cmsv"));
    if (cmsvFiles.length > 0) {
      for (const f of cmsvFiles) {
        await importSaveBytes(f.name, await f.arrayBuffer());
      }
      return;
    }

    // 2. Check for dropped .iso CD image (CM0102.iso)
    const isoFile = files.find((f) => f.name.toLowerCase().endsWith(".iso"));
    if (isoFile) {
      await importFromIsoFile(isoFile);
      return;
    }

    // 3. Otherwise treat as dropped CM 01/02 folder
    const items = Array.from(dt.items || []);
    const entries = items
      .map((it) => (it.webkitGetAsEntry ? it.webkitGetAsEntry() : null))
      .filter(Boolean);
    if (entries.length === 0) return;

    setOverlay(true, "Scanning Dropped Folder...", entries[0].name || "CM 01/02", 2);
    const pairs = [];
    for (const entry of entries) {
      if (entry.isDirectory) {
        const children = await readAllDirectoryEntries(entry.createReader());
        for (const ch of children) {
          await collectFromEntry(ch, "", pairs);
        }
      } else {
        await collectFromEntry(entry, "", pairs);
      }
    }
    await importFilePairs(entries[0].name || "CM 01/02", pairs);
  }

  async function importDatabasePairs(dbId, dbName, startYear, pairs) {
    const safeId = String(dbId || "custom")
      .toLowerCase()
      .replace(/[^a-z0-9_-]+/g, "-")
      .replace(/^-+|-+$/g, "") || "custom";
    const FS = window.Module && window.Module.FS;
    if (!FS || !pairs || pairs.length === 0) return false;

    const prefix = "databases/" + safeId + "/";
    setOverlay(true, `Importing Database "${dbName || safeId}"...`, `0 / ${pairs.length} files`, 5);
    try {
      await requestPersistentStorage();
      ensureFSDir(FS, "/" + prefix);

      const manifest =
        `# OpenCM0102 Database Manifest\nid=${safeId}\nname=${dbName || safeId}\nstart_year=${Number(startYear) || 2001}\n`;
      const manBytes = new TextEncoder().encode(manifest);
      const batch = [[prefix + "opencm-db.ini", manBytes.buffer]];
      writeFSFile(FS, "/" + prefix + "opencm-db.ini", manBytes);

      let batchBytes = manBytes.byteLength;
      for (let i = 0; i < pairs.length; i++) {
        const item = pairs[i];
        const ab = await item.getBuffer();
        const u8 = new Uint8Array(ab);
        const rel = item.destPath.replace(/^Data\//i, "");
        const key = prefix + rel;
        writeFSFile(FS, "/" + key, u8);
        batch.push([key, ab]);
        batchBytes += u8.byteLength;
        const isLast = i === pairs.length - 1;
        if (batch.length >= 24 || batchBytes >= 16 * 1024 * 1024 || isLast) {
          await idbPutBatch("game_files", batch);
          batch.length = 0;
          batchBytes = 0;
        }
        if (i % 4 === 0 || isLast) {
          const pct = 5 + Math.round(((i + 1) / pairs.length) * 90);
          setOverlay(true, `Importing Database "${dbName || safeId}"...`, `${i + 1} / ${pairs.length} files`, pct);
        }
      }
      setOverlay(false);
      if (window.Module && window.Module._web_on_game_files_ready) {
        window.Module._web_on_game_files_ready(0);
      }
      return true;
    } catch (err) {
      setOverlay(false);
      console.error("[OpenCMStorage] database import failed:", err);
      return false;
    }
  }

  window.OpenCMStorage = {
    hydrateAll,
    pickGameFolder,
    pickGameIso,
    importDatabasePairs,
    clearGameFiles,
    persistConfigFromFS,
    persistSaveFromFS,
    deleteSaveFromIDB,
    exportSaveFromFS,
    importSaveFile,
    handleDrop,
    setOverlay,
    getFolderLabel: () => cachedFolderLabel,
  };
})();
