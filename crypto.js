/* FAMILY FIELD GUIDE · CRYPTO & SHAMIR 2-OF-3
   Web Crypto AES-256-GCM / PBKDF2-HMAC-SHA256, 66-bit Diceware, and GF(256) Shamir Split.
   Depends on crypto-core.js (loaded first) for shared b64/unb64/gfMul/gfPow/gfDiv/parseSssShare/sssCombine2of3. */
/* ---------- passphrase-locked backup (JSON + standalone HTML) ---------- */

async function keyFrom(pass, salt) {
  const base = await crypto.subtle.importKey("raw", enc.encode(pass), "PBKDF2", false, ["deriveKey"]);
  return crypto.subtle.deriveKey({ name: "PBKDF2", salt, iterations: 250000, hash: "SHA-256" }, base, { name: "AES-GCM", length: 256 }, false, ["encrypt", "decrypt"]);
}

/* ---------- Diceware passphrase & GF(256) Shamir 2-of-3 split ---------- */
function randomIndex(max) {
  if (!window.crypto?.getRandomValues) throw new Error("Secure random generator (crypto.getRandomValues) is unavailable");
  const buf = new Uint32Array(1);
  const limit = Math.floor(0x100000000 / max) * max;
  let r;
  do {
    crypto.getRandomValues(buf);
    r = buf[0];
  } while (r >= limit);
  return r % max;
}
function generatePassphrase(wordCount = 6) {
  const words = (typeof DICE_WORDS !== "undefined" && DICE_WORDS.length) ? DICE_WORDS : ["maple", "river", "lantern", "cedar", "orbit"];
  const picks = [];
  for (let i = 0; i < wordCount; i++) picks.push(words[randomIndex(words.length)]);
  return picks.join("-");
}
function sssSplit2of3(secretStr) {
  const bytes = enc.encode(secretStr);
  if (!bytes.length) throw new Error("Empty secret");
  if (!window.crypto?.getRandomValues) throw new Error("Secure random generator (crypto.getRandomValues) is unavailable");
  const rand = new Uint8Array(bytes.length);
  crypto.getRandomValues(rand);
  return [1, 2, 3].map(x => {
    let hex = "";
    for (let i = 0; i < bytes.length; i++) {
      const y = bytes[i] ^ gfMul(rand[i], x);
      hex += y.toString(16).padStart(2, "0").toUpperCase();
    }
    return `FFG-${x}-${hex.replace(/(.{4})/g, "$1-").replace(/-$/, "")}`;
  });
}
