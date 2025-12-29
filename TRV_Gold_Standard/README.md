# Similarity Checks on Trv Data and Current Results of Gold Standard (Ubio Data)

This project analyzes the similarity between trivago accommodations and those from external GS sources (Google, Tripadvisor, Booking.com). It compares accommodation names, types, and geolocation coordinates.


### Objectives

**Task 1: Initial Similarity Checks.**
- Perform text similarity matching using **Cosine similarity** and **ROUGE-L** on:
  - Accommodation names
  - Accommodation types
- Perform **geolocation comparison** using the **Haversine distance** to measure proximity between TRV and GS coordinates.


**Task 2: Re-Evaluation of Name Similarity (TRV vs Ubio Names).**
- Improve name matching accuracy using:
    - Multiple metrics: Cosine, Jaccard, Levenshtein ratio, token-based FuzzyWuzzy metrics
    - City and geolocation cross-validation
    - Robust text normalization (case folding, stopwords, special character handling)
    - Domain-specific tuning for token order, partner name suffixes, etc.


### Notebook and Documentation of Findings
Python 3.11.6 was used for the analysis and for more details on the analysis, refer to the notebooks below: 
[trv_gs_analysis-1.ipynb](./trv_gs_analysis-1.ipynb)  

[trvname_gsname_similarity.ipynb](./trvname_gsname_similarity.ipynb)  


For setting up the environment, refer to the requirements text file: [requirement.txt](./requirements.txt)

For the query for the sample datasets that was used for this analysis, refer to: [trv_goldstandard.sql](./trv_goldstandard.sql) 


The analysis summary and final results files can be found on my space on confluence page: 
[Similarity checks on trv data and current results of Gold Standard](https://trivago.atlassian.net/wiki/x/0AFPyg)


