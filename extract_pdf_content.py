import os
from PyPDF2 import PdfReader

def extract_text_from_pdfs(input_folder, output_folder):
    #sorted list of PDF to writhem in order
    pdf_files = [f for f in os.listdir(input_folder) if f.endswith(".pdf")]

    for pdf_file in pdf_files:
        pdf_path = os.path.join(input_folder, pdf_file)
        output_file = pdf_file.split('.')[0] + '.txt'
        with open(os.path.join(output_folder, output_file), "w", encoding="utf-8") as outfile:
            try:
                reader = PdfReader(pdf_path)
                text = ""
                for page in reader.pages:
                    extracted_text = page.extract_text()
                    if extracted_text:
                        text += extracted_text + "\n"

                #check if the content is duplicate
                cleaned_text = text.strip()
                if not cleaned_text:
                    print(f"File {pdf_file} had no readable content. Skipping.")
                    continue
                outfile.write(cleaned_text)
            except Exception as e:
                print(f"Error processing {pdf_file}: {e}")


input_folder = "D:\\univ_subj\\M_An_II\\Sem1\\CC\\data"
output_folder = "D:\\univ_subj\\M_An_II\\Sem1\\CC\\data\\texts"
extract_text_from_pdfs(input_folder, output_folder)