/* FAMILY FIELD GUIDE · SHARED HELPERS
   Pure utilities used by both the web app (app.js) and the standalone backup
   viewer (standalone.js). Keep these in sync. Load as a plain <script> before
   both app.js and standalone.js. */

/* Returns true when a list row contains user-entered data (not just seed/template
   values or a single suggestion pick). `ne` = non-empty entries of the row.
   `blockDef` = the block definition (with optional .seed, .suggestions, .suggestCol, .cols). */
function isRowFilledCore(ne, blockDef) {
  if (!ne.length) return false;
  if (blockDef?.seed?.length) {
    const matchesSeed = blockDef.seed.some(seedRow => {
      const se = Object.entries(seedRow).filter(([, v]) => String(v ?? "").trim() !== "");
      if (se.length !== ne.length) return false;
      return se.every(([k, v]) => {
        const rowVal = ne.find(([nk]) => nk === k);
        return String(seedRow[k] ?? "").trim() === String(rowVal ? rowVal[1] : "").trim();
      });
    });
    if (matchesSeed) return false;
  }
  if (blockDef?.suggestions?.length && ne.length === 1) {
    const scol = blockDef.suggestCol || (blockDef.cols && blockDef.cols[0] ? blockDef.cols[0][0] : null);
    if (scol && ne[0][0] === scol && blockDef.suggestions.some(s => s.toLowerCase() === String(ne[0][1]).trim().toLowerCase())) return false;
  }
  return true;
}
window.isRowFilledCore = isRowFilledCore;