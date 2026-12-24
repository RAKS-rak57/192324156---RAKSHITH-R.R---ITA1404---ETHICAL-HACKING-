#!/usr/bin/env python3
"""Offline simulator of search operators over planted lab files."""
import pathlib,re
base=pathlib.Path(__file__).parent/'site'
for q,test in [('site:sentrycare.lab',lambda p,t:True),
  ('site:sentrycare.lab filetype:txt',lambda p,t:p.suffix=='.txt'),
  ('site:sentrycare.lab intitle:"admin"',lambda p,t:bool(re.search(r'<title>[^<]*admin',t,re.I)))]:
    print('DORK>',q)
    for p in sorted(base.iterdir()):
        t=p.read_text()
        if test(p,t): print('   ',p.name,'|',re.sub('<[^>]+>',' ',t).strip()[:70])
