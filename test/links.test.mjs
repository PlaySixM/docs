import test from "node:test"; import assert from "node:assert/strict";
import {readdir,readFile,access} from "node:fs/promises";
test("relative links resolve inside this checkout",async()=>{
 const root=new URL("../",import.meta.url);
 for (const name of (await readdir(root)).filter(n=>n.endsWith(".md"))) {
   for (const m of (await readFile(new URL(name,root),"utf8")).matchAll(/\]\(([^) ]+)\)/g)) {
     if (/^https:\/\//.test(m[1]) || m[1].startsWith("#")) continue;
     const url=new URL(m[1].split("#")[0],root); assert.ok(url.href.startsWith(root.href)); await access(url);
   }
 }
});
