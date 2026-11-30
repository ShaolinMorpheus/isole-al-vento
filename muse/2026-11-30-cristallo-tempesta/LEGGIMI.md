# Il Cristallo della Tempesta — oggetto da portare via (30 nov 2026)

Oggetto-obiettivo per il nuovo tipo di missione di scorta: si prende il
cristallo nella zona nemica e lo si porta alla propria base. UN solo disegno
in DUE stati, con gli stessi nomi richiesti:

- `cristallo_a_terra.png` — 512×512, trasparente. Il cristallo piantato sul
  terreno: scheggia principale alta con 2 schegge minori alla base, azzurro-
  viola con venature di luce ciano e nucleo luminoso al centro. Alone ampio e
  morbido disegnato nello sprite (raggio ~238 px dal nucleo, sfuma a zero) e
  ombra morbida sul terreno sotto la base.
  **Ancora: (256, 468)** — centro della base del cristallo, sulla linea di
  terra (l'ombra sta subito sotto, ~y 472).
- `cristallo_portato.png` — 256×256, trasparente. LO STESSO cristallo
  (stessa sagoma, stesse faccette, stessi colori: è derivato dallo stesso
  master, non ridisegnato diverso), più piccolo, da mostrare sopra la testa
  del portatore. Niente ombra a terra; alone più stretto (raggio ~118 px).
  **Ancora: (128, 128)** — centro dello sprite.

## Alone e pulsazione

L'alone è parte dello sprite, già sfumato: per farlo «pulsare» basta
oscillare dolcemente l'alfa globale dello sprite (es. 0,85–1,0) oppure la
scala (1,00–1,05) con periodo ~1,2 s; il nucleo luminoso è dipinto nel
cristallo e resta il punto più brillante in entrambi gli stati. Nello stato
portato l'alone è volutamente più contenuto, per non coprire il portatore.

## Misure del cristallo dentro le tele

- A terra: cristallo 235×352 px, posizionato x 138–373, y 116–468.
- Portato: cristallo 131×196 px, posizionato x 62–193, y 30–226.
- Angoli delle tele completamente trasparenti (alfa 0); la sfumatura
  dell'alone si chiude dentro la tela (alfa residua sul bordo inferiore:
  ≤7/255 a terra, ≤1/255 portato — impercettibile).

## Verifica

- Foglio `controllo/controllo_cristallo.png`: entrambi gli stati a piena
  misura su erba (texture erba del terreno a zone) e su fondo scuro, più la
  **prova a 64 px** (riduzioni reali a 64×64, mostrate ingrandite ×2 a pixel
  netti): a 64 px si leggono sagoma (scheggia alta + 2 schegge alla base),
  colori azzurro-viola e nucleo ciano brillante, su entrambi i fondi.
- Round-trip `.b64` verificato byte per byte su tutti e 3 i PNG
  (sprite + foglio di controllo).

## Limiti dichiarati

- A 64 px le venature sottili si fondono nel bagliore del nucleo: restano
  sagoma, faccette principali e punto luce — è il compromesso voluto per la
  leggibilità (disegno semplice e forte invece del dettaglio fine).
- L'alone è dipinto in 2D e simmetrico: non reagisce alla luce della scena;
  la pulsazione va fatta dal gioco (alfa o scala, vedi sopra).

STATO: pronto
