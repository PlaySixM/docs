import test from "node:test"; import assert from "node:assert/strict";
import {readdir,readFile,access} from "node:fs/promises";
test("relative links resolve inside this checkout",async()=>{
 const root=new URL("../",import.meta.url);
 const pages=(await readdir(root,{recursive:true})).map(n=>n.replaceAll("\\","/"))
   .filter(n=>n.endsWith(".md")&&!n.startsWith("node_modules/")&&!n.startsWith(".git/"));
 assert.ok(pages.includes("hosting/README.md"));
 for (const name of pages) {
   const page=new URL(name,root);
   for (const m of (await readFile(page,"utf8")).matchAll(/\]\(([^) ]+)\)/g)) {
     if (/^https:\/\//.test(m[1]) || m[1].startsWith("#")) continue;
     const url=new URL(m[1].split("#")[0],page); assert.ok(url.href.startsWith(root.href),name+": "+m[1]); await access(url);
   }
 }
});
