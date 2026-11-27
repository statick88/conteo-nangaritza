"""Verify Nangaritza is the only catalog profile shipped by this repository."""
import json
import re
import unittest

from catalog_page import render_loja_page


class NangaritzaCatalogTest(unittest.TestCase):
    def test_catalog_contains_only_nangaritza(self):
        html = render_loja_page('nangaritza').decode()
        payloads = {key: json.loads(value) for key, value in re.findall(
            r'<script id="([^"]+)" type="application/json">(.*?)</script>', html)}
        territory = payloads['territory-data']
        self.assertEqual([item['id'] for item in territory['cantons']], ['130'])
        self.assertEqual(territory['province'], '19')
        self.assertEqual(set(payloads['canton-media-data']), {'130'})
        self.assertNotIn('TOMAS BUSTAMANTE', html)
        self.assertNotIn('<option value="province">', html)

    def test_territory_matches_nangaritza_records(self):
        html = render_loja_page('nangaritza').decode()
        payload = {key: json.loads(value) for key, value in re.findall(
            r'<script id="([^"]+)" type="application/json">(.*?)</script>', html)}
        parishes = payload['territory-data']['cantons'][0]['parishes']
        self.assertEqual({p['id'] for p in parishes}, {'1675', '4570', '4655', '5520'})
        precincts = [r for p in parishes for r in p['precincts']]
        self.assertEqual((len(precincts), sum(len(r['boards']) for r in precincts)), (8, 24))

    def test_foreign_profile_is_rejected(self):
        with self.assertRaisesRegex(ValueError, 'Unsupported canton profile'):
            render_loja_page('saraguro')
