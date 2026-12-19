/**
 * Turn a source corpus into a corpus accepted by the pinned upstream grammar.
 * No browser or execution of links, callbacks or rendered markup is required.
 * Pipe newline-delimited {"id": ..., "source": ...} to this script. Point
 * MERMAID_MODULE at a local file URL to use a separate, offline installation.
 */
import readline from "node:readline";
const { default: mermaid } = await import(process.env.MERMAID_MODULE || "mermaid");
mermaid.initialize({ startOnLoad: false, securityLevel: "strict", logLevel: "fatal" });

for await (const line of readline.createInterface({ input: process.stdin, crlfDelay: Infinity })) {
  if (!line) continue;
  const { id, source } = JSON.parse(line);
  const row = { id, source };
  try {
    // Reject malformed input. Diagnostic-recovery output is not a witness.
    const valid = await mermaid.parse(source, { suppressErrors: true });
    if (valid === false) {
      row.rejected = true;
    } else {
      const { diagramType, parse } = await mermaid.prepare(source);
      row.kind = diagramType;
      const { vertices, edges, subgraphs } = parse.model;
      if (diagramType.startsWith("flowchart") && vertices && edges) {
        row.nodes = Array.from(vertices.values(), ({ id, text }) => [id, text]);
        row.edges = Array.from(edges.values(), ({ start, end, text, stroke }) =>
          [start, end, text ?? "", stroke]);
        row.groups = Array.from(subgraphs?.values() ?? [], ({ id, title }) => [id, title]);
      }
      row.warnings = parse.diagnostics?.length ?? 0;
    }
  } catch (error) {
    row.oracleError = String(error).slice(0, 180);
  }
  process.stdout.write(JSON.stringify(row) + "\n");
}
