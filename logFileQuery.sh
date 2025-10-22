#!/bin/bash

# Step 1: check argument count
# Step 2: validate month
# Step 3: make queryResults directory
# Step 4: find valid log files
# Step 5: process each log file
# Step 6: write matching results into queryResults

targetDir=$1
person=$2
month=$3

#checks if there are 3 arguments
if [ "$#" -ne 3 ]; then
    echo "Usage: ./logFileQuery.sh <targetDir> <person> <month>"
    exit 1
fi



#checks if the month is valid
case $month in 
    Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)
        ;; 
    *)
        echo "Invalid Month"
        exit 1
        ;;
esac

#checks if the inputed directory is valud
if [ ! -d "$targetDir" ]; then
    echo "Invalid Directory"
    exit 1
fi

mkdir -p queryResults #makes directory and DOESNT throw an error if it alr exists

# finds all the files in the directiory that have the desired date format
for file in $(find "$targetDir" -type f -exec grep -l '[0-9]\{2\}/[0-9]\{4\}' {} +); do
    firstLine=$(head -n 1 "$file") #gets the first line of the file

    # sees if the first line contains the specified month
    if echo "$firstLine" | grep -q "$month"; then
        # exteracts the year from the first line (assumes format dd/yyyy)
        year=$(echo "$firstLine" | grep -o '[0-9]\{4\}' | head -n 1)

        # checks if the year is within the valid range
        if [[ $year -ge 2010 && $year -le 2024 ]]; then
            # searches for the person's name in the file
            if grep -q "$person" "$file"; then
                # Append matching lines to the output file
                grep "$person" "$file" >> "queryResults/${person}_${month}_${year}.log"
            fi
        fi
    fi
done


