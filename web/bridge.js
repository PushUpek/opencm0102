mergeInto(LibraryManager.library, {
  js_pick_game_folder: function () {
    if (window.OpenCMStorage) {
      window.OpenCMStorage.pickGameFolder();
    }
  },
  js_pick_game_iso: function () {
    if (window.OpenCMStorage) {
      window.OpenCMStorage.pickGameIso();
    }
  },
  js_clear_game_files: function () {
    if (window.OpenCMStorage) {
      window.OpenCMStorage.clearGameFiles();
    }
  },
  js_persist_config: function () {
    if (window.OpenCMStorage) {
      window.OpenCMStorage.persistConfigFromFS();
    }
  },
  js_persist_save: function (filenamePtr) {
    if (window.OpenCMStorage) {
      var name = UTF8ToString(filenamePtr);
      window.OpenCMStorage.persistSaveFromFS(name);
    }
  },
  js_delete_save: function (filenamePtr) {
    if (window.OpenCMStorage) {
      var name = UTF8ToString(filenamePtr);
      window.OpenCMStorage.deleteSaveFromIDB(name);
    }
  },
  js_export_save: function (filenamePtr) {
    if (window.OpenCMStorage) {
      var name = UTF8ToString(filenamePtr);
      window.OpenCMStorage.exportSaveFromFS(name);
    }
  },
  js_import_save: function () {
    if (window.OpenCMStorage) {
      window.OpenCMStorage.importSaveFile();
    }
  },
  js_get_folder_label: function (dstPtr, cap) {
    if (!window.OpenCMStorage || cap <= 0) return 0;
    var label = window.OpenCMStorage.getFolderLabel() || "";
    if (!label) return 0;
    var bytes = new TextEncoder().encode(label);
    var n = Math.min(bytes.length, cap - 1);
    HEAPU8.set(bytes.subarray(0, n), dstPtr);
    HEAPU8[dstPtr + n] = 0;
    return n;
  }
});
