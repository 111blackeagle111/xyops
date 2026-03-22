#!/usr/bin/env python3
"""Patch sidebar search names from English to Italian in xyOps config files."""
import json
import sys

translations = {
    "All Completed": "Tutti i Completati",
    "Successes": "Successi",
    "Errors": "Errori",
    "Warnings": "Avvisi",
    "Criticals": "Critici",
    "All Tickets": "Tutti i Ticket",
    "Open Tickets": "Ticket Aperti",
    "Overdue Tickets": "Ticket Scaduti",
    "My InBox": "La Mia Posta",
    "My Drafts": "Le Mie Bozze",
    "Job Searches": "Ricerche Job",
    "Ticket Searches": "Ricerche Ticket",
}

def patch_searches(obj):
    if isinstance(obj, dict):
        for k, v in obj.items():
            if k == "searches" and isinstance(v, list):
                for item in v:
                    if "name" in item and item["name"] in translations:
                        item["name"] = translations[item["name"]]
            else:
                patch_searches(v)
    elif isinstance(obj, list):
        for item in obj:
            patch_searches(item)

filepath = sys.argv[1]
with open(filepath, 'r') as f:
    data = json.load(f)

patch_searches(data)

with open(filepath, 'w') as f:
    json.dump(data, f, indent='\t', ensure_ascii=False)
    f.write('\n')
