from multiprocessing import Pool
import pandas as pd
import numpy as np
from transformers import pipeline
from multiprocessing import Process
import time
from tqdm import tqdm


def process(text):
    from tqdm.auto import tqdm

    # Load BART summarization pipeline
    summarizer = pipeline("summarization", model="facebook/bart-large-cnn")

    bart_summary = summarizer(text, max_length=150, min_length=50, length_penalty=2.0, num_beams=4, early_stopping=True)[0]['summary_text']

    return text, bart_summary



if __name__ == "__main__":
    # Load your dataset from the CSV file
    df = pd.read_csv('verbose_descriptions.csv')  # 108,314

    # Specify the text column name
    text_column_name = 'text'
    df_text = df[text_column_name]

    # Create lists to store original text and BART summaries
    original_texts = []
    bart_summaries = []

    max_processes = 5
    with Pool(processes=max_processes) as p:
        with tqdm(total=df_text.count()) as pbar:
            for ori, bart in p.imap_unordered(process, df_text):
                original_texts.append(ori)
                bart_summaries.append(bart)
                pbar.update()

    # Create a new DataFrame with original text and BART summaries
    summaries_df = pd.DataFrame({'original_text': original_texts, 'bart_summary': bart_summaries})

    # Save the new DataFrame with BART summaries to a CSV file
    summaries_df.to_csv('bart_summaries.csv', index=False)