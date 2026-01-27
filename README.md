# A box of tiny bioinfo tools

## What's inside?

| File names     | Description                                                                    | Dependencies | OS |
|---------|--------------------------------------------------------------------------------|-----------|---------|
| aa_fetching.py | A python script for **fetching aminoacid sequences** from the NCBI Entrez database | python3, biopython (Bio module) | Linux, Windows |
| nt_fetching.py | A python script for **fetching mRNA sequences** from the NCBI Entrez database      | python3, biopython (Bio module) | Linux, Windows |
| genome_miner.sh | A Bash script for homology-based **gene hunting** in a genome | exonerate, samtools, gffread, seqtk | Linux |

## How to run .py scripts:

Please, ensure you have installed `Python 3` and `biopython`. Download the script and run it:

1. In your terminal:
- **Linux**: Open Bash.
- **Windows**: Open Command Prompt or PowerShell.

Navigate to your folder: Use the cd command to enter the folder where your script is saved:

```bash
cd path/to/folder/with/the/script
```
Run the script:

```bash
python script-name.py
```

2. In **Linux** and **Windows**, you may copy the script content to the Jupyter Lab or Jupyter Notebook, and run it.
- Open Jupyter.
- Create a New Notebook: Click "New" -> "Python 3".
- Go to the .py file on GitHub.
- Copy the entire code.
- Paste it into a cell in your Jupyter Notebook.
- Run: Press Shift + Enter to execute the code.

## How to run genome_miner.sh?

Genome miner is a tool for searching genese in genomes based on homology. After successfully running it, you'll get:
- **nucleotide** sequences of:
    - promoter regions (-1 -> -1000 nt upstream the alignment, i.e. containing promoter + 5'UTR + probably part of coding sequence),
    - gene bodies without UTRs
    - cds, 
- **aminoacid** sequences of putative proteins.

**Before you start:**

Prepare a working directory containing:
- genome sequence in FASTA format
- the `genome_miner.sh` script
- information about the query protein:
    - local FASTA file: A file ending in .fasta containing the amino acid sequence you wish to search with.
    - OR UniProt ID: The unique Accession Number (e.g., Q9UW13) of your query protein. The script will automatically fetch the sequence from UniProt. Note: You can find this in the 'Entry' column of UniProt search results:
    
![UniProt searching](UniProt_IDs.png "Example of a UniProt search result. Use the identifiers found in the 'Entry' column as input for the script.")

Change `genome_miner.sh` mode to executable:

```bash
chmod +x genome_miner.sh
```
Install the dependencies:

```bash
conda install exonerate samtools gffread seqtk
```

**Run the script:**
```bash
./genome_miner.sh <query_protein> <genome.fasta> [promoter_length] [score_factor]
```
`<query_protein>` _required_
- either **UniPrit ID** or name of the local **FASTA file**;

`<genome.fasta>` _required_
- name of the local **FASTA file** with the genome sequence;

`[promoter_length]` _optional_
- must be an **integer**
- default = 1000
- the length of the fetched "promoter" (region upstream the aligned query protein)

`[score_factor]` _optional_
- must be an **integer**
- default = 2
- the factor by which the cutoff score value will be filtered
- cutoff score = **score factor** * query length
- the higher, the stricter the algoritm and thus less results


