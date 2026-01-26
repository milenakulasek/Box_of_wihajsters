#!/bin/bash

########################################
###   Author: dr. Milena Kulasek     ###
###   email: milena.kulasek@umk.pl   ###
###   ORCID: 0000-0002-4509-6777     ###
########################################

if [ -z "$1" ] || [ -z "$2" ]; then
    echo "Usage: $0 <UniProt_ID> <Genome_Fasta>"
    exit 1
fi

UP_ID=$1
GENOME=$2

echo "Fetching protein $UP_ID..."
curl -L -s "https://rest.uniprot.org/uniprotkb/$UP_ID.fasta" -o "${UP_ID}.fasta"
PROT_LEN=$(grep -v ">" "${UP_ID}.fasta" | tr -d '\n' | wc -c)
CUTOFF=$((PROT_LEN * 2))

echo "Mapping to genome..."
exonerate --model protein2genome --showtargetgff yes \
          --query "${UP_ID}.fasta" --target "$GENOME" > "${UP_ID}_raw.gff"

TMP_GFF="${UP_ID}_filtered.gff"
> "$TMP_GFF"

echo "Filtering hits (Cutoff: $CUTOFF)..."

grep -w "gene" "${UP_ID}_raw.gff" | while read -r line; do
    SCAFFOLD=$(echo "$line" | awk '{print $1}')
    START=$(echo "$line" | awk '{print $4}')
    END=$(echo "$line" | awk '{print $5}')
    SCORE=$(echo "$line" | awk '{print $6}')
    STRAND=$(echo "$line" | awk '{print $7}')

    if [ "$SCORE" -ge "$CUTOFF" ]; then
        UNIQUE_ID="${UP_ID}-like_${SCAFFOLD}_${START}"
        echo ">>> ACCEPTED: $UNIQUE_ID (Score: $SCORE)"

        grep "$SCAFFOLD" "${UP_ID}_raw.gff" | awk -v s="$START" -v e="$END" -v id="$UNIQUE_ID" '
            $4>=s && $5<=e {
                if($3=="gene") print $0 ";ID=" id;
                else if($3=="exon" || $3=="cds") print $0 ";Parent=" id;
            }' >> "$TMP_GFF"

        if [ "$STRAND" == "+" ]; then
            P_START=$((START - 1000)); [ $P_START -lt 1 ] && P_START=1
            P_END=$((START - 1))
            samtools faidx "$GENOME" "$SCAFFOLD:$P_START-$P_END" > "${UNIQUE_ID}_promoter.fasta"
        else
            P_START=$((END + 1)); P_END=$((END + 1000))
            samtools faidx "$GENOME" "$SCAFFOLD:$P_START-$P_END" | seqtk seq -r - > "${UNIQUE_ID}_promoter.fasta"
        fi
    fi
done

if [ -s "$TMP_GFF" ]; then
    echo "Generating Multifasta files..."
    gffread "$TMP_GFF" -g "$GENOME" \
            -x "${UP_ID}_high_score_cds.fasta" \
            -y "${UP_ID}_high_score_proteins.fasta"
    echo "Done! Check ${UP_ID}_high_score_proteins.fasta"
else
    echo "No hits passed the cutoff."
fi

rm "$TMP_GFF" "${UP_ID}_raw.gff"
