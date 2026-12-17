# Set identification from install inputs
if [[ -n ${CUORE_USER_NAME//[[:space:]]/} ]]; then
  git config --global user.name "$CUORE_USER_NAME"
fi

if [[ -n ${CUORE_USER_EMAIL//[[:space:]]/} ]]; then
  git config --global user.email "$CUORE_USER_EMAIL"
fi
