from pathlib import Path
import re
import runpy
import sqlite3
import unittest


ROOT = Path(__file__).resolve().parents[1]
SCHEMA = (ROOT / 'database/schema.sql').read_text(encoding='utf-8')
upgrade = runpy.run_path(str(ROOT / 'database/migrations/002_freelance_category.py'))['upgrade']
INSERT = '''INSERT INTO oh_opportunities
  (id, dedup_key, category, title, normalized_url, url, relevance_score, discovered_at, updated_at)
  VALUES (?, ?, ?, ?, ?, ?, 80, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)'''


class FreelanceMigrationTest(unittest.TestCase):
    def test_fresh_database_accepts_freelance(self):
        with sqlite3.connect(':memory:') as connection:
            connection.executescript(SCHEMA)
            self.insert(connection, 'freelance')
            connection.commit()
            self.assertFalse(upgrade(connection))

    def test_upgrade_preserves_existing_data_and_database_objects(self):
        previous_schema = SCHEMA.replace(",'freelance'", '')
        installed_schema = previous_schema.replace('summary TEXT', 'description TEXT')
        for schema in (previous_schema, installed_schema):
            with self.subTest(schema=schema[:150]), sqlite3.connect(':memory:') as connection:
                connection.executescript(schema)
                connection.executescript('''
                  CREATE INDEX idx_category ON oh_opportunities(category);
                  CREATE VIEW existing_jobs AS SELECT id FROM oh_opportunities WHERE category = 'job';
                ''')
                self.insert(connection, 'job')
                connection.commit()
                previous_row = connection.execute('SELECT * FROM oh_opportunities').fetchone()

                self.assertTrue(upgrade(connection))
                self.assertFalse(upgrade(connection))
                self.assertEqual(connection.execute('SELECT * FROM oh_opportunities').fetchone(), previous_row)
                self.assertEqual(connection.execute('SELECT id FROM existing_jobs').fetchone(), ('job',))
                self.assertIn('idx_category', {row[1] for row in connection.execute('PRAGMA index_list(oh_opportunities)')})
                self.insert(connection, 'freelance')
                self.assertEqual(connection.execute('SELECT count(*) FROM oh_opportunities').fetchone(), (2,))
                with self.assertRaises(sqlite3.IntegrityError):
                    self.insert(connection, 'invalid')

    @staticmethod
    def insert(connection, category):
        url = f'https://example.com/{category}'
        connection.execute(INSERT, (category, category, category, category, url, url))


if __name__ == '__main__':
    unittest.main()
