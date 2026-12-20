import json, os, re
A = 'T:/apps/tailorbook/assets/guide/'
en = json.load(open(A + 'dictionary_en.json', encoding='utf-8'))
ur = json.load(open(A + 'dictionary_ur.json', encoding='utf-8'))


def ids(d):
    return ([(g['id'], [(i['id'], i['image']) for i in g['items']]) for g in d['groups']],
            [(c['id'], c['image'], [p['n'] for p in c['points']]) for c in d['charts']])


assert ids(en) == ids(ur), 'en/ur id mismatch'
imgs = [i['image'] for g in en['groups'] for i in g['items']] + [c['image'] for c in en['charts']]
miss = [x for x in imgs if not os.path.exists(A + 'art/' + x)]
print('groups', len(en['groups']), 'items', sum(len(g['items']) for g in en['groups']),
      'sizes', [len(g['items']) for g in en['groups']], 'chart points', [len(c['points']) for c in en['charts']], 'missing', miss)
txt = open(A + 'dictionary_ur.json', encoding='utf-8').read()
print('urdu digits', len(re.findall('[\u06f0-\u06f9\u0660-\u0669]', txt)))
files = [f for f in os.listdir(A + 'art') if f.startswith(('dict-', 'measure-'))]
bad = [f for f in files if re.search('dominant-baseline|<style|marker|<use|class=', open(A + 'art/' + f, encoding='utf-8').read())]
orphan = [f for f in files if f not in imgs]
print('svg files', len(files), 'bad', bad, 'orphans', orphan)
