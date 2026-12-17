# Analiza transkryptomu – projekt (2026/2027)

- **Autorzy:** Wiktoria Kowalska, Barbara Karbowa
- **Kierunek:** Bioinformatyka
- **Rok akademicki:** 2026/2027

## Cel repozytorium i projektu
Repozytorium stanowi dokumentację projektu realizowanego w ramach przedmiotu **Analiza transkryptomu**. Głównym celem projektu jest przeprowadzenie analizy transkryptomu zgodnie z założeniami projektu oraz udokumentowanie kolejnych etapów pracy, skryptów, wyników i wniosków.

## Artykuł referencyjny / punkt wyjścia
W projekcie używamy próbek z publikacji wskazanej przez DOI:
- [DOI: 10.1016/j.biochi.2023.05.008](https://doi.org/10.1016/j.biochi.2023.05.008)


## Organizacja repozytorium
- `README.md` – opis projektu, autorów, celu oraz materiałów źródłowych.
- `dziennik.md` – bieżący dziennik prac, podsumowania kolejnych kroków.
- `config/` – konfiguracja analizy; `samples.tsv` to lista próbek (SRR, GSM, warunek, głębokość).
- `scripts/` – skrypty, numerowane w kolejności uruchamiania (np. `01_download_fastq.sh` pobiera dane z ENA).
- `data/` – surowe odczyty (FASTQ), genom i adnotacja. **Nie wchodzi do repozytorium** (`.gitignore`).
- `results/` – wyniki kolejnych etapów (QC, zliczenia, DESeq2). Małe tabele i rysunki są w repozytorium, pliki BAM i przycięte odczyty nie.
- `logs/` – logi z uruchomień. Nie wchodzą do repozytorium.
