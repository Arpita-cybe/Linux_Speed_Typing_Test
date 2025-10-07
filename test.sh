#!/bin/bash

# Color setup
GREEN='\033[1;32m'
RED='\033[1;31m'
YELLOW='\033[1;33m'
CYAN='\033[1;36m'
RESET='\033[0m'

# Sample texts for different difficulty levels
easy_texts=(
    "The quick brown fox jumps over the lazy dog."
    "Hello world!"
    "Typing is fun."
    "Practice makes perfect."
    "Stay positive and keep typing."
)
medium_texts=(
    "A journey of a thousand miles begins with a single step."
    "To be or not to be, that is the question."
    "All that glitters is not gold."
    "In the middle of difficulty lies opportunity."
    "Knowledge speaks, but wisdom listens."
)
hard_texts=(
    "Pseudopseudohypoparathyroidism is an inherited disorder."
    "Antidisestablishmentarianism is often cited as one of the longest words."
    "Floccinaucinihilipilification means estimating something as worthless."
    "Supercalifragilisticexpialidocious is a word popularized by a movie."
    "The quick onyx goblin jumps over the lazy dwarf."
)

# Globals
time_limit=30
selected_texts=()
leaderboard_file="leaderboard.txt"
feedback_file="feedback.txt"  # File to store feedback

# Function to get random text from selected_texts array
get_random_text() {
    echo "${selected_texts[RANDOM % ${#selected_texts[@]}]}"
}

# Function to calculate accuracy
calculate_accuracy() {
    local sample_words=("$@")
    local user_words=("${user_input_words[@]}")

    local correct=0
    local total=${#sample_words[@]}

    for ((i=0; i<total; i++)); do
        if [ "${user_words[i]}" == "${sample_words[i]}" ]; then
            ((correct++))
        fi
    done

    if [ $total -eq 0 ]; then
        echo 0
        return
    fi

    accuracy=$(( correct * 100 / total ))
    echo $accuracy
}

# Function to display welcome banner and get username
welcome_user() {
    echo -e "\n${CYAN}========================================${RESET}"
    echo -e "${CYAN}          Welcome, ${GREEN}${username}${CYAN}!!          ${RESET}"
    echo -e "${CYAN}========================================${RESET}\n"
}

# Function to select difficulty level
select_difficulty() {
    echo -e "${CYAN}Select your Difficulty Level:${RESET}"
    echo "1. Easy (45 seconds)"
    echo "2. Medium (30 seconds)"
    echo "3. Hard (15 seconds)"

    read -p "Enter your choice (1-3): " diff_choice
    case $diff_choice in
        1)
            time_limit=45
            selected_texts=("${easy_texts[@]}")
            ;;
        2)
            time_limit=30
            selected_texts=("${medium_texts[@]}")
            ;;
        3)
            time_limit=15
            selected_texts=("${hard_texts[@]}")
            ;;
        *)
            echo -e "${RED}Invalid choice. Defaulting to Medium.${RESET}"
            time_limit=30
            selected_texts=("${medium_texts[@]}")
            ;;
    esac
}

# Function to perform the typing test
typing_test() {
    echo -e "${CYAN}Welcome to the Typing Speed Test!${RESET}"
    echo -e "${YELLOW}You will have $time_limit seconds to type the following text:${RESET}"

    text_to_type=$(get_random_text)
    echo -e "\n${GREEN}$text_to_type${RESET}\n"

    read -p "Press Enter when you are ready to start..."

    start_time=$(date +%s)
    read -p "Start typing: " user_input
    end_time=$(date +%s)

    elapsed_time=$((end_time - start_time))

    if [ $elapsed_time -gt $time_limit ]; then
        echo -e "${RED} Time's up! You took too long.${RESET}"
        return
    fi

    words_typed=$(echo $user_input | wc -w)
    typing_speed=$(( (words_typed * 60) / elapsed_time ))  # words per minute

    # Calculate accuracy
    IFS=' ' read -r -a sample_words <<< "$text_to_type"
    IFS=' ' read -r -a user_input_words <<< "$user_input"
    accuracy=$(calculate_accuracy "${sample_words[@]}")

    # Display results
    echo -e "\n${CYAN}Results:${RESET}"
    echo -e "${GREEN}You typed $words_typed words in $elapsed_time seconds.${RESET}"
    echo -e "${GREEN}Your typing speed is $typing_speed words per minute.${RESET}"
    echo -e "${GREEN}Accuracy: ${accuracy:-0}%${RESET}"

    # Save results to leaderboard in desired format
    echo "${username} - Accuracy: ${accuracy}% - WPM: ${typing_speed}" >> "$leaderboard_file"

    # Provide feedback based on typing speed
    if [ -n "$typing_speed" ]; then
        if [ "$typing_speed" -ge 40 ]; then
            echo -e "${GREEN}Great job! You're a fast typist!${RESET}"
        elif [ "$typing_speed" -ge 20 ]; then
            echo -e "${YELLOW}Good effort! Keep practicing to improve your speed!${RESET}"
        else
            echo -e "${RED}Don't worry! With practice, you'll get faster!${RESET}"
        fi
    fi

    # Provide feedback based on accuracy
    if [ -n "$accuracy" ]; then
        if [ "$accuracy" -ge 90 ]; then
            echo -e "${GREEN}Excellent accuracy! Keep it up!${RESET}"
        elif [ "$accuracy" -ge 70 ]; then
            echo -e "${YELLOW}Good accuracy! A little more practice will help!${RESET}"
        else
            echo -e "${RED}Consider focusing on accuracy as well as speed!${RESET}"
        fi
    fi
}

# Function to collect user feedback
collect_feedback() {
    echo -e "\n${CYAN}Please provide your feedback:${RESET}"
    read -p "Your feedback: " user_feedback
    echo "$(date): $username - $user_feedback" >> "$feedback_file"
    echo -e "${GREEN}Thank you for your feedback!${RESET}"
}

# Function to display menu after the test
display_menu() {
    echo -e "\n${CYAN}What would you like to do next?${RESET}"
    echo "1. View Leaderboard"
    echo "2. Start Typing Test Again"
    echo "3. Provide Feedback"
    echo "4. My Profile"
    echo "5. Exit"

    read -p "Please select an option (1-5): " choice
    case $choice in
        1)
            source leaderboard.sh
            display_menu
            ;;
        2)
            select_difficulty
            typing_test
            display_menu
            ;;
        3)
            collect_feedback
            display_menu
            ;;
        4)
            source user_profile.sh
            display_menu
            ;;
        5)
            echo -e "${GREEN}Thank you for using the Typing Speed Test! Goodbye!${RESET}"
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid option. Please try again.${RESET}"
            display_menu
            ;;
    esac
}

# Start the program
welcome_user
select_difficulty
typing_test
display_menu