#!/bin/bash
export DIALOGRC=~/.dialogrc

# Color setup
colors=(
  '\033[1;31m'  # Red
  '\033[1;33m'  # Yellow
  '\033[1;32m'  # Green
  '\033[1;36m'  # Cyan
  '\033[1;34m'  # Blue
  '\033[1;35m'  # Magenta
)
reset='\033[0m'

# Banner text
banner_text="Speed Typing Test!"

# Clear the screen
clear
echo

# Generate colorful figlet banner output
banner_output=$(echo "$banner_text" | figlet -f slant)
line_number=0

while IFS= read -r line; do
  color=${colors[$((line_number % ${#colors[@]}))]}  # Properly closed $((...))
  echo -e "${color}${line}${reset}"  # Proper quoting and escaping
  ((line_number++))
done <<< "$banner_output"

sleep 2
clear

# File to store registered users and passwords
USER_FILE="./users.txt"

# Function to register a new user
register_user() {
    echo -e "\n\033[1;36m📝 User Registration 📝\033[0m"
    
    # Username input with color prompt
    read -p $'\033[1;33mEnter a username: \033[0m' username
    
    # Password input with hidden input and colored prompt
    read -sp $'\033[1;33mEnter a password: \033[0m' password
    echo
    
    # Phone input with color prompt
    read -p $'\033[1;33mEnter your phone number: \033[0m' phone
    
    # Email input with color prompt
    read -p $'\033[1;33mEnter your email ID: \033[0m' email
    
    # Save user data
    echo "$username,$password,$phone,$email" >> "$USER_FILE"
    
    # Confirmation message with green color and checkmark
    echo -e "\n\033[1;32m✅ User registered successfully! Welcome, $username!\033[0m\n"
}

# Function to login a user
login_user() {
    read -p $'\033[1;33mEnter your username: \033[0m' username
    read -sp $'\033[1;33mEnter your password: \033[0m' password
    echo

        if grep -q "^$username,$password," "$USER_FILE"; then
        # Successful login, return 0
        return 0
    else
        # Show error dialog with title
        dialog --clear --title "Login Failed" --msgbox "Invalid username or password." 7 50
        return 1
    fi
}

echo "⌨ Welcome to the Speed Typing Test!"
while true; do
  choice=$(dialog --clear \
    --backtitle "Speed Typing Test - Main Menu" \
    --title "🏁 Main Menu 🏁" \
    --menu "Choose an option to begin:" 15 50 3 \
    1 "📝 Register" \
    2 "🔐 Login and Start Typing Test" \
    3 "🚪 Exit" \
    3>&1 1>&2 2>&3)

  clear

  case $choice in
    1)
      register_user
      ;;
    2)
      # Prompt login
      echo "🔐 Please log in to continue..."
      if login_user; then
        # Successful login, proceed with test
        source ./test.sh  # Source the test script to start the typing test
      fi
      ;;
    3)
      echo "👋 Goodbye!"
      exit 0
      ;;
    *)
      echo "❌ Invalid option selected."
      ;;
  esac
done