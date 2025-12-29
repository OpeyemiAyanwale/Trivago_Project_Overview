from multiprocessing import Pool
import pandas as pd
from transformers import pipeline
from tqdm import tqdm

def process(text):
    # Load BART summarization pipeline
    summarizer = pipeline("summarization", model="facebook/bart-large-cnn")

    # Generate BART summary for the given text
    summary = summarizer(text, max_length=len(text)//2, min_length=len(text)//4, length_penalty=2.0, num_beams=4, early_stopping=True)[0]['summary_text']

    return summary

def process_texts(texts):
    summaries = []
    max_processes = 5  # Define the maximum number of processes
    with Pool(processes=max_processes) as p:
        with tqdm(total=len(texts)) as pbar:
            for summary in p.map(process, texts):
                summaries.append(summary)
                pbar.update()
    return summaries

if __name__ == "__main__":
    # Load your dataset from the CSV file
    df = pd.read_csv('verbose_descriptions2.csv')

    # Extract Expedia and Freelancer descriptions
    expedia_texts = df['expedia_text']
    freelancer_texts = df['freelancer_text']

    # Process Expedia and Freelancer texts in parallel
    expedia_summaries = process_texts(expedia_texts)
    freelancer_summaries = process_texts(freelancer_texts)

    # Create DataFrames for both Expedia and Freelancer summaries
    expedia_summaries_df = pd.DataFrame({'expedia_text': expedia_texts, 'expedia_summary': expedia_summaries})
    freelancer_summaries_df = pd.DataFrame({'freelancer_text': freelancer_texts, 'freelancer_summary': freelancer_summaries})


    # Save the DataFrames with Expedia and Freelancer summaries to CSV files
    expedia_summaries_df.to_csv('expedia_bart_summaries.csv', index=False)
    freelancer_summaries_df.to_csv('freelancer_bart_summaries.csv', index=False)