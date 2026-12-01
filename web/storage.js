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
      if (USED_DATA_EXACT.has(fl) || fl.endsWith(".dat") || fl.endsWith(".fnt") || fl.endsWith(".pct")) {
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
      if (USED_DATA_EXACT.has(fl) || fl.endsWith(".dat") || fl.endsWith(".fnt") || fl.endsWith(".pct")) {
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
          writeFSFile(FS, "/game/" + relPath, buf);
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

      let totalBytes = 0;
      for (let i = 0; i < pairs.length; i++) {
        const item = pairs[i];
        const ab = await item.getBuffer();
        const u8 = new Uint8Array(ab);
        totalBytes += u8.byteLength;
        await idbPut("game_files", item.destPath, ab);
        writeFSFile(FS, "/game/" + item.destPath, u8);
        if (i % 4 === 0 || i === pairs.length - 1) {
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
      await idbPut("meta", "folder_label", cachedFolderLabel);
      await idbPut("meta", "imported_at", Date.now());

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
    } else {
      title.textContent = "Select Championship Manager 01/02 Folder";
      desc.textContent = "Click below to choose your CM 01/02 folder (containing Data/). Required files (~75 MB) will be cached locally in IndexedDB.";
      confirmBtn.textContent = "Choose Folder...";
    }

    confirmBtn.onclick = () => {
      hidePickerModal();
      if (kind === "save") openSavePickerNow();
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

    // 2. Otherwise treat as dropped CM 01/02 folder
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

  window.OpenCMStorage = {
    hydrateAll,
    pickGameFolder,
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
