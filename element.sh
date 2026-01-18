#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
  exit 0
fi

ARG=$1
if [[ $ARG =~ ^[0-9]+$ ]]; then
  CONDITION="e.atomic_number = $ARG"
elif [[ ${#ARG} -le 2 ]]; then
  CONDITION="e.symbol = '$ARG'"
else 
  CODITION="e.name = '$ARG'"
fi

RESULT=$($PSQL "
SELECT
  e.atomic_number,
  e.name,
  e.symbol,
  t.type,
  p.atomic_mass,
  p.melting_point_celsius,
  p.boiling_point_celsius
FROM elements e
JOIN properties p USING(atomic_number)
JOIN types t USING(type_id)
WHERE $CONDITION;
")

# If no result found
if [[ -z $RESULT ]]; then
  echo "I could not find that element in the database."
  exit 0
fi

# Read result into variables
IFS="|" read ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELTING BOILING <<< "$RESULT"

# Output exactly as required
echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."



