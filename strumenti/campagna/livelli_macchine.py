#!/usr/bin/env python3
"""Livelli con torri di guardia, barili di polvere e baliste per Isole 3D.
"towers": [[x,y]]  "barili": [[x,y]]  "baliste": [[x,y]]   (sempre su caselle '.')
Uso: python3 strumenti/campagna/livelli_macchine.py"""
import livelli_mobili as L
from livelli_mobili import lvl, guard, S

W1 = [['G', 4, 12], ['G', 6, 12], ['A', 5, 12], ['A', 4, 11], ['E', 6, 11]]
W2 = [['G', 4, 12], ['G', 6, 12], ['A', 5, 12], ['A', 5, 11], ['E', 4, 11]]
W4 = [['G', 4, 11], ['L', 6, 11], ['A', 5, 12], ['A', 5, 11], ['H', 4, 12]]
W7 = [['G', 4, 12], ['L', 6, 12], ['A', 5, 12], ['A', 4, 11], ['K', 6, 11], ['H', 5, 11]]

LEVELS = [
 lvl('1-9', name='La torre di guardia',
  desc='Il passo tra i due laghi è sorvegliato da un arciere in cima a una torre. Anche tu hai due torri: usale per vincere il duello da lontano.',
  tip='Chi sale su una torre tira 1 casella più lontano e subisce 1 danno in meno. Salire costa 2 passi: manda gli arcieri sulle tue torri e tieni i guerrieri davanti.',
  map=["LL...2...LL", "L..F...F..L", "L.........L", "L.........L", "L...F.F...L", "L.........L", "LLL.....LLL", "LLL.....LLL", "L.........L", "L....F....L", "L.........L", "L..F...F..L", "L.........L", "L....1....L", "LL.......LL"],
  towers=[[5, 3], [3, 8], [7, 8]],
  p=W1, e=[guard('A', 5, 3, 4), guard('G', 4, 5), guard('Z', 6, 5), guard('G', 5, 1)],
  allow=['G', 'A', 'E'], weather={'pool': ['sereno']}, rounds=22, goal={'t': 'elim'},
  stars=[S('rounds', 14, 'Vinci entro 14 round'), S('lost', 1, 'Perdi al massimo 1 unità')]),
 lvl('2-9', name='Polvere da sparo',
  desc='I goblin fanno la guardia a un deposito di barili di polvere. Un colpo ben piazzato e mezzo accampamento salta in aria.',
  tip='Tocca un barile a tiro per farlo scoppiare: 4 danni a tutte le caselle intorno, anche ai tuoi. Due barili vicini scoppiano in catena. Usa gli arcieri, da lontano.',
  map=["LL...2...LL", "L..F...F..L", "L.........L", "L.........L", "L.........L", "L.........L", "LL.F...F.LL", "L.........L", "L.........L", "L..F...F..L", "L.........L", "L.........L", "L.........L", "L....1....L", "LL.......LL"],
  barili=[[4, 3], [6, 3], [5, 4], [3, 7], [7, 7]],
  p=W2, e=[guard('Z', 4, 4), guard('Z', 6, 4), guard('Z', 5, 3), guard('U', 5, 5), guard('C', 5, 2), guard('Z', 3, 6 - 1)],
  allow=['G', 'A', 'E', 'K'], weather={'pool': ['sereno', 'sereno', 'vento']}, rounds=22, goal={'t': 'elim'},
  stars=[S('rounds', 12, 'Vinci entro 12 round'), S('lost', 1, 'Perdi al massimo 1 unità')]),
 lvl('4-9', name='Le due baliste',
  desc='Un’orda scende verso la tua base. Hai due baliste e qualche barile sul passaggio: tieni la linea fino al round 10.',
  tip='Metti una pedina su ogni balista: colpisce da 2 a 5 caselle per 5 danni, poi si ricarica per un round. Con la balista puoi anche far scoppiare i barili da lontano.',
  map=["L....2....L", "L.........L", "L..F...F..L", "L.........L", "L.........L", "LLL.....LLL", "LLL.....LLL", "L.........L", "L.........L", "L..F...F..L", "L.........L", "L.........L", "L..F...F..L", "L....1....L", "LL.......LL"],
  baliste=[[3, 10], [7, 10]], barili=[[4, 6], [6, 6], [5, 4]],
  p=W4, e=[], ai={'mode': 'hunt'}, rules={'eNoRec': True, 'eNoRf': True, 'baseFall': True, 'wild': True},
  waves=[{'r': 1, 'u': [['Z', {}], ['U', {}], ['Z', {}]], 'at': [[4, 1], [6, 1]]},
         {'r': 3, 'u': [['Z', {}], ['C', {}], ['Z', {}]], 'at': [[3, 1], [5, 1], [7, 1]]},
         {'r': 5, 'u': [['U', {}], ['U', {}], ['Z', {}]], 'at': [[3, 1], [5, 1], [7, 1]]},
         {'r': 7, 'u': [['O', {}], ['Z', {}], ['Z', {}]], 'at': [[4, 1], [5, 1], [6, 1]]}],
  rounds=10, goal={'t': 'survive'}, stars=[S('lost', 1, 'Perdi al massimo 1 unità'), S('kills', 9, 'Sconfiggi almeno 9 nemici')]),
 lvl('7-10', name='Il forte dei tuoni',
  desc='Un forte con due torri e una balista puntata sul passaggio. Avvicinati dai boschi e rivolta le loro macchine contro di loro.',
  tip='La balista non colpisce chi le sta accanto: corri sotto con il cavaliere. Se la conquisti, è tua. I barili davanti al forte aprono la strada.',
  map=["LL...2...LL", "L.........L", "LMM.....MML", "L.........L", "L.........L", "L..F...F..L", "L.........L", "LF.......FL", "L.........L", "L..F.F.F..L", "L.........L", "L.........L", "L.........L", "L....1....L", "LL.......LL"],
  towers=[[3, 3], [7, 3]], baliste=[[5, 2]], barili=[[4, 5], [6, 5], [2, 8]],
  p=W7, e=[guard('A', 3, 3, 4), guard('A', 7, 3, 4), guard('G', 5, 2, 5), guard('L', 4, 4), guard('L', 6, 4), guard('K', 5, 1)],
  rounds=26, goal={'t': 'elim'}, stars=[S('rounds', 18, 'Vinci entro 18 round'), S('lost', 2, 'Perdi al massimo 2 unità')]),
 lvl('9-9', name='La polveriera del cratere',
  desc='Il deposito di polvere del cratere, difeso dai golem. Il fuoco non li tocca: servono le baliste.',
  tip='I golem sono immuni agli scoppi, ma non alla balista. Usa i barili contro lupi e orchi, tieni le baliste per la roccia.',
  map=["LL...2...LL", "L.........L", "L..M...M..L", "L.........L", "L.........L", "L..F...F..L", "L.........L", "LL.......LL", "L.........L", "L..F...F..L", "L.........L", "L.........L", "L.........L", "L....1....L", "LL.......LL"],
  towers=[[5, 9]], baliste=[[2, 8], [8, 8]], barili=[[4, 4], [5, 4], [6, 4], [2, 5], [8, 5]],
  p=W7, e=[guard('Q', 5, 2), guard('C', 4, 3), guard('C', 6, 3), guard('U', 2, 4), guard('U', 8, 4), guard('O', 5, 5)],
  rounds=28, goal={'t': 'elim'}, stars=[S('rounds', 20, 'Vinci entro 20 round'), S('lost', 2, 'Perdi al massimo 2 unità')]),
]


def check():
    for l in LEVELS:
        occ = {tuple(u[1:3]) for u in l['p']}
        for k in ('towers', 'baliste', 'barili'):
            for x, y in l.get(k, []):
                assert l['map'][y][x] == '.', (l['id'], k, x, y)
                assert (x, y) not in occ, (l['id'], k, x, y)
        for u in l['e']:
            assert list(u[1:3]) not in l.get('barili', []), (l['id'], u)


if __name__ == '__main__':
    check()
    L.LEVELS = LEVELS
    L.main()
