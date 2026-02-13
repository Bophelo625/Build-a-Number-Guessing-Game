#!/bin/bash

# Database connection variable
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Generate a random number between 1 and 1000
SECRET_NUMBER=$((RANDOM % 1000 + 1))

# Prompt for username
echo "Enter your username:"
read USERNAME

# Check if username exists in database
USER_DATA=$($PSQL "SELECT games_played, best_game FROM users WHERE username = '$USERNAME';")

if [[ -z $USER_DATA ]]; then
  # New user
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # Insert new user into database
  $PSQL "INSERT INTO users(username, games_played, best_game) VALUES('$USERNAME', 0, NULL);" > /dev/null
else
  # Existing user
  IFS='|' read GAMES_PLAYED BEST_GAME <<< "$USER_DATA"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Initialize guess counter to track number of attempts
GUESS_COUNT=0

# Start the main guessing game loop
echo "Guess the secret number between 1 and 1000:"

while true; do
  read GUESS
  
  # Check if input is an integer
  if ! [[ $GUESS =~ ^[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
    continue
  fi
  
  ((GUESS_COUNT++))
  
  if [[ $GUESS -eq $SECRET_NUMBER ]]; then
    # Correct guess
    echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"
    
    # Update database
    $PSQL "UPDATE users SET games_played = games_played + 1 WHERE username = '$USERNAME';" > /dev/null
    
    # Update best_game if this is the best game
    CURRENT_BEST=$($PSQL "SELECT best_game FROM users WHERE username = '$USERNAME';")
    if [[ -z $CURRENT_BEST || $CURRENT_BEST == "NULL" || $GUESS_COUNT -lt $CURRENT_BEST ]]; then
      $PSQL "UPDATE users SET best_game = $GUESS_COUNT WHERE username = '$USERNAME';" > /dev/null
    fi
    
    break
  elif [[ $GUESS -gt $SECRET_NUMBER ]]; then
    echo "It's lower than that, guess again:"
  else
    echo "It's higher than that, guess again:"
  fi
done
