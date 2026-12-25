import assert from "node:assert/strict";
import fs from "node:fs/promises";
import {PGlite} from "@electric-sql/pglite";

const db=new PGlite();
const seed=await fs.readFile(new URL("schema_seed.sql",import.meta.url),"utf8");
const source=await fs.readFile(new URL("queries.sql",import.meta.url),"utf8");
const results=[];
try {
  await db.exec(seed);
  const version=(await db.query("SELECT version() AS version, CURRENT_DATE AS reference")).rows[0];
  const queries=source.split(";").map(text=>text.trim()).filter(Boolean);
  for(const [i,sql] of queries.entries()){
    const output=await db.query(sql);
    results.push({query:i+1,rows:output.rows});
    console.log("Query",i+1);
    console.table(output.rows);
  }
  assert.deepEqual(results[0].rows.map(r=>[r.id,r.total]),[[1,"77250.00"],[2,"21000.00"]]);
  assert.deepEqual(results[1].rows.map(r=>r.name),["Атлас","Торшер","Ноутбук"]);
  assert.deepEqual(results[2].rows.map(r=>r.id),[104,101,103]);
  assert.deepEqual(results[3].rows.map(r=>r.id),[1,3,5,6]);
  assert.deepEqual(results[4].rows.map(r=>r.id),[7,8]);
  const projection=await db.query("SELECT conname FROM pg_constraint WHERE contype IN ('f','c') AND connamespace = 'public'::regnamespace");
  assert.ok(projection.rows.length>=7);
  console.log(version.version);
  console.log("All query and integrity checks passed.");
  await fs.writeFile(new URL("results.json",import.meta.url),JSON.stringify({version,results,verified:5},null,2));
} finally {
  await db.close();
}
