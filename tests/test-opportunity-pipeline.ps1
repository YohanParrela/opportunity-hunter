$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
  @'
import runpy
import sqlite3
import unittest

pipeline = runpy.run_path('scripts/opportunity-pipeline.py')


class PipelineTest(unittest.TestCase):
    def test_cleans_and_deduplicates_links(self):
        normalize = pipeline['public_url']
        self.assertEqual(normalize('https://Example.com/p/15?utm_source=x&jobId=12#intro'),
                         'https://example.com/p/15?jobId=12')
        for invalid in ('file:///x', 'https://localhost/foo', 'https://192.168.0.2/x',
                        'https://user:pass@example.com/x', 'https://example.com/?token=private'):
            with self.subTest(url=invalid), self.assertRaises(ValueError):
                normalize(invalid)

    def test_only_evidenced_approvals_reach_terra(self):
        urls = [f'https://example.com/project/{number}' for number in range(1, 5)]
        calls = []

        def collect(url):
            if url == urls[3]:
                raise ValueError('Source unavailable')
            return url, 'Accepting proposals for a website now.'

        def model(stage, items):
            calls.append((stage, items))
            if stage == 'triage':
                return [self.decision(id, decision, evidence) for id, decision, evidence in (
                    ('1', 'approve', 'Accepting proposals for a website now.'),
                    ('2', 'reject', None),
                    ('3', 'approve', 'Fabricated evidence'),
                    ('999', 'approve', 'Accepting proposals for a website now.'))]
            return [{'id': '1', 'technical_fit': 'HTML', 'work_style_fit': None,
                     'questions': [], 'draft': 'Posso entregar uma página com HTML.'}]

        result = pipeline['run_pipeline'](urls, collect, model)
        self.assertEqual([stage for stage, _ in calls], ['triage'])
        self.assertEqual([row['url'] for row in result['career_results']], [urls[0]])
        self.assertFalse(result['drafts'])
        self.assertEqual(result['failures'][0]['stage'], 'collection')
        self.assertEqual([row['decision'] for row in result['triage']], ['approve', 'reject', 'pending'])
        with self.assertRaises(ValueError):
            pipeline['draft_approved'](result, urls[1], model)
        draft = pipeline['draft_approved'](result, urls[0], model)
        self.assertEqual(draft['url'], urls[0])
        self.assertEqual([row['id'] for row in calls[1][1]], ['1'])
        self.assertNotIn('markdown', calls[1][1][0])

    def test_unchanged_listing_reuses_triage_without_model_calls(self):
        url = 'https://example.com/project'
        calls = []

        def model(stage, items):
            calls.append(stage)
            return [self.decision('1', 'approve', 'Open for proposals')]

        with sqlite3.connect(':memory:') as cache:
            collect = lambda url: (url, 'Open for proposals')
            first = pipeline['run_pipeline']([url], collect, model, cache=cache)
            repeated = pipeline['run_pipeline']([url], collect, model, cache=cache)
            changed = pipeline['run_pipeline']([url], lambda url: (url, 'Open for proposals. Updated scope.'), model, cache=cache)
        self.assertEqual(repeated['career_results'], first['career_results'])
        self.assertEqual(changed['model_calls'], 1)
        self.assertEqual(repeated['model_calls'], 0)
        self.assertEqual(calls, ['triage', 'triage'])

    def test_full_batch_uses_one_model_call(self):
        urls = [f'https://example.com/project/{number}' for number in range(16)]
        requests = []

        def model(stage, items):
            requests.append((stage, len(items)))
            return [self.decision(row['id'], 'reject', None) for row in items]

        result = pipeline['run_pipeline'](urls, lambda url: (url, 'Out of scope'), model)
        self.assertEqual(requests, [('triage', 16)])
        self.assertEqual(len(result['triage']), 16)

    @staticmethod
    def decision(id, decision, evidence):
        return {'id': id, 'decision': decision, 'reason': 'Scope', 'category': 'freelance',
                'title': 'Site', 'organization': None, 'scope': 'Website', 'location': None,
                'work_model': 'remote', 'seniority': None, 'technologies': [], 'requirements': [],
                'budget': None, 'currency': None, 'deadline': None, 'published_at': None,
                'recommended_action': 'Apply through the listing', 'evidence': evidence}


unittest.main(argv=['pipeline-tests'])
'@ | python -
  if ($LASTEXITCODE -ne 0) { throw 'Opportunity pipeline tests failed.' }
} finally {
  Pop-Location
}
