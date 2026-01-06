#!/bin/bash

# Variabel untuk koneksi database
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# Jika tidak ada argumen yang diberikan
if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
else
  # Cek apakah input adalah angka (atomic_number)
  if [[ $1 =~ ^[0-9]+$ ]]
  then
    WHERE_CLAUSE="atomic_number = $1"
  else
    # Jika bukan angka, cek berdasarkan symbol atau name
    WHERE_CLAUSE="symbol = '$1' OR name = '$1'"
  fi

  # Jalankan query untuk mengambil semua data yang dibutuhkan
  ELEMENT_DATA=$($PSQL "SELECT atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements JOIN properties USING(atomic_number) JOIN types USING(type_id) WHERE $WHERE_CLAUSE")

  # Jika data tidak ditemukan di database
  if [[ -z $ELEMENT_DATA ]]
  then
    echo "I could not find that element in the database."
  else
    # Parsing data hasil query menggunakan IFS (Internal Field Separator)
    echo "$ELEMENT_DATA" | while IFS="|" read ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELTING BOILING
    do
      echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
    done
  fi
fi