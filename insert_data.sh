#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
#TRUNCATE TABLE
( $PSQL "TRUNCATE TABLE teams, games;" )

#INSERT INTO games table
tail -n +2 games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS 
do
  $PSQL "INSERT INTO teams(name) VALUES('${WINNER}'), ('${OPPONENT}') ON CONFLICT (name) DO NOTHING;"
done

#STORE TEAMS AND ID IN AN ASSOCIATIVE ARRAY
declare -A TEAMS_ARRAY
while IFS="|" read TEAM_ID NAME
do
  TEAMS_ARRAY["$NAME"]=$TEAM_ID
done < <( $PSQL "SELECT team_id, name FROM teams;" )

#INSERT INTO teams table
tail -n +2 games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS 
do
  WINNER_ID=${TEAMS_ARRAY["$WINNER"]}
  OPPONENT_ID=${TEAMS_ARRAY["$OPPONENT"]}
  $PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES(${YEAR}, '${ROUND}', ${WINNER_ID}, ${OPPONENT_ID}, ${WINNER_GOALS}, ${OPPONENT_GOALS});"
done
unset TEAMS_ARRAY