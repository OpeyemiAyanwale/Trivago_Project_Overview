# Geocode Validation and Correction using Geocodes from Accommodation Locator 

This task focuses on validating and correcting invalid geocodes for accommodations based on various `geo_flag` values. The validation is performed by comparing primary geocodes from accommodation locator with partner sources such as Booking.com (BCOM) and Expedia.

### Tasks

**Task 1: Validation of geo_flag 5 and 6 focusing on ABC accommodation**
- Retrieve data for all accommodations except AA accommodation with `geo_flag` values 5 and 6.
- Compare primary geocodes against BCOM/Expedia to assess their potential correctness. 
- Identify discrepancies and determine necessary corrections.

**Task 2: Validation of geo_flag 0 and 7 focusing on ABC accommodation**
- Retrieve data for all accommodationsexcept AA accommodation with `geo_flag` values 0 and 7.
- Compare primary geocodes against BCOM/Expedia to assess their potential correctness. 
- Identify and document necessary fixes.


### Notebooks

The notebooks in this directory contains the logic for retrieving geocodes using the current Accommodation Locator pipeline. The output from the notebooks is a CSV file, which Service Desk can use to update the geocodes.

For more details and instructions on setting up environment, refer to the requirements text file: [requirement.txt](./requirements.txt)

Directory that contain the datasets, queries and output can be found in the resources folder

Python 3.11.5 was used for the analysis and for more details on the analysis, refer to the notebooks below: 
[Geocode_5_6_Analysis.ipynb](./Geocode_5_6.ipynb)  
[Geocode_0_7_analysis.ipynb](./Geocode_0_7.ipynb)


The analysis summary can be found on my space on confluence page: 
[Invalid Geo-flag Analysis](https://trivago.atlassian.net/wiki/spaces/~712020e1fc7e11cae440738ba96a9f5dd2cc9d/pages/2764144746/Geo-flag+Analysis+on+the+remaining+accommodations+with+invalid+geo-flag+value)
