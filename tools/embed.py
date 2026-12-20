from pathlib import Path
import gzip,json,re
base=Path(__file__).resolve().parents[1]
src=(base/'webui/index.html').read_text()
words=json.loads((base/'webui/en.json').read_text())
en=re.sub('[А-Яа-яЁё]+(?:[ ,-]+[А-Яа-яЁё]+)*',lambda m:words[m[0]],src)
en=en.replace('lang="ru"','lang="en"').replace('ru-RU','en-US').replace('href="/en">EN','href="/">RU').replace('USB-utility','USB utility').replace("replace('.',',')","replace('.','.')")
(base/'webui/en.html').write_text(en)
def array(name,html):
 return 'static const unsigned char '+name+'[] = {'+','.join(map(str,gzip.compress(html.encode(),mtime=0)))+'};\n'
(base/'lib/WEBSERVER/page.h').write_text('#pragma once\n'+array('page',src)+array('enPage',en))
