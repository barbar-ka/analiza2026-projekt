# Dziennik prac 

## Wpis 1 
- **Data:** 17.12.2026
- **Zakres prac:** Utworzenie repozytorium, przygotowanie `README.md` (cel projektu, autorzy, kierunek, link DOI artykułu referencyjnego) oraz założenie `dziennik.md`.
- **Kolejne kroki:** Wybór próbek biorących udział w projekcie.

## Wpis 2
- **Data:** 17.12.2026
- **Zakres prac:** Wybór próbek do projektu i ich pobranie z ENA. Dodano `.gitignore`, strukturę katalogów (`config/`, `scripts/`, `data/`, `results/`, `logs/`), listę próbek `config/samples.tsv` i skrypt pobierania `scripts/01_download_fastq.sh`.
- **Źródło próbek:** BioProject PRJNA942611 (GEO: GSE226986) – koń (*Equus caballus*), sarkoid vs zdrowa skóra (Semik-Gurgul i in., Biochimie 2023, DOI w `README.md`). Z projektu bierzemy tylko wybrane próbki. Wybrałyśmy go, bo to bulk RNA-seq z odczytami parowanymi, dwoma warunkami i min. 3 powtórzeniami, więc pasuje do potoku z bloków (fastp → HISAT2 → featureCounts → DESeq2), a publikacja podaje wyniki (11 712 DEG) i geny do sprawdzenia, czy nasz wynik ma sens (kolageny i MMP w górę w guzie; SFN, MICAL2, GLB1L2 w dół). Zapasowe źródło: PRJNA1133771 (mysz, stres).
- **Ograniczenia danych:** 12 guzów vs 12 zdrowych skór z rzeźni (próbki niesparowane, model `~ condition`); guzy pochodzą z różnych miejsc ciała, a kontrola z kończyn, więc część różnic może wynikać z tkanki, a nie z choroby. Tylko ok. 44% odczytów mapuje się unikalnie, a nić jest nieznana, więc w featureCounts testujemy `-s 0/1/2`. Autorzy użyli STAR → HTSeq → DESeq2 (EquCab3.0, Ensembl 104), więc nasze wyniki nie będą identyczne.
- **Wybór próbek:** wyłącznie według głębokości sekwencjonowania, bez patrzenia na wyniki ekspresji (opis GEO nie podaje rasy, płci ani wieku). Przyjęłyśmy zakres 30–36 mln par odczytów; skóry o 100–268 mln par pomijamy (autorzy też przepróbkowali próbki o ultrawysokiej głębokości). W zakresie są 4 skóry i 8 guzów. Prowadzący nie podał liczby próbek, więc zdecydowałyśmy same: najpierw 4 vs 4 (guzy o głębokości najbliższej średniej skór), ale pobieranie 8 próbek (ok. 33 GB) trwało tak długo, z częstymi zerwaniami połączenia z ENA, że zmieniłyśmy układ na 3 vs 3, czyli minimum z naszych kryteriów, i usunęłyśmy z listy sk15 i sc65L.
- **Próbki w projekcie (3 vs 3):**

| Próbka | Warunek | SRR | GSM | Pary odczytów (mln) |
|---|---|---|---|---|
| sc6 | sarkoid | SRR23759442 | GSM7089453 | 33,69 |
| sc10 | sarkoid | SRR23759437 | GSM7089455 | 31,79 |
| sc12 | sarkoid | SRR23759435 | GSM7089457 | 32,49 |
| sk3 | zdrowa skóra | SRR23759431 | GSM7089460 | 31,26 |
| sk6 | zdrowa skóra | SRR23759434 | GSM7089461 | 32,76 |
| sk16 | zdrowa skóra | SRR23759424 | GSM7089467 | 35,01 |

- **Pobieranie:** skrypt pobiera pliki z ENA do `data/raw/` (poza repozytorium), sprawdza sumy MD5 i wznawia przerwane pobieranie; uruchomiłyśmy go lokalnie w maszynie wirtualnej, dane zajmują ok. 25 GB. Numery SRR, nazwy próbek i parowanie bibliotek sprawdziłyśmy w metadanych ENA. Średnia głębokość: guzy 32,66 mln par, skóry 33,01 mln par. Przy 3 vs 3 test w DESeq2 ma mniejszą moc, co uwzględnimy w interpretacji.
- **Kolejne kroki:** kontrola jakości i przycinanie odczytów (fastp, `--length_required 50`), genom EquCab3.0 (Ensembl 104) z adnotacją i indeks HISAT2.
