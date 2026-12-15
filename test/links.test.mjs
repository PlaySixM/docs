import test from "node:test"; import assert from "node:assert/strict";
import {readdir,readFile,access} from "node:fs/promises";
import {fileURLToPath} from "node:url";
// GitHub's heading anchors: lower case, punctuation removed, spaces to hyphens.
const slug=h=>h.trim().toLowerCase().replace(/[^\p{L}\p{N} _-]/gu,"").replace(/ /g,"-");
const anchors=text=>new Set(text.replace(/```[\s\S]*?```/g,"").split("\n")
  .filter(l=>/^#{1,6} /.test(l)).map(l=>slug(l.replace(/^#+ /,""))));
test("relative links and their anchors resolve inside this checkout",async()=>{
 const root=new URL("../",import.meta.url);
 const pages=(await readdir(root,{recursive:true})).map(n=>n.replaceAll("\\","/"))
   .filter(n=>n.endsWith(".md")&&!n.startsWith("node_modules/")&&!n.startsWith(".git/"));
 for (const must of ["hosting/README.md","developers/README.md"]) assert.ok(pages.includes(must),must);
 for (const name of pages) {
   const page=new URL(name,root); const text=await readFile(page,"utf8");
   for (const m of text.matchAll(/\]\(([^) ]+)\)/g)) {
     if (/^https:\/\//.test(m[1])) continue;
     const [file,frag]=m[1].split("#");
     const url=file?new URL(file,page):page;
     assert.ok(url.href.startsWith(root.href),name+": "+m[1]); await access(url);
     if (frag!==undefined && fileURLToPath(url).endsWith(".md"))
       assert.ok(anchors(await readFile(url,"utf8")).has(frag),name+": missing anchor "+m[1]);
   }
 }
});
