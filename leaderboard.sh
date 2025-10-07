# Function to display the leaderboard sorted by WPM desc, then accuracy desc
display_leaderboard() {
    echo -e "\n${CYAN}========================================${RESET}"
    echo -e "${CYAN}          Leaderboard - Top 3 Typists${RESET}"
    echo -e "${CYAN}========================================${RESET}"

    if [ ! -f "$leaderboard_file" ] || [ ! -s "$leaderboard_file" ]; then
        echo -e "${YELLOW}No scores recorded yet.${RESET}"
        echo -e "${CYAN}========================================${RESET}"
        return
    fi

    # Parse lines and sort by WPM desc (field after "WPM: "), then accuracy desc (field after "Accuracy: ")
    sort_entries=$(awk -F' - ' '
    {
        acc = 0; wpm=0
        if (match($2, /Accuracy: ([0-9]+)/, a)) acc=a[1]
        if (match($3, /WPM: ([0-9]+)/, w)) wpm=w[1]
        print wpm","acc","$0
    }' "$leaderboard_file" | sort -t, -k1,1nr -k2,2nr)

    # Output top 3 entries formatted
    count=0
    while IFS=, read -r wpm acc line; do
        ((count++))
        if [ $count -gt 3 ]; then
            break
        fi
        # Highlight the top entries with colors
        if [ $count -eq 1 ]; then
            echo -e "${GREEN}🏆 ${line}${RESET}"  # Gold
        elif [ $count -eq 2 ]; then
            echo -e "${YELLOW}🥈 ${line}${RESET}"  # Silver
        elif [ $count -eq 3 ]; then
            echo -e "${RED}🥉 ${line}${RESET}"  # Bronze
        fi
    done <<< "$sort_entries"

    echo -e "${CYAN}========================================${RESET}"
}
display_leaderboard