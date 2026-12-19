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

## Wpis 3
- **Data:** 19.12.2026
- **Zakres prac:** Wykonanie kontroli jakości na próbach wybranych do projektu (`SRR23759424`, `SRR23759431`, `SRR23759434`, `SRR23759435`, `SRR23759437`, `SRR23759442`) przed i po filtracji oraz przycinanie odczytów. Użyto skryptu `fastqc-trimmomatic-fastqc.sh`
- **Zastosowane narzędzia i parametry:**
  - **Kontrola jakości:** Fastqc, Multiqc
  - **Przycinanie:** Trimmomatic (tryb PE)
    - **Usuwanie adapterów:** `ILLUMINACLIP:TruSeq3-PE.fa:2:30:10` (Illumina Universal Adapter).
    - **Filtracja jakości:** `SLIDINGWINDOW:4:20` 
    - **Minimalna długość odczytu:** `MINLEN:60`
    - Do dalszej analizy zachowano wyłącznie kompletne pary odczytów (`*_paired.fastq.gz`), odrzucając odczyty niesparowane (`unpaired`).
- **Porównanie odczytów (przed vs po Trimmomatic)** 
| Próbka | Odczyty przed (Total Sequences) | Odczyty po (Total Sequences) | Zachowane odczyty (Both Surviving) | Adaptery przed (max %) | Adaptery po (max %) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| SRR23759424_1 | 35014301 | 31305034 | 31305034 (89.41%) | 5.08% | < 0.27% |
| SRR23759424_2 | 35014301 | 31305034 | 31305034 (89.41%) | 5.28% | < 0.27% |
| SRR23759431_1 | 31257546 | 26960389 | 26960389 (86.25%) | 8.79% | < 0.44% |
| SRR23759431_2 | 31257546 | 26960389 | 26960389 (86.25%) | 8.91% | < 0.43% |
| SRR23759434_1 | 32759391 | 22619645 | 22619645 (69.05%) | 25.65% | < 0.44% |
| SRR23759434_2 | 32759391 | 22619645 | 22619645 (69.05%) | 25.85% | < 0.38% |
| SRR23759435_1 | 32489696 | 28773995 | 28773995 (88.56%) | 6.39% | < 0.27% |
| SRR23759435_2 | 32489696 | 28773995 | 28773995 (88.56%) | 6.88% | < 0.31% |
| SRR23759437_1 | 31794074 | 29168790 | 29168790 (91.74%) | 2.72% | < 0.47% |
| SRR23759437_2 | 31794074 | 29168790 | 29168790 (91.74%) | 2.84% | < 0.48% |
| SRR23759442_1 | 33692140 | 30669570 | 30669570 (91.03%) | 4.40% | < 0.5% |
| SRR23759442_2 | 33692140 | 30669570 | 30669570 (91.03%) | 4.51% | < 0.5% |

- **Jakość zasad (*Per Base Sequence Quality*):**
  - Jakość w przed jest bardzo dobra wsytępuje lekki spadek na końcu odczytu co jest normalne.
  - *Przed:* Jakość Phred jest bardzo dobra dla próbek i osiąga wartości na 150-151 pz między 35.52 a 34.50.
  - *Po:* Jakość na nukleotydzie 150-151 lekko wzrosła od 35.77 do 36.33.
- **Zawartość adapterów (*Adapter Content*):**
  - Obecne w surowych danych sekwencje *Illumina Universal Adapter* zostały w większości usunięte przez opcję `ILLUMINACLIP` (spadek poniżej 1% we wszystkich próbkach). Pozostały w większości adaptery polya, polyg praz resztówki illumina universal adapter.
- **Długość odczytów (*Sequence Length Distribution*):**
  - Przed filtracją odczyty miały jednolitą długość (151 pz), a po filtracji mieszczą się w przedziale 60–151 pz z dominującym szczytem przy maksymalnej długości.
- **Skład nukleotydowy na początku odczytu (*Per Base Sequence Content*):**
  - Widoczne zaburzenie proporcji zasad na pierwszych ~10–15 nukleotydach (zarówno przed, jak i po przycinaniu) sama jakość nukleotydów jest wysoka więc są to prawidłowo doczytane nuklotydy z genomu konia oraz utracenie takiej ilości nuklotydów może spowodować gorsze mapowanie do genomu konia. Zrezygnowano z opcji `HEADCROP`, aby nie skracać odczytów przed mapowaniem.
- **Poziom duplikacji i sekwencje nadmiarowe (*Sequence Duplication Levels* / *Overrepresented sequences*):**
  - Wysoki poziom duplikacji jest zjawiskiem naturalnym w RNA-Seq (wynika z różnic w poziomie ekspresji genów).
  - Wśród sekwencji nadmiarowych (*No Hit*) zidentyfikowano głównie bogate w GC fragmenty rybosomalnego 28S rRNA (resztki po deplecji rRNA) oraz śladową domieszkę (< 1,33% w wybranych plikach (najwyżej w `SRR23759435`)) ludzkich powtórzeń Alu (prawdopodobna drobna kontaminacja lub *index hopping*). Zostaną one automatycznie odfiltrowane na etapie mapowania do genomu referencyjnego konia (*Equus caballus*).
- **Kolejne kroki:** Sprawdzenie w którą strone są odrócone odczyty oraz mapowanie oczyszonych próbek do genomu referencyjnego konia domowego.
