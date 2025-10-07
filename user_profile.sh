display_user_profile() {
    read -p "Enter your username to view profile: " username

    # Retrieve user details from the file
    user_details=$(grep "^$username," "$USER_FILE")

    if [ -z "$user_details" ]; then
        dialog --title "User Not Found" --msgbox "❌ User '$username' not found." 7 40
        return
    fi

    # Extract details
    IFS=',' read -r user pass phone email <<< "$user_details"

    # Create decorative header and formatted profile info with box drawing chars
    profile_info=$(cat <<EOF
┌─────────────────────────────┐
│       🧑 User Profile        │
├─────────────────────────────┤
│ Username : $user
│ Phone    : $phone
│ Email    : $email
└─────────────────────────────┘
EOF
)

    # Display in dialog msgbox, adjust size accordingly (12 rows, 45 columns)
    dialog --title "User Profile" --msgbox "$profile_info" 12 45
}

display_user_profile