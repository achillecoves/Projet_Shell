#!/bin/bash

note=0

# Function for factorial
factorielle() {

    local result=1

    for ((i=2; i<=$1; i++)); 
    do
        result=$((result * i))
    done

    echo $result
}

# Test if the make work
if make && [ -f "./factorielle" ]; then
    echo "Test de compilation reussi +2 points"
    note=$((note + 2))
else
    echo "Test de compilation non reussi 0 points"
    exit 1
fi


#Test factorial of 1 to 10
verif1=true

for ((i=1; i<=10; i++))
do
    if [ "$(./factorielle "$i")" == "$(factorielle "$i")" ]; then
        echo "Vrai pour $i"
    else
        echo "Faux pour $i"
        verif1=false
        break
    fi
done

if [ "$verif1" == "true" ]; then
    echo "Test de 1 a 10 reussi +5 points"
    ((note += 5))
else 
    echo "Test de 1 a 10 non reussi"    
fi


#Test factorial of 0
if [ "$(./factorielle 0)" == "1" ]; then
    echo "Test de 0 reussi +3 points"
    ((note += 3))
else
    echo "Test de 0 non reussi"    
fi

#Test of the signature "int factorielle( int number )"
if grep -q "int factorielle( int number )" header.h; then
    echo "Test de signature reussi +2 points"
    ((note += 2))
else
    echo "Test de signature non reussi"
fi

#Test error message with 0 settings
output_no_settings=$(./factorielle 2>&1)
retcode_no_settings=$?

if [ "$output_no_settings" == "Erreur: Mauvais nombre de parametres" ] && [ $retcode_no_settings -ne 0 ]; then
    echo "Test de message d'erreurs 0 parametre reussi +4 points"
    ((note += 4))
else
    if [ "$output_no_settings" != "Erreur: Mauvais nombre de parametres" ]; then
        echo "Test de message d'erreur 0 parametre non reussi (mauvais message)"
    else
        echo "Test de message d'erreur 0 parametre non reussi (code de retour = $retcode_no_settings, attendu != 0)"
    fi
fi

#Test error message with negatif settings
verif_neg=true

for neg in -1 -5 -100; do
    output_negative=$(./factorielle $neg 2>&1)
    retcode_negative=$?

    if [ "$output_negative" != "Erreur: nombre negatif" ]; then
        echo "Test de message d'erreur nombre négatif non reussi pour $neg (mauvais message: '$output_negative')"
        verif_neg=false
    elif [ $retcode_negative -eq 0 ]; then
        echo "Test de message d'erreur nombre négatif non reussi pour $neg (code de retour = 0, attendu != 0)"
        verif_neg=false
    else
        echo "Vrai pour $neg"
    fi
done

if [ "$verif_neg" == "true" ]; then
    echo "Test de message d'erreur nombre négatif reussi +4 points"
    ((note += 4))
fi

#Malus test, line longer than 80 characters
if grep -qE ".{81}" main.c; then
    echo "Il y a une ligne de plus de 80 caractères -2 points"
    ((note -= 2))
else
    echo "Toutes les lignes font 80 caractères ou moins"
fi

#Malus test, verification if make clear work or not
if make clean; then
    echo "Make clean reussi"
else
    echo "Make clean non reussi -2 points"
    ((note -= 2))
fi


#Test of échancrure
expected_indent=0
line_num=0
error=false

#Loop to read the file line by line
while IFS= read -r line; 
do
    #Increment by one line with each new iteration of the loop
    ((line_num++))

    #Get the number of spaces before the text
    current_indent=$(echo "$line" | sed 's/[^ ].*//' | wc -c)
    current_indent=$((current_indent - 1))

    #If the line ends with a closing brace, then decrease the space by 2
    if echo "$line" | grep -q "}"; then
        expected_indent=$((expected_indent - 2))
    fi

    #This if statement checks whether the line consists only of spaces
    if [ -n "$(echo "$line" | tr -d '[:space:]')" ]; then
        #This if check if acutal space is equal to expected space
        if [ "$current_indent" -ne "$expected_indent" ]; then
            echo "Erreur ligne $line_num : indentation de $current_indent espaces, attendu $expected_indent"
            error=true
        fi
    fi

    #If the line is an opening brace, then decrease the space by 2
    if echo "$line" | grep -q "{"; then
        expected_indent=$((expected_indent + 2))
    fi

done < "main.c"

if [ "$error" == "false" ]; then
    echo "Test de l'indentation réussi"
else    
    echo "Test de l'indentation non réussi -2 points"
    ((note -= 2))
fi

#Si la note est en dessous de 0 elle est ramené à 0
if [ $note -lt 0 ]; then
    note=0
fi

#Print final mark
echo "Note final: $note"


#CSV WRITING PART

#Extracting data from readme.txt
IDENTITE=$(cat readme.txt)
PRENOM=$(echo "$IDENTITE" | cut -d' ' -f1)
NOM=$(echo "$IDENTITE" | cut -d' ' -f2)

#Output file name
CSV_FILE="note.csv"

#Edit or create a file containing your surname, first name and mark
if [ ! -f "$CSV_FILE" ]; then
    echo "Nom,Prénom,Note" > "$CSV_FILE"
fi

#Writing the student's details ('surname', 'first name', 'marks') to the file
echo "'$NOM','$PRENOM',$note" >> "$CSV_FILE"

echo "CSV mis à jour pour $NOM $PRENOM avec la note de $note/20."