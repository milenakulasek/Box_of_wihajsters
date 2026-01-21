#!/usr/bin/env python
# coding: utf-8

"""
Author: Dr. Milena Kulasek
Contact: milena.kulasek@umk.pl
Description: This script fetches nucleotide sequences from the NCBI Entrez database.
Date: 2026
"""

from Bio import Entrez
from Bio import SeqIO
import os
import re


plik_email = "user_data.txt"
def czy_poprawny_email(email):
    pattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
    if re.match(pattern, email):
        return True
    return False

if not os.path.isfile(plik_email):
    print("Enter your email address here. It is needed for querying the databases.")
    Entrez_email = input()
    with open("user_data.txt", "w") as plik_txt:
        plik_txt.write(Entrez_email)
        plik_txt.close()

else:
    with open("user_data.txt", "r") as plik_txt:
        Entrez_email = plik_txt.read()
        plik_txt.close()

while not czy_poprawny_email(Entrez_email):
    print("Ooops! Invalid email format. Please check it and try again.")
    Entrez_email = input()
    with open("user_data.txt", "w") as plik_txt:
        plik_txt.write(Entrez_email)
        plik_txt.close()

print(f"Querying databases as: {Entrez_email}")
Entrez.email = Entrez_email


while True:
    try:
        print("Enter TaxID:")
        print("---------------------------------------")
        print("E.g. Arabidopsis thaliana - 3702")
        print("     Brassica napus - 3708")
        print("     Drosophila melanogaster - 7227")
        print("     Cladosporium sphaerospermum - 92950")
        print("     Fusarium poae - 36050")
        taxid = input()    
        handle = Entrez.efetch(db="taxonomy",id=taxid, retmode="xml")
        records = Entrez.read(handle)
        handle.close()

        gatunek = records[0]['ScientificName']

        if not records:
            print("Oooops! Invalid taxID. Try again.")
        else:
            print(f"Performing the analysis for {gatunek}.")
            break

    except Exception as e:
        print(f"Error: {e}")

print("\n\n-------------------")
print("Enter gene acronym:")
print("*** Hint: gene-acronym[Gene] format narrows the search to the definition section.")
print("-------------------")
gene = input()

print(f"Performing data query for nucleotide sequences of {gene} in {gatunek}")

try:
    handle = Entrez.esearch(db="nucleotide", term=f"txid{taxid}[Organism] AND {gene} AND biomol_mrna[Properties]", retmode="xml", retmax = 100)
    wyniki = Entrez.read(handle)
    lista_mRNA = wyniki["IdList"]
    handle.close()

    if len(wyniki["IdList"]) > 0:
        print(f"The number of mRNA sequences found annotated as {gene} in {gatunek} is {len(wyniki["IdList"])}")
    elif len(wyniki["IdList"]) == 100:
        print("The number of hits reached the maximum retrieval limit.")
    else:
        print(f"No mRNA records for: {gene}")

except Exception as e:
    print(f"Error: {e}")



file = f"{gene}_{gatunek}_nt.fasta".replace(" ","_")
if os.path.isfile(file):
    print(f"The file {file} already exists. Please, enter the new file name.")
    file = input()

with open(file, "a") as plik:
    for ID in lista_mRNA:
        try:
            print(f"Fetching nucleotide sequences for {ID}")
            handle2 = Entrez.efetch(db="nucleotide", id=ID, rettype="gb", retmode="text")
            sekwencje = list(SeqIO.parse(handle2, "genbank"))
            for x in sekwencje:
                SeqIO.write(x, plik, "fasta")
                handle2.close()

        except Exception as e:
            print(f"Błąd: {e}")
            
            
print(f"The sequences are downloaded to the file {file}.")
print("Note: Please verify the results for relevance; some sequences may belong to genes with similar names or related functions.")

