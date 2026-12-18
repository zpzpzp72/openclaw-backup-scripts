import json, sys
from pathlib import Path
from networkx.readwrite import json_graph as _jg
from graphify.build import build_from_json
from graphify.cluster import cluster, score_all
from graphify.analyze import god_nodes, surprising_connections, suggest_questions
from graphify.report import generate
from graphify.export import to_json

watch_path = Path('/home/zhiping/.openclaw/workspace')
graph_json = watch_path / 'graphify-out' / 'graph.json'
_raw = json.loads(graph_json.read_text(encoding='utf-8'))
G = build_from_json(_raw)
print(f'Graph: {G.number_of_nodes()} nodes, {G.number_of_edges()} edges')
communities = cluster(G)
cohesion = score_all(G, communities)
gods = god_nodes(G)
surprises = surprising_connections(G, communities)
labels = {cid: f'Community {cid}' for cid in communities}
questions = suggest_questions(G, communities, labels)
report = generate(G, communities, cohesion, labels, gods, surprises,
                  {'warning': 'cluster-only mode - file stats not available'},
                  {'input': 0, 'output': 0}, str(watch_path), suggested_questions=questions)
out = watch_path / 'graphify-out'
(out / 'GRAPH_REPORT.md').write_text(report, encoding='utf-8')
to_json(G, communities, str(out / 'graph.json'))
print(f'Done - {len(communities)} communities. GRAPH_REPORT.md and graph.json updated (HTML skipped: node cap).')
