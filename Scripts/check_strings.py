#!/usr/bin/env python3
"""Checks that every text of the app is translated into every language and
that each translation keeps the placeholders of the English text."""
import json
import re
import sys

LANGUAGES = ["nl", "es", "fr", "de", "pt-BR", "it", "ru", "ja", "ko", "zh-Hans", "zh-Hant", "hi", "ar", "id", "tr"]
CATALOGS = ["TallyTrail/Localizable.xcstrings", "TallyTrail/InfoPlist.xcstrings"]


def placeholders(text):
    return sorted(re.sub(r"\d\$", "", match) for match in re.findall(r"%(?:\d\$)?(?:lld|@|d)", text))


problems = []
count = 0
for path in CATALOGS:
    with open(path, encoding="utf-8") as handle:
        strings = json.load(handle)["strings"]
    for key, entry in strings.items():
        count += 1
        localizations = entry.get("localizations", {})
        english = localizations.get("en", {}).get("stringUnit", {}).get("value", key)
        for language in LANGUAGES:
            value = localizations.get(language, {}).get("stringUnit", {}).get("value", "")
            if not value.strip():
                problems.append(f"{path}: '{key}' has no {language} translation")
            elif placeholders(value) != placeholders(english):
                problems.append(f"{path}: '{key}' in {language} has different placeholders: {value}")

for problem in problems:
    print(problem)
print(f"{count} texts, {len(LANGUAGES) + 1} languages, {len(problems)} problems")
sys.exit(1 if problems else 0)
