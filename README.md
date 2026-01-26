# A collection of efficient 'wihajsters' to handle the tedious, everyday tasks of bioinformatics.

## What's inside?

| File names     | Description                                                                    | Dependencies |
|---------|--------------------------------------------------------------------------------|-----------|
| aa_fetching.py | A python script for **fetching aminoacid sequences** from the NCBI Entrez database | python3, biopython (Bio module) |
| nt_fetching.py | A python script for **fetching mRNA sequences** from the NCBI Entrez database      | python3, biopython (Bio module) |
| genome_fetcher.sh | A Bash script for homology-based **gene hunting** in a genome | exonerate, samtools, gffread, seqtk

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

---
PS. **Wihajster** (pronounced _vee-HIGH-ster_) is a "placeholder name" used when you cannot remember or do not know the technical name for a specific object. Synonyms: dyngs, ustrojstwo, tenteges.
