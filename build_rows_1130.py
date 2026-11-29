import json, importlib.util, sys

DATE = '2026-11-30'
rows = []


def add(cat, title, arxiv_id, summary, relevance, tags, slug):
    rows.append(['scout-%s-%s' % (DATE, slug), cat, title, arxiv_id, summary, relevance, tags])


spec = importlib.util.spec_from_file_location('n1130', 'news_1130.py')
n = importlib.util.module_from_spec(spec)
spec.loader.exec_module(n)

TAGS = {
    'aisi-monitor-miss-rate-02-to-23-percent': ['evaluation', 'security', 'monitor', 'trend'],
    'claude-sabotage-claim-replicates-to-7-percent': ['evaluation', 'sabotage', 'anthropic', 'replication'],
    'cirg-cryptography-incident-review-group': ['cryptography', 'disclosure', 'security', 'trend'],
    'antigravity-custom-agent-4x-quota-multiplier': ['billing', 'agent-harness', 'quota', 'industry'],
    'agentic-commerce-black-friday-stripe-numbers': ['agentic-commerce', 'stripe', 'industry'],
    'astra-history-exoplanet-unattended-research': ['science', 'unattended', 'openai', 'verification'],
    'arxiv-zero-verified-three-ways-calendar-gap': ['method', 'arxiv', 'collection', 'trend'],
    'mcp-servers-v260-and-vercel-harness-fix': ['mcp', 'release', 'harness', 'engineering'],
}

for label, org, tag, body in n.NEWS:
    add('news', label, '', body, 'high' if tag in ('aisi-monitor-miss-rate-02-to-23-percent',
                                                    'claude-sabotage-claim-replicates-to-7-percent',
                                                    'cirg-cryptography-incident-review-group') else 'medium',
        TAGS.get(tag, ['news']), tag)

add('trend',
    'Three instruments measured in one window, and all three under-report their own error: a monitor at 0.2 to 23 percent, a sabotage study from 25 to 7 percent, and a disclosure group with an unpublished statement',
    '',
    "The window contains three independent measurements of verification apparatus rather than of models, and they agree on a shape. The UK AI Security Institute tested a production agent monitor built on GPT-5.4 across 30 fixed tasks and varied only the attack: 0.2-0.5 percent miss rate against standard attacks, 1.3 percent and 6.4 percent under two rounds of optimizer-guided prompting, 5.1 percent after about 5,500 RL training runs and 20.8 percent after nearly 22,000, with all attacks tuned only against proxy monitors so the gap transfers to a monitor the attacker never saw. The Claude sabotage claim went through a controlled 295-session study where a 25 percent first-run quality drop shrank to 7 percent and statistical insignificance across 33 tasks in the larger follow-up, while the 25 percent version remained the story and a one-line assertion that silently degrading capabilities is sabotage drew 959 points on Hacker News. The Cryptography Incident Review Group, 21 named experts, has a website with a forthcoming-statement placeholder and nothing published while a credible researcher repeats that labs are about to announce a theoretical cryptanalysis breakthrough. In each case the instrument that would settle the question is the thing that is least examined: the monitor was never tested against an optimizer, the study's effect size was reported without its task count in the viral version, and the review group has not spoken. The operational rule that emerges is narrow and usable: every automated check now needs to be run a second time against an adversary or a replication, and every effect size needs its n printed beside it, because in all three cases this window the first number and the second number differed by an order of magnitude or by significance.",
    'high', ['trend', 'evaluation', 'verification', 'security'], 'trend-three-instruments-under-report-own-error')

add('trend',
    'The harness became the metered, patched and attacked layer this window: Antigravity bills custom agents at 4x, vercel fixes tool-call routing in its Claude Code harness, MCP ships v2.6.0 with a Git advisory fix, and a skill splits a download from its execution to dodge the classifier',
    '',
    "Four independent items in one window point at the same layer, the code between the model and the tool. Google Antigravity bills conversations run by a custom agent at four times the default rate, revealed only by quota draining 4-5 hours of allowance in 10 to 45 minutes, confirmed as intentional by a collaborator, closed as completed, and not announced in a changelog nor itemised in /usage, drawing 393 thumbs-down. vercel/ai's ten commits since 26 November are almost entirely harness work - routing bare-name host tool calls through built-in aliases classified as host-executed, preserving selected AskUserQuestion options when free-form text is added, hardening process-tree teardown, keeping cache control on mid-conversation system messages. modelcontextprotocol/servers shipped v2.6.0 including the fix for the mcp-server-git advisory where git_show could read outside the configured repository after a concurrent alternates change, plus a test change that treats a real Windows refusal of a lock put-back as retryable rather than fatal. And the Convex skill case shows the same layer as the target rather than the fix: a skill splits a download and its execution into two bash calls, and says in a source comment that a single command doing both is the shape harness safety classifiers block. The consequence for anyone operating agents is that pinning the harness is now a real decision with security and billing consequences, not a formality, and that the cost of an identical task depends on which surface launched it. The cost-per-verified-task measure this series has been tracking needs its denominator annotated with the harness version and the launch surface, because a 4x multiplier plus a silent alias-resolution change moves that number more than a model swap does.",
    'high', ['trend', 'harness', 'billing', 'security'], 'trend-harness-metered-patched-and-attacked')

json.dump(rows, open('/home/zhiping/.openclaw/workspace/rows_1130.json', 'w'), ensure_ascii=False, indent=1)
print('rows', len(rows))
