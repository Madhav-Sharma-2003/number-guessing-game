#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Random number generate karo
SECRET_NUMBER=$((RANDOM % 1000 + 1))

# Username lo
echo "Enter your username:"
read USERNAME

# User check karo database mein
USER_DATA=$($PSQL "SELECT user_id, games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_DATA ]]; then
  # Naya user
  INSERT=$($PSQL "INSERT INTO users(username, games_played) VALUES('$USERNAME', 0)")
  echo "Welcome, $USERNAME! It looks like this is your first time here."
else
  # Purana user
  USER_ID=$(echo $USER_DATA | cut -d'|' -f1)
  GAMES_PLAYED=$(echo $USER_DATA | cut -d'|' -f2)
  BEST_GAME=$(echo $USER_DATA | cut -d'|' -f3)
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Guessing loop
echo "Guess the secret number between 1 and 1000:"
GUESSES=0

while true; do
  read GUESS

  # Integer check
  if ! [[ $GUESS =~ ^[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
    continue
  fi

  GUESSES=$((GUESSES + 1))

  if [[ $GUESS -lt $SECRET_NUMBER ]]; then
    echo "It's higher than that, guess again:"
  elif [[ $GUESS -gt $SECRET_NUMBER ]]; then
    echo "It's lower than that, guess again:"
  else
    # Sahi jawab!
    echo "You guessed it in $GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"

    # Database update karo
    # User ID fetch karo agar naya user tha
    if [[ -z $USER_DATA ]]; then
      USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
    fi

    # Games played update
    UPDATE=$($PSQL "UPDATE users SET games_played = games_played + 1 WHERE user_id=$USER_ID")

    # Best game update
    CURRENT_BEST=$($PSQL "SELECT best_game FROM users WHERE user_id=$USER_ID")
    if [[ -z $CURRENT_BEST ]] || [[ $GUESSES -lt $CURRENT_BEST ]]; then
      UPDATE_BEST=$($PSQL "UPDATE users SET best_game=$GUESSES WHERE user_id=$USER_ID")
    fi

    break
  fi
done
# track user games
# validate integer input
# update best game
# finalize script
