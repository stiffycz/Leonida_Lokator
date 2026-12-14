# leonida_lokator

Administrátorský nástroj pro uložení serverem ověřené pozice do `saved_coords.txt`.
Resource se načte přes existující `ensure [staff]`.

Příkaz:

```text
/savecoord [city|water|country|air] [volitelná poznámka]
```

Přístup je omezen příznakem `command.savecoord` jak v registraci příkazu, tak
kontrolou `IsPlayerAceAllowed` v handleru. V tomto serveru je oprávnění uděleno
skupině `group.admin` v `server.cfg`. Souřadnice a heading se čtou z OneSync
entity na serveru; pokud je hráč ve vozidle, uloží se vozidlo. Kategorie `air`
zachová přesnou výšku, ostatní odečtou od Z hodnotu `0.95`.

Výstupní soubor je serverový a není vystaven přes manifest klientům. Zápis
zachovává jeho dosavadní obsah a připojuje nový řádek.
