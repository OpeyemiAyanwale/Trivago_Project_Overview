# Hotel Highlights Process Improvement: Deduplication of Highlights

This task focuses on analyzing different appraoches to improve the current handling of duplicates in the highlights and to determine if they help us handle duplicates more efficiently.



### Tasks

**Task 1: Evaluation of content overlaps and differentiate between true duplicates, possible near-duplicates, and non-duplicates effectively**
- Differentiate Content and Theme Duplication
- Drop sub-theme level duplicates  
- De-duplicate highlights are based on the content


**Task 2: Test proposed methods to improve highlights deduplication**
- Implement Advanced Semantic Analysis (BERT/Sentence-BERT(SBERT)).
- Utilize Clustering Techniques. 
- Apply Soft Text Matching for textual overlap check.
- Explore Word2Vec for semantic relationship.
- Explore WordNet for word relationship. 


### Notebooks

The notebooks in this directory contains the logic for retrieving geocodes using the current Accommodation Locator pipeline. The output from the notebooks is a CSV file, which Service Desk can use to update the geocodes.

For more details and instructions on setting up environment, refer to the requirements text file: [requirement.txt](./requirements.txt)

Directory that contain the datasets, queries and output can be found in the resources folder and for the larger dataset and files >50MB can be found: [GCP_Bucket](https://console.cloud.google.com/storage/browser/scc-14345-invalid_geoflag_analysis;tab=objects?inv=1&invt=Abh0NQ&project=trv-hs-src-insights-playground&pageState=(%22StorageObjectListTable%22:(%22f%22:%22%255B%255D%22))&prefix=&forceOnObjectsSortingFiltering=false)

Python 3.11.5 was used for the analysis and for more details on the analysis, refer to the notebooks below: 
[Test_Highlights_Duplication.ipynb](./Test_Highlights_Duplication.ipynb)  



The analysis summary can be found on my space on confluence page: 
[Process Improvement Deduplication of Highlights: Manual Review of Duplicate Cases & Test Analysis of Proposed NLP Techniques](https://trivago.atlassian.net/wiki/x/AYGMtw?atlOrigin=eyJpIjoiZWM3ZTNlYTc4ZWZlNGRkODg4ZjY3ZWIzNjE5NjYzNjgiLCJwIjoiYyJ9)
