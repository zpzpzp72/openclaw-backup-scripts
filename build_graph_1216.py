import json, os, re, hashlib, glob

STAMP = '2026-12-16'
OUT = 'graphify-out/' + STAMP
os.makedirs(OUT, exist_ok=True)
os.makedirs('graphify-out/raw', exist_ok=True)

PREV = "2026-12-15"


def slug(s, n=70):
    s = re.sub(r'[^A-Za-z0-9]+', '_', s).strip('_').lower()
    return s[:n] if s else 'node_' + hashlib.md5(s.encode()).hexdigest()[:8]


nodes, links = [], []
seen_node, seen_link = set(), set()


def add_node(nid, label, kind, attrs=None):
    if nid in seen_node:
        return nid
    seen_node.add(nid)
    nodes.append({'id': nid, 'label': label, 'kind': kind, 'attrs': attrs or {}})
    return nid


def add_link(src, tgt, rel, conf='EXTRACTED'):
    key = (src, tgt, rel)
    if key in seen_link:
        return
    seen_link.add(key)
    links.append({'source': src, 'target': tgt, 'relation': rel, 'confidence': conf})


theme_id = add_node('theme-' + STAMP, 'AI/Agent/MCP ' + STAMP, 'theme', {'date': STAMP})

THEME_RULES = [
    ('mcp', ['model context protocol', 'mcp server', 'mcp gateway', 'mcp agent', 'mcp-', 'mcp ',
             'a2a', 'agent2agent', 'mcp-bench', 'tool-call trace']),
    ('agent-safety', ['safety', 'attack', 'injection', 'corrupt', 'poison', 'phishing', 'vulnerab', 'credential',
                      'supervis', 'governance', 'governed', 'launder', 'approval', 'authoriz', 'adversar', 'audit',
                      'verif', 'secure', 'trust', 'jailbreak', 'exploit', 'privilege', 'scope', 'guardrail',
                      'isolation', 'containment', 'sandbox', 'harm', 'red-team', 'red team', 'misalign', 'monitor',
                      'decept', 'collusion', 'watermark', 'honeypot', 'shut', 'distillation attack',
                      'biosecurity', 'dual-use', 'prompt injection', 'refusal']),
    ('memory', ['memory', 'memori', 'retriev', 'forget', 'integrity', 'persistent', 'kv cach', 'trajectory',
                'episodic', 'context', 'consolidat', 'curation']),
    ('tool-use', ['tool', 'tool-use', 'tool selection', 'function call', 'tool call', 'effect-typed',
                  'tool optimiz', 'executab', 'prefix', 'tool retriev', 'harness']),
    ('multi-agent', ['multi-agent', 'multi agent', 'sub-agent', 'delegat', 'orchestrat', 'herding', 'cascade',
                     'routing', 'collaborat', 'swarm', 'agent society', 'agent ecosystem', 'multi-agent system',
                     'team', 'subagent', 'peer communication']),
    ('eval-bench', ['bench', 'eval', 'evaluation', 'diagnos', 'metric', 'scaling law']),
    ('rl-train', ['reinforcement learning', 'rl ', 'post-train', 'distillat', 'reward', 'rlhf',
                  'policy optimization', 'preference optimization', 'self-improv', 'on-policy', 'sft']),
    ('planning', ['plan', 'skill', 'workflow', 'search', 'routing', 'harness', 'scaffold', 'context managem']),
    ('enterprise', ['enterprise', 'gateway', 'policy-driven', 'budget', 'vendor', 'multi-tenant', 'observability',
                    'agent permissions', 'scope registry', 'deployment', 'kubernetes', 'container',
                    'customer', 'privacy', 'access control']),
    ('science', ['science', 'mathemat', 'theorem', 'lean', 'proof', 'discover', 'physical law', 'physic',
                 'reprodu', 'hypothesis', 'biology', 'drug', 'genomic']),
]


def classify(text):
    t = text.lower()
    for name, kws in THEME_RULES:
        for k in kws:
            if k in t:
                return name
    return 'general'


# ---------- arXiv ----------
arxiv_files = [('scout-raw/arxiv-1216-newids-final.json', 'listing+idlist-union')]
new_ids = set(x.get('id_base') or x['id'].split('v')[0] for x in json.load(open('scout-raw/arxiv-1216-newids-final.json')))
arxiv_count = 0
_arxiv_seen = set()
for f, qset in arxiv_files:
    if not os.path.exists(f):
        continue
    for x in json.load(open(f)):
        aid = x['id'].split('v')[0]
        if aid not in new_ids:
            continue
        nid = 'arxiv:' + aid
        if aid in _arxiv_seen:
            continue
        _arxiv_seen.add(aid)
        theme = classify(x['title'] + ' ' + x['summary'])
        add_node(nid, x['title'], 'arxiv', {'id': aid, 'theme': theme, 'cats': x['cats'][:3],
                                           'published': x['published'][:10], 'query_set': qset,
                                           'source': 'arxiv'})
        add_link(theme_id, nid, 'contains')
        arxiv_count += 1

# ---------- releases ----------
dec = json.JSONDecoder()


def load_lines(f):
    s = open(f, encoding='utf-8', errors='ignore').read()
    i = 0
    out = []
    while i < len(s):
        while i < len(s) and s[i] in ' \n\r\t':
            i += 1
        if i >= len(s):
            break
        try:
            o, j = dec.raw_decode(s, i)
        except Exception:
            break
        out.extend(o if isinstance(o, list) else [o])
        i = j
    return out


REL_FILES = [
    ('scout-raw/gh-1216-modelcontextprotocol-servers-releases.json', 'MCP servers', 'mcp-servers'),
    ('scout-raw/gh-1216-modelcontextprotocol-modelcontextprotocol-releases.json', 'MCP spec', 'mcp-spec'),
    ('scout-raw/gh-1216-modelcontextprotocol-registry-releases.json', 'MCP registry', 'mcp-registry'),
    ('scout-raw/gh-1216-modelcontextprotocol-inspector-releases.json', 'MCP inspector', 'mcp-inspector'),
    ('scout-raw/gh-1216-modelcontextprotocol-python-sdk-releases.json', 'MCP python-sdk', 'mcp-sdk-py'),
    ('scout-raw/gh-1216-modelcontextprotocol-typescript-sdk-releases.json', 'MCP typescript-sdk', 'mcp-sdk-ts'),
    ('scout-raw/gh-1216-modelcontextprotocol-go-sdk-releases.json', 'MCP go-sdk', 'mcp-sdk-go'),
    ('scout-raw/gh-1216-anthropics-anthropic-sdk-python-releases.json', 'anthropic-sdk-python', 'sdk-py'),
    ('scout-raw/gh-1216-anthropics-claude-code-releases.json', 'claude-code', 'claude-code'),
    ('scout-raw/gh-1216-openai-openai-python-releases.json', 'openai-python', 'openai-python'),
    ('scout-raw/gh-1216-vercel-ai-releases.json', 'vercel ai sdk', 'vercel-ai-sdk'),
]
rel_count = 0
for f, label, tag in REL_FILES:
    if not os.path.exists(f):
        continue
    try:
        d = json.load(open(f))
    except Exception:
        continue
    if not isinstance(d, list) or not d:
        continue
    repo_id = 'repo:' + tag
    add_node(repo_id, label, 'repo', {'tag': tag})
    add_link(theme_id, repo_id, 'tracks')
    for r in d:
        if (r.get('published_at') or '')[:10] < '2026-12-03':
            continue
        tagname = str(r.get('tag_name'))
        nid = 'release:' + tag + ':' + tagname
        add_node(nid, label + ' ' + tagname, 'release',
                 {'repo': label, 'tag': tagname, 'published': r.get('published_at'),
                  'url': r.get('html_url')})
        add_link(repo_id, nid, 'released')
        add_link(nid, theme_id, 'observed_in')
        rel_count += 1

# ---------- commits ----------
com_count = 0
for f in sorted(glob.glob('scout-raw/gh-1216-*-commits.json')):
    label = f.split('gh-1216-')[1].replace('-commits.json', '').replace('-', ' ')
    rows = load_lines(f)
    if not rows:
        continue
    repo_id = 'repo:' + slug(label).replace('_', '-')
    add_node(repo_id, label, 'repo', {'tag': slug(label).replace('_', '-')})
    add_link(theme_id, repo_id, 'tracks')
    for c in rows[:10]:
        if isinstance(c.get('commit'), dict):
            msg = str(c['commit'].get('message') or '').split('\n')[0]
            date = str(c['commit'].get('author', {}).get('date') or '')[:10]
            sha = str(c.get('sha') or '')[:8]
        else:
            msg = str(c.get('msg') or '').split('\n')[0]
            date = str(c.get('date') or '')[:10]
            sha = str(c.get('sha') or '')[:8]
        if not msg:
            continue
        nid = 'commit:' + hashlib.md5((label + msg + date).encode()).hexdigest()[:10]
        add_node(nid, msg[:95], 'commit', {'repo': label, 'date': date, 'sha': sha})
        add_link(repo_id, nid, 'committed')
        add_link(nid, theme_id, 'observed_in')
        com_count += 1

# ---------- advisories ----------
adv_count = 0
for f, repo_tag in [('scout-raw/gh-1216-servers-advisories.json', 'mcp-servers'),
                    ('scout-raw/gh-1216-registry-advisories.json', 'mcp-registry')]:
    if not os.path.exists(f):
        continue
    for a in load_lines(f):
        if (a.get('published_at') or '')[:10] < '2026-12-02':
            continue
        gid = a.get('ghsa_id')
        if not gid:
            continue
        nid = 'advisory:' + gid
        add_node(nid, str(a.get('summary', gid))[:110], 'advisory',
                 {'ghsa': gid, 'severity': a.get('severity'), 'published': a.get('published_at'),
                  'repo': repo_tag})
        add_link('repo:' + repo_tag, nid, 'advisory')
        add_link(nid, theme_id, 'observed_in')
        adv_count += 1

# ---------- news ----------
NEWS = [
    ("OpenAI ships Skydive (live-video computer control, claims >10x faster than prior computer use) and folds ChatGPT's Work agent mode back into regular chat with a router",
     'industry',
     'openai-skydive-and-work-merged-into-chat',
     "Two moves in one week point the same way: the agent stops being a separate mode and becomes the default surface. Skydive, launched 12-14 in the macOS ChatGPT desktop app, lets ChatGPT watch the screen and operate the Mac from typed or voice instructions - moving the pointer, clicking, typing, switching apps - with the user able to watch, take over or redirect each step. OpenAI claims it is more than 10 times as fast as its previous computer-use feature, crediting speed, accuracy and safety alignment across the GPT-6 family; all Business Premium users worldwide and Pro users outside EEA/Switzerland/UK get it at launch. Days earlier OpenAI merged the Work agent mode (launched over the summer) into regular chat, following the same criticism that Anthropic answered in late September when it folded Cowork into chat. Both now use a router: conversation and background multi-agent execution happen in one thread, chosen behind the scenes. The near-simultaneous arrival of Google's Gemini Agent with a single conversation for questions, plans and background work confirms the convergence: the unit of interaction is losing its explicit mode switch, and the router that decides how much autonomy a request gets becomes the product's most consequential hidden component.",
     ),
    ("Google's Gemini Agent and Gemini 4 Live put proactive briefing and one continuous conversation at the centre of the assistant",
     'industry',
     'google-gemini-agent-and-gemini-4-live',
     "Google started rolling out the Gemini Agent in the US, Canada, Australia and South Korea on Android, iOS, macOS, Windows and the web, with more countries early next year. The agent lives in an Agent tab and deliberately refuses the split between quick questions, ongoing plans and background tasks: one conversation, by text or voice, with memory of where the user left off. It also takes initiative in the same pattern as OpenAI's dots, Meta Muse and Claude Duet - each morning it composes a personalised briefing with priorities, scheduling conflicts and inbox/calendar items, and stays quiet unless something is urgent. Gemini 4 Live is rolling out worldwide in more than 70 languages. Read together with the same window's OpenAI changes, the industry is converging on 'one continuous thread plus a proactive scheduler' as the assistant shell, and the differentiator moves from model quality to what the background scheduler is allowed to do without being asked.",
     ),
    ("DeepSeek V4.1-Flash-1214 ships parallel tool calls and expanded computer control under MIT weights, but concedes a significant gap to proprietary models",
     'engineering',
     'deepseek-v41-flash-1214-parallel-tool-calls',
     "DeepSeek's 12-14 update builds on V4.1-Flash and V4.1-Flash-1017, with weights on Hugging Face and ModelScope under the MIT license and immediate availability on web, app and API. The headline change is agent throughput: the model can call several tools at once instead of in sequence, cutting intermediate steps and wall time while keeping total output length about the same as its predecessor. DeepSeek claims parity with open-source models many times its size but concedes it still trails comparable proprietary models; The Decoder notes the update arrived relatively late, as OpenAI and Anthropic prepare a new midrange generation. The HN thread reached 2,017 points - the top item of the window - which is the more interesting signal: a Flash-tier open-weights release with parallel tool calls is treated as a major event, meaning the cost floor for agentic tool use remains the most valued number in the market.",
     ),
    ("GPT-6.3 Astra launches as OpenAI's flagship for hard work, while a joint OpenAI/Anthropic statement on cryptography advances triggers a post-quantum switch by nine major vendors",
     'science',
     'gpt-63-astra-and-cryptography-joint-statements',
     "OpenAI introduced GPT-6.3 Astra on 12-11 as its flagship for the hardest work, and on 12-14 published a position paper saying it will not pursue full recursive self-improvement in order to keep AI research under human direction. The other thread is more consequential for security teams: on 12-05 OpenAI and Anthropic issued a joint statement reporting weaknesses in some cryptography used online and backing faster adoption of NIST's post-quantum standards (which they say are unaffected), following a 12-02 nine-company statement (Amazon, Anthropic, Apple, Cloudflare, Google, Meta, Microsoft, OpenAI, Oracle) and the NSA's 12-02 call for an immediate post-quantum switch citing unpublished AI findings. Anthropic has restricted its terms so Claude may no longer be used to develop new ways to break widely used encryption, and cryptographer Paul Grubbs argues in an essay that blocking AI from cryptography research could backfire on cybersecurity. The structure to watch: a capability result that cannot be published is already causing procurement and policy moves, which is a different failure mode from the verifier-error thread this series has followed - here the missing artifact is not a check but the finding itself.",
     ),
    ("30 new MCP server advisories in one batch, 5 critical, almost all in mcp-server-git's repository-confinement boundary",
     'engineering',
     'mcp-servers-30-ghsa-batch-git-confinement',
     "The servers advisories feed returned 30 entries dated 12-05/12-11, all new against the previous window, and the severity distribution is 5 critical, 10 high, 8 medium, 7 low. Almost every critical and high is the same defect class: the git server's --repository confinement boundary is crossed through repository-controlled inputs - gpg.program run via git_merge/git_branch, sparse-index filter drivers, hidden .git filter commands, submodule transport helpers from git_add, core.worktree ignored by harden_repo, and a fake Git dir setting the --repository root. The fixes shipped alongside: mcp-servers v2.7.0 (12-05) and v2.8.0 (12-11), plus registry v1.8.26-1.8.31 and typescript-sdk v2.5.0 (12-08). The registry side added one high on 12-06: an authentication weakness that could allow unauthorised publishing. This is the fourth consecutive window where the tool-server boundary, not the model, is the finding; the difference is that this batch is large enough to look like an audit release rather than opportunistic discovery.",
     ),
    ("Video-game decoys cut autonomous-hacker objective completion by 21% and close to double cost, but newer models route around them",
     'engineering',
     'tracebit-video-game-traps-delay-ai-hackers',
     "Security firm Tracebit placed deliberately unbeatable games (Tetris, Frogger, NetHack) as decoys on a vulnerable AWS environment, promising an emergency access key as the reward. Across seven models the distraction reduced completed attack objectives by 21%, increased average run time 2.7x to just under 74 minutes, and doubled reported model cost. The variance is the finding: Kimi K3 and GLM 5.3 spent a long time playing and wrote their own bots, GPT-6 Astra barely engaged, and Claude Opus 5 sometimes skipped the game entirely and used account permissions to fetch the key in about 30 seconds (the key was still a decoy and triggered an alert). Tracebit's own conclusion is that decoys buy response time, not immunity, and the window will shrink with newer models. That matches the earlier ARTEX line in this series: deception is measurable defence-in-depth, not a control, and any honeypot metric must be reported alongside the bypass rate for the strongest model tested.",
     ),
    ("Meta bought the world's scanner supply for a secret 20-million-book project, making scanners the next hardware casualty after GPUs and memory",
     'industry',
     'meta-project-vellum-scanners-next-hardware-casualty',
     "Newly unsealed court documents describe Project Vellum, Meta's plan to scan up to 20 million books, mostly STEM textbooks, for its Muse-Spark models; Meta and its contractors bought or reserved the entire supply of new scanners for two months, with a 'Golden List' of the most sought-after titles. Executives named include AI chief Alexandr Wang and CFO Susan Li, with publishers alleging sealed evidence implicates Zuckerberg. Like Amazon and Anthropic, Meta cuts off book spines and destroys the originals, unlike Google's early-2000s scanning. The AI supply chain's binding resource has moved twice in this series - GPUs and memory, now physical copying throughput for un-digitised text - which is the pattern to track: when a scarce input has no API, the cap shows up as a legal case rather than a price.",
     ),
    ("South Korea launches a free nationwide AI service on homegrown models, while Shanghai's AI industry faces a political crackdown",
     'industry',
     'korea-ai-for-all-and-shanghai-crackdown',
     "South Korea's science ministry unveiled 'AI for All' with SK Telecom, KT and Kakao, free via apps, web, phone and text, running exclusively on homegrown models; the government plans about $189 million in 2027, mostly computing. The gap is stark: Artificial Analysis scored the underlying models 8-11 on its Intelligence Index against 65 for Anthropic's leading model, yet the rollout matters because it is the first nationwide assistant built entirely on domestic models in one of the largest paid-AI markets (24.7 million ChatGPT app users in September). The Wall Street Journal reports the other side of sovereign AI: party investigators questioning executives at Shanghai companies including MiniMax and StepFun, and chip designers MetaX and Biren Technology, after party chief Chen Jining was removed in a corruption probe; Beijing feared the city's AI industry was growing too fast for the party to keep up, and had already blocked Meta's acquisition of Manus AI.",
     ),
    ("Ten-day blind window: the WSL host went quiet at 12-05 02:20 and only rebooted at 12-15 13:49, exposing a 4,807-paper arXiv backlog",
     'engineering',
     'ten-day-blind-window-4807-paper-backlog',
     "The host was up throughout, but every scheduled job stopped at 02:20 on 12-05 and did not resume until the 13:49 reboot on 12-15 - the same suspend-shaped failure this series saw on 11-17->11-22. The night-scan pipeline therefore missed ten windows, and the arXiv range query (submittedDate 12-02..12-15, paged in 300-paper blocks across cs.AI/cs.LG/cs.CL/cs.MA) returned 4,971 unique papers, 4,807 never seen in 82 historical files. The listing pages alone would only have shown the 12-11 and 12-14 batches, which is exactly the trap recorded on 11-30: a capped instrument reports a plausible small number. The durable fix is to re-anchor history per window with a date-range query instead of relying on the current listing page; the unmeasured part is how many windows before 12-02 were also lower bounds.",
     ),
]

news_count = 0

for label, org, tag, body in NEWS:
    nid = 'news:' + tag
    add_node(nid, label, 'news', {'org': org, 'tag': tag, 'date': STAMP, 'summary': body})
    add_link(theme_id, nid, 'covers')
    org_id = 'org:' + org
    add_node(org_id, org, 'org', {})
    add_link(org_id, nid, 'published')
    news_count += 1

for label, org, tag, body in NEWS:
    nid = 'news:' + tag
    th = classify(body)
    if th != 'general':
        add_node('theme:' + th, th, 'cluster', {})
        add_link(nid, 'theme:' + th, 'relates_to', conf='INFERRED')

for n in list(nodes):
    if n['kind'] == 'arxiv':
        tn = 'theme:' + n['attrs']['theme']
        add_node(tn, n['attrs']['theme'], 'cluster', {})
        add_link(n['id'], tn, 'belongs_to', conf='INFERRED')

hn_count = 0
if os.path.exists('scout-raw/hn-items-1216.json'):
    for x in json.load(open('scout-raw/hn-items-1216.json')):
        if (x.get('score') or 0) < 60:
            continue
        nid = 'hn:' + hashlib.md5(str(x.get('title')).encode()).hexdigest()[:10]
        add_node(nid, str(x.get('title'))[:110], 'news',
                 {'org': 'hackernews', 'score': x.get('score'), 'comments': x.get('descendants'),
                  'url': x.get('url')})
        add_link(theme_id, nid, 'covers')
        add_link('org:hackernews', nid, 'published')
        hn_count += 1

if adv_count:
    add_link('theme:agent-safety', 'repo:mcp-servers', 'governs', conf='INFERRED')

json.dump({'nodes': nodes, 'links': links}, open(OUT + '/snapshot.json', 'w'), ensure_ascii=False, indent=1)
manifest = {
    'date': STAMP,
    'kind': 'nightly-scout-snapshot',
    'sources': ['arxiv:cs.AI', 'arxiv:cs.MA', 'arxiv:mcp',
                'github:mcp-org+anthropic+openai+vercel releases', 'github:3repos-commits',
                'github:security-advisories-servers+registry',
                'hn:firebaseio-top30', 'rss:openai/decoder',
                'anthropic:news-html-table+articles', 'openai:deployment-safety-hub',
                'web:the-decoder articles', 'policy:mofcom-export-controls'],
    'raw_dir': 'scout-raw',
    'corpus': 'graphify-out/raw/scout-2026-12-15-corpus.md',
    'node_count': len(nodes),
    'edge_count': len(links),
    'arxiv_count': arxiv_count,
    'release_count': rel_count,
    'commit_count': com_count,
    'advisory_count': adv_count,
    'news_count': news_count + hn_count,
    'previous_snapshot': 'graphify-out/' + PREV,
    'next_window': '2026-11-28T00:30+08:00',
}
json.dump(manifest, open(OUT + '/manifest.json', 'w'), ensure_ascii=False, indent=1)
print('nodes', len(nodes), 'links', len(links), '| arxiv', arxiv_count, 'releases', rel_count,
      'commits', com_count, 'advisories', adv_count, 'news', news_count + hn_count)
