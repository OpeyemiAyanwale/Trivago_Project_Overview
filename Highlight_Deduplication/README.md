# Hotel Highlights Process Improvement: Deduplication of Highlights

This task focuses on exploring different methods to improve the current handling of duplicates in the highlights and to determine if they help us handle duplicates more efficiently.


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


### Notebook and Documentation of Findings
Python 3.9.6 was used for the analysis and for more details on the analysis, refer to the notebooks below: 
[Test_Highlights_Duplication.ipynb](./Test_Highlights_Duplication.ipynb)  

For setting up the environment, refer to the requirements text file: [requirement.txt](./requirements.txt)

For the query for the sample datasets that was used for this analysis, refer to: [Manual_Review_Deduplication.sql](./Manual_Review_Deduplication.sql) 

The analysis summary can be found on my space on confluence page: 
[Process Improvement Deduplication of Highlights: Manual Review of Duplicate Cases & Test Analysis of Proposed NLP Techniques](https://trivago.atlassian.net/wiki/x/AYGMtw?atlOrigin=eyJpIjoiZWM3ZTNlYTc4ZWZlNGRkODg4ZjY3ZWIzNjE5NjYzNjgiLCJwIjoiYyJ9)
