import test from "node:test"; import assert from "node:assert/strict";
import {readdir,readFile,access} from "node:fs/promises";
import {fileURLToPath} from "node:url";
// GitHub's heading anchors: lower case, punctuation removed, spaces to hyphens.
const slug=h=>h.trim().toLowerCase().replace(/[^\p{L}\p{N} _-]/gu,"").replace(/ /g,"-");
const anchors=text=>new Set(text.replace(/```[\s\S]*?```/g,"").split("\n")
  .filter(l=>/^#{1,6} /.test(l)).map(l=>slug(l.replace(/^#+ /,""))));
const root=new URL("../",import.meta.url);
// Every Markdown page, without dependencies and hidden folders (.git, an SDK checked out as .sdk).
const listPages=async()=>(await readdir(root,{recursive:true})).map(n=>n.replaceAll("\\","/"))
  .filter(n=>n.endsWith(".md")&&!n.startsWith("node_modules/")&&!n.split("/").some(p=>p.startsWith(".")));
const linksOf=text=>[...text.replace(/```[\s\S]*?```/g,"").matchAll(/\]\(([^) ]+)\)/g)].map(m=>m[1]);

test("relative links and their anchors resolve inside this checkout",async()=>{
 const pages=await listPages();
 for (const must of ["README.md","hosting/README.md","developers/README.md","reference/README.md","cookbook/README.md",
   "getting-started/players.md","getting-started/server-hosts.md","getting-started/script-developers.md",
   "developers/from-fivem.md","developers/performance.md","hosting/updating.md","hosting/troubleshooting.md"])
   assert.ok(pages.includes(must),must);
 for (const name of pages) {
   const page=new URL(name,root); const text=await readFile(page,"utf8");
   for (const link of linksOf(text)) {
     if (/^https:\/\//.test(link)) continue;
     assert.ok(!/^(http:|file:|\/|[A-Za-z]:)/.test(link),name+": not a relative link: "+link);
     const [file,frag]=link.split("#");
     const url=file?new URL(file,page):page;
     assert.ok(url.href.startsWith(root.href),name+": "+link); await access(url);
     if (frag!==undefined && fileURLToPath(url).endsWith(".md"))
       assert.ok(anchors(await readFile(url,"utf8")).has(frag),name+": missing anchor "+link);
   }
 }
});

test("every page can be reached by following links from the front page",async()=>{
 const pages=new Set(await listPages());
 const seen=new Set(["README.md"]), queue=["README.md"];
 while (queue.length) {
   const name=queue.shift(); const page=new URL(name,root);
   for (const link of linksOf(await readFile(page,"utf8"))) {
     if (/^https:\/\//.test(link)) continue;
     const file=link.split("#")[0]; if (!file.endsWith(".md")) continue;
     const target=fileURLToPath(new URL(file,page)).replaceAll("\\","/").slice(fileURLToPath(root).replaceAll("\\","/").length);
     if (pages.has(target)&&!seen.has(target)) { seen.add(target); queue.push(target); }
   }
 }
 // Repository policy files are linked from GitHub's interface, not from the documentation.
 const policy=new Set(["CODE_OF_CONDUCT.md","CONTRIBUTING.md","SECURITY.md","THIRD_PARTY_NOTICES.md"]);
 const orphans=[...pages].filter(p=>!seen.has(p)&&!policy.has(p)&&!p.startsWith(".github/"));
 assert.deepEqual(orphans,[],"pages no link leads to");
});

test("public pages name no internal ids, private paths or private hosts",async()=>{
 for (const name of await listPages()) {
   const text=await readFile(new URL(name,root),"utf8");
   assert.ok(!/\b[ABC]0\d\d\b/.test(text),name+": an internal assignment id");
   assert.ok(!/[A-Za-z]:\\Users\\|\/Users\/[A-Za-z]+\//.test(text),name+": a user's home folder");
   for (const host of text.matchAll(/\b([a-z0-9-]+(?:\.[a-z0-9-]+)*)\.sixm\.win\b/g))
     assert.ok(["downloads","auth"].includes(host[1])||host[1]==="",name+": host "+host[0]);
 }
});
