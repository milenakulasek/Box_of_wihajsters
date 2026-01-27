#!/bin/bash

########################################
###   Author: dr. Milena Kulasek     ###
###   email: milena.kulasek@umk.pl   ###
###   ORCID: 0000-0002-4509-6777     ###
########################################

if [ -z "$1" ] || [ -z "$2" ]; then
    echo "Usage: $0 <protein_query> <genome_fasta> [promoter_length] [score_factor]"
    exit 1
fi

QUERY=$1
GENOME=$2
PROM_LEN=${3:-1000}
SCORE_FACTOR=${4:-2}

if [ -f "$QUERY" ]; then
	echo "Reading the local ${QUERY} file..."
	cp "$QUERY" "query_tmp.fasta"
	QUERY_NAME=$(basename "$QUERY" .fasta)
else
	echo "Fetching protein $QUERY..."
	curl -L -s "https://rest.uniprot.org/uniprotkb/$QUERY.fasta" -o "query_tmp.fasta"
	QUERY_NAME=$QUERY
fi
	
if [ ! -s "query_tmp.fasta" ]; then
	echo "Error: Could not fetch UniProt ID $QUERY or file not found!"
	rm -f "query_tmp.fasta"
	exit 1
fi
	
	
PROT_LEN=$(grep -v ">" "query_tmp.fasta" | tr -d '\n' | wc -c)
CUTOFF=$(echo "$PROT_LEN * $SCORE_FACTOR" | bc | cut -d'.' -f1)
echo "The length of the query is ${PROT_LEN}. The cutoff value for the alignment score is set to ${CUTOFF}"

echo "Mapping to genome..."
exonerate --model protein2genome --showtargetgff yes \
          --query "query_tmp.fasta" --target "$GENOME" > "${QUERY_NAME}_raw.gff"

TMP_GFF="${QUERY_NAME}_filtered.gff"
> "$TMP_GFF"

echo "Filtering hits (Cutoff: $CUTOFF)..."

grep -w "gene" "${QUERY_NAME}_raw.gff" | while read -r line; do
    SCAFFOLD=$(echo "$line" | awk '{print $1}')
    START=$(echo "$line" | awk '{print $4}')
    END=$(echo "$line" | awk '{print $5}')
    SCORE=$(echo "$line" | awk '{print $6}')
    STRAND=$(echo "$line" | awk '{print $7}')

    if [ "$SCORE" -ge "$CUTOFF" ]; then
        UNIQUE_ID="${QUERY_NAME}-like_${SCAFFOLD}_${START}"
        echo ">>> ACCEPTED: $UNIQUE_ID (Score: $SCORE)"

        grep "$SCAFFOLD" "${QUERY_NAME}_raw.gff" | awk -v s="$START" -v e="$END" -v id="$UNIQUE_ID" '
            $4>=s && $5<=e {
                if($3=="gene") print $0 ";ID=" id;
                else if($3=="exon" || $3=="cds") print $0 ";Parent=" id;
            }' >> "$TMP_GFF"

        if [ "$STRAND" == "+" ]; then
            P_START=$((START - PROM_LEN)); [ $P_START -lt 1 ] && P_START=1
            P_END=$((START - 1))
            samtools faidx "$GENOME" "$SCAFFOLD:$P_START-$P_END" > "${UNIQUE_ID}_promoter.fasta"
        else
            P_START=$((END + 1)); P_END=$((END + PROM_LEN))
            samtools faidx "$GENOME" "$SCAFFOLD:$P_START-$P_END" | seqtk seq -r - > "${UNIQUE_ID}_promoter.fasta"
        fi
    fi
done

if [ -s "$TMP_GFF" ]; then
    echo "Generating Multifasta files..."
    gffread "$TMP_GFF" -g "$GENOME" \
            -x "${QUERY_NAME}_high_score_cds.fasta" \
            -y "${QUERY_NAME}_high_score_proteins.fasta"
    echo "Done! Check ${QUERY_NAME}_high_score_proteins.fasta and ${QUERY_NAME}_high_score_cds.fasta"
else
    echo "No hits passed the cutoff."
fi

rm "$TMP_GFF" "${QUERY_NAME}_raw.gff"

if [ ! -f "$QUERY" ]; then
    mv "query_tmp.fasta" "${QUERY_NAME}.fasta"
    echo "Query protein saved as ${QUERY_NAME}.fasta"
else
    rm "query_tmp.fasta"
fi
